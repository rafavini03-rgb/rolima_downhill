class_name Carrinho
extends CharacterBody3D
## Simulacao do carrinho em ticks fixos. Nao le controles, nao toca som e nao desenha nada:
## recebe um Comando e avisa o resto por sinais.

signal bateu(forca: float, ponto: Vector3)
signal pousou(forca: float)
signal tombou
signal levantou
signal perdeu_peca(total: int)
signal raspou
## Passou em buraco, cachorro ou galinha: perde embalo e chacoalha.
signal tropecou(oque: StringName)

enum Estado { ESPERA, CORRENDO, TOMBO }

const CAMADA_CHAO := 1
const CAMADA_PAREDE := 2
const GRAVIDADE := 9.8
const GRAVIDADE_AR := 15.0
## Rodas em relacao ao centro: x para a direita, y para a frente.
const RODAS: Array[Vector2] = [Vector2(-0.38, 0.6), Vector2(0.38, 0.6), Vector2(-0.38, -0.55), Vector2(0.38, -0.55)]
const TOLERANCIA_CHAO := 0.012
## Tempo sem tocar o chao em que ainda da para dirigir. Evita perder o controle em trepidacao.
const FOLGA_AR := 0.12
## Maior angulo entre o carrinho e a pista. Ninguem fica virado para cima da ladeira.
const DESVIO_MAXIMO := 1.25
const TEMPO_TOMBO := 2.5
const MAX_PECAS := 3
const PISOS := {
	&"asfalto": {"aderencia": 1.0, "atrito": 1.0},
	&"calcada": {"aderencia": 0.88, "atrito": 2.6},
	&"terra": {"aderencia": 0.72, "atrito": 3.4},
	&"escada": {"aderencia": 0.8, "atrito": 2.2},
	&"paralelepipedo": {"aderencia": 0.95, "atrito": 1.3},
	&"pedras": {"aderencia": 0.88, "atrito": 1.8},
	&"terra_batida": {"aderencia": 0.9, "atrito": 1.4},
	&"madeira": {"aderencia": 0.92, "atrito": 1.4},
	&"areia": {"aderencia": 0.8, "atrito": 11.0},
	&"lama": {"aderencia": 0.62, "atrito": 9.0},
	&"poca": {"aderencia": 0.6, "atrito": 5.0},
}

## Quanto a chuva deixa de aderencia em qualquer piso.
const NA_CHUVA := 0.84

var dados: DadosCarrinho
var pista: Pista

var estado := Estado.ESPERA
var velocidade := Vector3.ZERO
## Angulo no plano: 0 aponta para -Z e cresce para a esquerda.
var rumo := 0.0
var normal := Vector3.UP
var piso: StringName = &"asfalto"
var tempo_ar := 0.0
var direcao := 0.0
var inclinacao := 0.0
var abaixado := 0.0
var freando := 0.0
var derrapagem := 0.0
var desgaste := 0.0
var pecas_perdidas := 0
var tempo_tombo := 0.0
var protegido := 0.0
## Vacuo de quem vai na frente, de 0 a 1. Quem calcula e a Corrida.
var vacuo := 0.0
## Atalho em que o carrinho esta, ou null na rua.
var atalho: Atalho
## Linha que ele segue agora, metro nela e desvio do centro.
var linha: Tracado
var metro := 0.0
## Distancia equivalente na pista principal, usada nas posicoes.
var progresso := 0.0
var lateral := 0.0

var _tropecos := {}  # o que ja contou nesta passagem
var _perto := {}  # indice do obstaculo -> menor folga vista nesta passagem


func _init() -> void:
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = CAMADA_PAREDE
	var forma := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 0.42
	forma.shape = esfera
	forma.position.y = 0.6
	add_child(forma)


func colocar(s: float, desvio := 0.0) -> void:
	atalho = null
	linha = pista.tracado
	_pousar_em(s, desvio)


func _pousar_em(s: float, desvio: float) -> void:
	var t := linha.transformar(s)
	global_position = t.origin + t.basis.x * desvio
	rumo = linha.rumo_em(s)
	normal = t.basis.y
	velocidade = Vector3.ZERO
	metro = s
	progresso = atalho.progresso(s) if atalho else s
	lateral = desvio
	vacuo = 0.0
	tempo_ar = 0.0
	direcao = 0.0
	inclinacao = 0.0
	abaixado = 0.0
	freando = 0.0
	derrapagem = 0.0
	_perto.clear()
	_tropecos.clear()


func reiniciar(s: float, desvio := 0.0) -> void:
	colocar(s, desvio)
	estado = Estado.ESPERA
	desgaste = 0.0
	pecas_perdidas = 0
	tempo_tombo = 0.0
	protegido = 0.0


func largar(arranque: float) -> void:
	estado = Estado.CORRENDO
	velocidade = frente() * arranque


func frente() -> Vector3:
	var f := Vector3(-sin(rumo), 0.0, -cos(rumo))
	return (f - normal * f.dot(normal)).normalized()


func no_chao() -> bool:
	return tempo_ar <= FOLGA_AR


func rapidez() -> float:
	return velocidade.length()


func eficiencia_freio() -> float:
	return lerpf(1.0, dados.freio_gasto, desgaste)


func simular(c: Comando, dt: float) -> void:
	protegido = maxf(protegido - dt, 0.0)
	match estado:
		Estado.ESPERA:
			return
		Estado.TOMBO:
			tempo_tombo += dt
			if tempo_tombo >= TEMPO_TOMBO:
				_levantar()
				return
			direcao = 0.0
			freando = 0.0
			velocidade = velocidade.move_toward(Vector3(0, velocidade.y, 0), 15.0 * dt)
		Estado.CORRENDO:
			_pilotar(c, dt)
	_mover(dt)
	_atualizar_progresso()
	if estado == Estado.CORRENDO:
		var reto := linha.rumo_em(metro)
		rumo = reto + clampf(wrapf(rumo - reto, -PI, PI), -DESVIO_MAXIMO, DESVIO_MAXIMO)
	if estado == Estado.CORRENDO:
		_ver_raspoes()
		_ver_tropecos()


func _pilotar(c: Comando, dt: float) -> void:
	var pedido := clampf(c.direcao, -1.0, 1.0)
	var pressa := dados.resposta * (1.5 if absf(pedido) < absf(direcao) or pedido * direcao < 0.0 else 1.0)
	direcao = move_toward(direcao, pedido, pressa * dt)
	inclinacao = move_toward(inclinacao, clampf(c.inclinar, -1.0, 1.0), 3.2 * dt)
	abaixado = move_toward(abaixado, 1.0 if c.abaixar and c.freio < 0.1 else 0.0, 4.0 * dt)
	if not no_chao():
		freando = 0.0
		derrapagem = 0.0
		rumo -= direcao * 0.7 * dt
		return

	var p: Dictionary = PISOS.get(piso, PISOS[&"asfalto"])
	var f := frente()
	var lado := f.cross(normal)
	var vf := velocidade.dot(f)
	var vl := velocidade.dot(lado)
	var vn := velocidade.dot(normal)

	# Quanto as rodas seguram agora
	var ajuda := inclinacao * signf(direcao) if absf(direcao) > 0.05 else 0.0
	var segura: float = dados.aderencia * p.aderencia * (1.0 - 0.09 * pecas_perdidas) * (NA_CHUVA if pista.chuva else 1.0)
	segura *= 1.0 + (dados.bonus_inclinar * ajuda if ajuda > 0.0 else 0.15 * ajuda)
	segura *= 1.0 - dados.perda_abaixado * abaixado

	# A direcao pede um pouco mais do que a aderencia: no limite o carrinho escorrega de leve.
	# Freando, a traseira solta e a curva fecha mais.
	freando = clampf(c.freio, 0.0, 1.0) if vf > 0.3 else 0.0
	var curva := minf(1.0 / dados.raio_minimo, segura * (1.06 + 0.22 * freando) / maxf(vf * vf, 1.0))
	rumo -= direcao * curva * maxf(vf, 0.0) * dt

	f = frente()
	lado = f.cross(normal)
	var plano := velocidade - normal * vn
	vf = plano.dot(f)
	vl = plano.dot(lado)
	# Dentro do limite a curva nao rouba velocidade. O que passa vira derrapagem e freia.
	var tirado := clampf(vl, -segura * dt, segura * dt)
	vl -= tirado
	vf = signf(vf) * sqrt(vf * vf + tirado * tirado)
	derrapagem = move_toward(derrapagem, clampf(absf(vl) / 3.0, 0.0, 1.0), 6.0 * dt)

	var ar := dados.arrasto * lerpf(1.0, dados.arrasto_abaixado, abaixado) * (1.0 - 0.45 * vacuo) * vf * vf
	var perda: float = dados.atrito * p.atrito + 0.12 * pecas_perdidas + ar + 1.6 * derrapagem
	if freando > 0.0:
		perda += dados.freio * eficiencia_freio() * freando
		desgaste = minf(desgaste + freando * absf(vf) * dt / dados.vida_chinelo, 1.0)
	vf += (-GRAVIDADE * dados.puxada * f.y + 1.3 * vacuo) * dt
	vf = move_toward(vf, 0.0, perda * dt)
	# Um pe no chao tira qualquer um do lugar, para ninguem ficar preso no plano
	if vf < 4.5 and freando == 0.0 and (c.empurrar or vf < 2.5):
		vf = move_toward(vf, 4.5, (7.0 if c.empurrar else 4.0) * dt)
	velocidade = f * vf + lado * vl + normal * vn


func _mover(dt: float) -> void:
	# No chao o peso aperta contra o piso. A forca da ladeira ja entrou em _pilotar.
	velocidade -= (normal if no_chao() else Vector3.UP) * GRAVIDADE_AR * dt
	var resto := velocidade * dt
	for i in 3:
		var col := move_and_collide(resto, false, 0.01)
		if col == null:
			break
		var n := col.get_normal()
		n = Vector3(n.x, 0.0, n.z).normalized()
		if n == Vector3.ZERO:
			break
		_bater(n, col.get_position())
		resto = col.get_remainder()
		resto -= n * minf(resto.dot(n), 0.0)
	_apoiar(dt)


func _apoiar(dt: float) -> void:
	var espaco := get_world_3d().direct_space_state
	var f := Vector3(-sin(rumo), 0.0, -cos(rumo))
	var d := Vector3(cos(rumo), 0.0, -sin(rumo))
	var pontos: Array[Vector3] = []
	var soma := Vector3.ZERO
	var corpo: Object = null
	for r in RODAS:
		var o := global_position + d * r.x + f * r.y
		var q := PhysicsRayQueryParameters3D.create(o + Vector3.UP * 1.0, o - Vector3.UP * 1.5, CAMADA_CHAO)
		var hit := espaco.intersect_ray(q)
		if hit:
			pontos.append(hit.position)
			soma += hit.normal
			corpo = hit.collider
	if pontos.size() < 2:
		tempo_ar += dt
		return
	var altura := 0.0
	for p in pontos:
		altura += p.y
	altura /= pontos.size()
	var n := soma.normalized()
	if pontos.size() == 4:
		n = (pontos[1] - pontos[2]).cross(pontos[0] - pontos[3]).normalized()
		if n.y < 0.0:
			n = -n
	if global_position.y > altura + TOLERANCIA_CHAO:
		tempo_ar += dt
		if tempo_ar > FOLGA_AR:
			normal = normal.slerp(Vector3.UP, 1.5 * dt).normalized()
		return

	var impacto := -velocidade.dot(n)
	var voava := tempo_ar > FOLGA_AR
	global_position.y = altura
	piso = corpo.get_meta(&"piso", &"asfalto")
	normal = n
	tempo_ar = 0.0
	if impacto > 0.0:
		var modulo := velocidade.length()
		velocidade += n * impacto
		# Mudanca suave de inclinacao nao pode comer velocidade
		if not voava and velocidade.length() > 0.5:
			velocidade = velocidade.normalized() * minf(modulo, velocidade.length() * 1.02)
	if voava and impacto > 1.5:
		pousou.emit(impacto)
		if impacto > 11.0:
			_tombar()


## Batida de lado escorrega pela parede. So a parte de frente machuca.
func _bater(n: Vector3, ponto: Vector3) -> void:
	var forca := -velocidade.dot(n)
	if forca <= 0.0:
		return
	velocidade += n * forca * 1.25
	velocidade *= 1.0 - clampf(forca * 0.015, 0.0, 0.25)
	if estado != Estado.CORRENDO:
		return
	# O carrinho vira para acompanhar a parede em vez de ficar esfregando o bico
	var plano := Vector3(velocidade.x, 0.0, velocidade.z)
	if plano.length() > 1.0:
		rumo = lerp_angle(rumo, atan2(-plano.x, -plano.z), 0.5)
	if forca > 1.0:
		bateu.emit(forca, ponto)
	if protegido > 0.0:
		return
	if forca > dados.impacto_tombo:
		_perder_peca()
		_tombar()
	elif forca > dados.impacto_dano:
		_perder_peca()
		protegido = 0.5


## Encontrao com outro carrinho: desloca sem atravessar parede.
func empurrar_para(d: Vector3) -> void:
	move_and_collide(d, false, 0.01)


func _perder_peca() -> void:
	if pecas_perdidas < MAX_PECAS:
		pecas_perdidas += 1
		perdeu_peca.emit(pecas_perdidas)


func _tombar() -> void:
	if estado != Estado.CORRENDO or protegido > 0.0:
		return
	estado = Estado.TOMBO
	tempo_tombo = 0.0
	abaixado = 0.0
	inclinacao = 0.0
	velocidade *= 0.6
	tombou.emit()


func _levantar() -> void:
	var pecas := pecas_perdidas
	var meia := maxf(linha.largura_em(metro) * 0.5 - 1.0, 0.0)
	_pousar_em(metro, _desvio_livre(clampf(lateral, -meia, meia), meia))
	pecas_perdidas = pecas
	estado = Estado.CORRENDO
	protegido = 1.5
	velocidade = frente() * 5.0
	levantou.emit()


## Volta para um lugar da largura da rua sem nada solido logo a frente.
func _desvio_livre(quero: float, meia: float) -> float:
	for d: float in [quero, 0.0, -meia * 0.6, meia * 0.6, -meia, meia]:
		var livre := true
		for o in pista.obstaculos:
			if o.atalho == atalho and o.s > metro - 2.0 and o.s < metro + 9.0 and absf(o.desvio - d) < o.raio + 0.6:
				livre = false
		if livre:
			return d
	return quero


func _atualizar_progresso() -> void:
	var r := linha.localizar(global_position, metro)
	metro = r.x
	lateral = r.y
	if atalho:
		if metro >= atalho.solto_ate:
			var volta := pista.tracado.localizar(global_position, atalho.sai - (atalho.linha.comprimento - metro), 45)
			_trocar_linha(null, volta)
		elif metro < atalho.solto_de - 2:
			_trocar_linha(null, pista.tracado.localizar(global_position, atalho.entra + metro, 45))
	else:
		for a in pista.atalhos:
			if metro > a.entra and metro < a.entra + a.solto_de + 25.0:
				var q := a.linha.localizar(global_position, metro - a.entra)
				if q.x >= a.solto_de and absf(q.y) < a.linha.largura_em(q.x) * 0.5 + 0.6:
					_trocar_linha(a, q)
					break
	progresso = atalho.progresso(metro) if atalho else metro
	if no_chao():
		for m in pista.manchas:
			if m.atalho == atalho and absf(m.s - metro) < m.m * 0.5:
				var u: float = (metro - m.s) / (m.m * 0.5)
				var w: float = (lateral - m.desvio) / (m.largura * 0.5)
				if u * u + w * w < 1.0:
					piso = m.piso
	if global_position.y < linha.ponto_em(metro).y - 6.0:
		_levantar()


func _trocar_linha(a: Atalho, onde: Vector2) -> void:
	atalho = a
	linha = a.linha if a else pista.tracado
	metro = onde.x
	lateral = onde.y


## Passar rente a um obstaculo, sem encostar, da um empurraozinho.
func _ver_raspoes() -> void:
	for i in pista.obstaculos.size():
		var o: Dictionary = pista.obstaculos[i]
		if absf(o.s - metro) > 6.0 or o.atalho != atalho:
			_perto.erase(i)
			continue
		var v: Vector3 = o.pos - global_position
		v.y = 0.0
		var folga: float = v.length() - o.raio - 0.42
		if folga < 2.0:
			if folga < 0.03:
				_perto[i] = -1.0
			elif _perto.get(i, 9.0) > 0.0:
				_perto[i] = minf(_perto.get(i, 9.0), folga)
		elif _perto.has(i):
			var menor: float = _perto[i]
			_perto.erase(i)
			if menor > 0.0 and menor < 0.75 and rapidez() > 9.0:
				velocidade += velocidade.normalized() * 2.2
				raspou.emit()


## Buracos e bichos nao param o carrinho, mas comem embalo.
func _ver_tropecos() -> void:
	if not no_chao():
		return
	for i in pista.buracos.size():
		var b: Dictionary = pista.buracos[i]
		if absf(b.s - metro) < 3.0 and b.atalho == atalho:
			_tropecar(i, b.pos, b.raio, 0.84, &"buraco")
	for i in pista.bichos.size():
		var b: Dictionary = pista.bichos[i]
		if absf(b.s - metro) < 5.0 and b.atalho == atalho:
			_tropecar(1000 + i, pista.lugar_bicho(b, pista.relogio), b.raio, b.sobra, b.tipo)


func _tropecar(id: int, onde: Vector3, raio: float, sobra: float, oque: StringName) -> void:
	var d := Vector2(onde.x - global_position.x, onde.z - global_position.z).length()
	if d > raio + 0.45:
		if d > raio + 1.5:
			_tropecos.erase(id)
		return
	if _tropecos.has(id) or protegido > 0.0:
		return
	_tropecos[id] = true
	velocidade *= sobra
	rumo += 0.06 if id % 2 == 0 else -0.06
	tropecou.emit(oque)


## Tudo o que alguem precisa para desenhar este carrinho. O fantasma grava, e uma
## partida em rede pode enviar.
func foto() -> PackedFloat32Array:
	var p := global_position
	return PackedFloat32Array([p.x, p.y, p.z, rumo, normal.x, normal.y, normal.z, direcao, inclinacao, abaixado, freando, tempo_tombo if estado == Estado.TOMBO else -1.0, rapidez()])


const TAMANHO_FOTO := 13


func aplicar_foto(f: PackedFloat32Array, i: int, f2: int, x: float) -> void:
	global_position = Vector3(f[i], f[i + 1], f[i + 2]).lerp(Vector3(f[f2], f[f2 + 1], f[f2 + 2]), x)
	rumo = lerp_angle(f[i + 3], f[f2 + 3], x)
	normal = Vector3(f[i + 4], f[i + 5], f[i + 6]).normalized()
	direcao = f[i + 7]
	inclinacao = f[i + 8]
	abaixado = f[i + 9]
	freando = f[i + 10]
	estado = Estado.TOMBO if f[i + 11] >= 0.0 else Estado.CORRENDO
	tempo_tombo = f[i + 11]
	velocidade = frente() * f[i + 12]
	tempo_ar = 0.0
