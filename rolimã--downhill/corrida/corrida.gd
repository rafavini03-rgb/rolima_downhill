class_name Corrida
extends Node3D
## Gerenciador unico: largada, tempo, posicao na pista e chegada. Pede um Comando a cada
## piloto e avanca a simulacao. No multiplayer, isto vai rodar no host.

signal mudou_fase
signal arrancou(qualidade: int)
signal chegou(tempo: float)

enum Fase { CONTAGEM, CORRENDO, FIM }

const CONTAGEM := 3.0
## Erro maximo, em segundos, para cada arranque. O indice 0 e o melhor.
const JANELAS := [0.09, 0.24]
const ARRANQUES := [9.5, 7.0, 4.5]

var pista: Pista
var fase := Fase.CONTAGEM
var relogio := -CONTAGEM
var pilotos: Array[Dictionary] = []  # {carrinho, ler, visual, largou, toque, segurando, fim}


func _init(p: Pista) -> void:
	pista = p
	add_child(p)


## ler devolve o Comando do tick, venha ele de jogador, bot ou fantasma.
func entrar(dados: DadosCarrinho, ler: Callable, cor: Color, desvio := 0.0) -> Dictionary:
	var c := Carrinho.new()
	c.dados = dados
	c.pista = pista
	add_child(c)
	var v := VisualCarrinho.new(c, cor)
	add_child(v)
	var p := {"carrinho": c, "ler": ler, "visual": v, "desvio": desvio, "largou": false, "toque": INF, "segurando": true, "fim": -1.0}
	pilotos.append(p)
	_posicionar(p)
	return p


func reiniciar() -> void:
	relogio = -CONTAGEM
	fase = Fase.CONTAGEM
	for p in pilotos:
		_posicionar(p)
	mudou_fase.emit()


func _posicionar(p: Dictionary) -> void:
	p.carrinho.reiniciar(pista.metro_largada, p.desvio)
	p.visual.saltar()
	p.largou = false
	p.toque = INF
	p.segurando = true
	p.fim = -1.0


func _physics_process(dt: float) -> void:
	relogio += dt
	if fase == Fase.CONTAGEM and relogio >= 0.0:
		fase = Fase.CORRENDO
		mudou_fase.emit()
	for p in pilotos:
		var c: Comando = p.ler.call()
		if not p.largou:
			_ver_largada(p, c)
		p.carrinho.simular(c, dt)
		p.visual.registrar()
		if p.fim < 0.0 and p.carrinho.progresso >= pista.metro_chegada:
			p.fim = relogio
			chegou.emit(relogio)
			if p == pilotos[0]:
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
	arrancou.emit(q)
