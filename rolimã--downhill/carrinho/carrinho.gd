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
	&"terra": {"aderencia": 0.68, "atrito": 4.0},
}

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
## Distancia percorrida ao longo da pista e desvio do centro.
var progresso := 0.0
var lateral := 0.0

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
	var t := pista.tracado.transformar(s)
	global_position = t.origin + t.basis.x * desvio
	rumo = pista.tracado.rumo_em(s)
	normal = t.basis.y
	velocidade = Vector3.ZERO
	progresso = s
	lateral = desvio
	tempo_ar = 0.0
	direcao = 0.0
	inclinacao = 0.0
	abaixado = 0.0
	freando = 0.0
	derrapagem = 0.0
	_perto.clear()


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
		var reto := pista.tracado.rumo_em(progresso)
		rumo = reto + clampf(wrapf(rumo - reto, -PI, PI), -DESVIO_MAXIMO, DESVIO_MAXIMO)
	if estado == Estado.CORRENDO:
		_ver_raspoes()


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
	var segura: float = dados.aderencia * p.aderencia * (1.0 - 0.09 * pecas_perdidas)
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

	var ar := dados.arrasto * lerpf(1.0, dados.arrasto_abaixado, abaixado) * vf * vf
	var perda: float = dados.atrito * p.atrito + 0.12 * pecas_perdidas + ar + 1.6 * derrapagem
	if freando > 0.0:
		perda += dados.freio * eficiencia_freio() * freando
		desgaste = minf(desgaste + freando * absf(vf) * dt / dados.vida_chinelo, 1.0)
	vf += -GRAVIDADE * dados.puxada * f.y * dt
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
	var meia := pista.tracado.largura_em(progresso) * 0.5 - 1.2
	colocar(progresso, clampf(lateral, -meia, meia))
	pecas_perdidas = pecas
	estado = Estado.CORRENDO
	protegido = 1.5
	velocidade = frente() * 5.0
	levantou.emit()


func _atualizar_progresso() -> void:
	var r := pista.tracado.localizar(global_position, progresso)
	progresso = r.x
	lateral = r.y
	if global_position.y < pista.tracado.ponto_em(progresso).y - 7.0:
		_levantar()


## Passar rente a um obstaculo, sem encostar, da um empurraozinho.
func _ver_raspoes() -> void:
	for i in pista.obstaculos.size():
		var o: Dictionary = pista.obstaculos[i]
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
