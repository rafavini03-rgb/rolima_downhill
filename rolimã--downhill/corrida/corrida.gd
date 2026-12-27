class_name Corrida
extends Node3D
## Gerenciador unico: largada, tempos, vacuo, encontroes, posicoes e resultado. Pede um
## Comando a cada piloto e avanca a simulacao. No multiplayer, isto vai rodar no host.

signal mudou_fase
signal arrancou(piloto: Dictionary, qualidade: int)
signal chegou(piloto: Dictionary)
signal saiu(piloto: Dictionary)
signal reiniciou
signal passou_tick

enum Fase { CONTAGEM, CORRENDO, FIM }

const CONTAGEM := 3.0
## Erro maximo, em segundos, para cada arranque. O indice 0 e o melhor.
const JANELAS := [0.09, 0.24]
const ARRANQUES := [9.5, 7.0, 4.5]
const RAIO_CARRINHO := 0.62

var pista: Pista
var fase := Fase.CONTAGEM
var relogio := -CONTAGEM
var pilotos: Array[Dictionary] = []  # {nome, carrinho, ler, visual, desvio, recuo, largou, toque, segurando, fim, fora}
## Falso enquanto um menu mostra a pista ao fundo.
var ativa := true

var _ordem: Array[Dictionary] = []


func _init(p: Pista) -> void:
	pista = p
	add_child(p)


## O campo ler devolve o Comando do tick, venha ele de jogador, bot ou rede.
func entrar(nome: String, dados: DadosCarrinho, aparencia := {}, desvio := 0.0, visivel := true, recuo := 0.0) -> Dictionary:
	var c := Carrinho.new()
	c.dados = dados
	c.pista = pista
	add_child(c)
	var parado := Comando.new()
	var p := {"nome": nome, "carrinho": c, "ler": func() -> Comando: return parado, "visual": null, "desvio": desvio, "recuo": recuo,
		"largou": false, "toque": INF, "segurando": true, "fim": -1.0, "fora": -1.0, "aparencia": aparencia}
	if visivel:
		p.visual = VisualCarrinho.new(c, aparencia)
		add_child(p.visual)
	pilotos.append(p)
	_ordem.append(p)
	_posicionar(p)
	return p


## Tira todos os pilotos e o que os modos puseram, e mantem a pista montada.
func esvaziar() -> void:
	pilotos.clear()
	_ordem.clear()
	for c in passou_tick.get_connections() + chegou.get_connections() + saiu.get_connections() + arrancou.get_connections() + reiniciou.get_connections() + mudou_fase.get_connections():
		c.signal.disconnect(c.callable)
	for n in get_children():
		if n != pista:
			n.queue_free()


func _process(_dt: float) -> void:
	# Quem cola na traseira do jogador some por um instante, para nao tapar a vista
	var cam := get_viewport().get_camera_3d() as CameraCorrida
	if cam == null or cam.passeio:
		return
	for p in pilotos:
		if p.visual and p != pilotos[0]:
			var d: Vector3 = p.visual.global_position + Vector3.UP * 0.5 - cam.global_position
			p.visual.visible = p.fora < 0.0 and (d.length() > 2.6 or d.dot(-cam.global_basis.z) < -1.0)


## Tira alguem da disputa no meio da corrida.
func eliminar(p: Dictionary) -> void:
	p.fora = relogio
	if p.visual:
		p.visual.visible = false
	saiu.emit(p)


## Da a corrida por terminada para o jogador, onde ele estiver.
func encerrar() -> void:
	if pilotos[0].fim < 0.0:
		pilotos[0].fim = relogio
		chegou.emit(pilotos[0])


func reiniciar() -> void:
	relogio = -CONTAGEM
	pista.relogio = relogio
	fase = Fase.CONTAGEM
	for p in pilotos:
		_posicionar(p)
	reiniciou.emit()
	mudou_fase.emit()


func _posicionar(p: Dictionary) -> void:
	p.carrinho.reiniciar(pista.metro_largada - p.recuo, p.desvio)
	if p.visual:
		p.visual.visible = true
		p.visual.saltar()
	p.largou = false
	p.toque = INF
	p.segurando = true
	p.fim = -1.0
	p.fora = -1.0


func _physics_process(dt: float) -> void:
	if not ativa:
		return
	relogio += dt
	pista.relogio = relogio
	if fase == Fase.CONTAGEM and relogio >= 0.0:
		fase = Fase.CORRENDO
		mudou_fase.emit()
	_ver_vacuo()
	for p in pilotos:
		if p.fora >= 0.0:
			continue
		var c: Comando = p.ler.call()
		if p.fim >= 0.0:
			# Quem chegou freia sozinho na area de escape
			c.direcao = 0.0
			c.inclinar = 0.0
			c.abaixar = false
			c.empurrar = false
			c.freio = 0.55
		if not p.largou:
			_ver_largada(p, c)
		p.carrinho.simular(c, dt)
	_ver_encontroes()
	for p in pilotos:
		if p.visual:
			p.visual.registrar()
		if p.fim < 0.0 and p.fora < 0.0 and p.carrinho.progresso >= pista.metro_chegada:
			p.fim = relogio
			chegou.emit(p)
	passou_tick.emit()
	if fase == Fase.CORRENDO and pilotos.size() > 0 and (pilotos[0].fim >= 0.0 or pilotos[0].fora >= 0.0):
		fase = Fase.FIM
		mudou_fase.emit()


## Vale o primeiro toque perto do JA. Quem nao toca sai com o arranque fraco.
func _ver_largada(p: Dictionary, c: Comando) -> void:
	if c.empurrar and not p.segurando and relogio > -0.6 and p.toque == INF:
		p.toque = relogio
	p.segurando = c.empurrar
	if relogio < 0.0 or (p.toque == INF and relogio < JANELAS[1]):
		return
	var q := 2
	for i in range(JANELAS.size() - 1, -1, -1):
		if absf(p.toque) <= JANELAS[i]:
			q = i
	p.largou = true
	p.carrinho.largar(ARRANQUES[q])
	arrancou.emit(p, q)


## Andar atras de alguem, perto e alinhado, enche o vacuo aos poucos.
func _ver_vacuo() -> void:
	for p in pilotos:
		var c: Carrinho = p.carrinho
		var alvo := 0.0
		if c.estado == Carrinho.Estado.CORRENDO and c.rapidez() > 8.0:
			var f := c.frente()
			for o in pilotos:
				if o == p or o.fora >= 0.0 or o.carrinho.estado != Carrinho.Estado.CORRENDO:
					continue
				var v: Vector3 = o.carrinho.global_position - c.global_position
				var longe := v.dot(f)
				if longe > 1.0 and longe < 13.0 and (v - f * longe).length() < 1.3:
					alvo = maxf(alvo, 1.0 - longe / 18.0)
		c.vacuo = move_toward(c.vacuo, alvo, (1.4 if alvo > c.vacuo else 2.2) / 60.0)


func _ver_encontroes() -> void:
	for i in pilotos.size():
		var a: Carrinho = pilotos[i].carrinho
		for j in range(i + 1, pilotos.size()):
			var b: Carrinho = pilotos[j].carrinho
			if pilotos[i].fora >= 0.0 or pilotos[j].fora >= 0.0:
				continue
			var d := b.global_position - a.global_position
			if absf(d.y) > 1.2:
				continue
			d.y = 0.0
			var m := d.length()
			if m >= RAIO_CARRINHO * 2.0 or m < 0.001:
				continue
			var n := d / m
			var sobra := RAIO_CARRINHO * 2.0 - m
			a.empurrar_para(-n * sobra * 0.5)
			b.empurrar_para(n * sobra * 0.5)
			var forca := (a.velocidade - b.velocidade).dot(n)
			if forca > 0.0:
				a.velocidade -= n * forca * 0.6
				b.velocidade += n * forca * 0.6
				if forca > 1.0:
					a.bateu.emit(forca, a.global_position)
					b.bateu.emit(forca, b.global_position)


## Do primeiro ao ultimo. Quem chegou vale pelo tempo, quem corre vale pelo progresso, e quem
## saiu fica atras de todos, com o ultimo a sair na frente.
func ordem() -> Array[Dictionary]:
	_ordem.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a.fora >= 0.0 or b.fora >= 0.0:
			return b.fora >= 0.0 and (a.fora < 0.0 or a.fora > b.fora)
		if a.fim >= 0.0 and b.fim >= 0.0:
			return a.fim < b.fim
		if a.fim >= 0.0 or b.fim >= 0.0:
			return a.fim >= 0.0
		return a.carrinho.progresso > b.carrinho.progresso)
	return _ordem


func posicao(p: Dictionary) -> int:
	return ordem().find(p) + 1
