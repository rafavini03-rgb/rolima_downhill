class_name PilotoAuto
extends RefCounted
## Dirige pelos mesmos comandos do jogador. Os bots sao isto com habilidade e erros diferentes.

const DIFICULDADES := {
	"facil": {"nome": "Fácil", "ousadia": 0.62, "erros": 0.13, "atalho": 0.15, "abaixa": 0.35, "arranque": [0.1, 0.5]},
	"medio": {"nome": "Médio", "ousadia": 0.85, "erros": 0.07, "atalho": 0.4, "abaixa": 0.8, "arranque": [0.35, 0.85]},
	"dificil": {"nome": "Difícil", "ousadia": 1.0, "erros": 0.025, "atalho": 0.65, "abaixa": 1.0, "arranque": [0.7, 1.0]},
}

var carrinho: Carrinho
## 1 usa toda a aderencia que o carrinho tem. Menos que isso, dirige com cautela.
var ousadia := 0.95
## Chance de errar por segundo.
var erros := 0.0
var chance_atalho := 0.0
var abaixa := 1.0
var arranque := [1.0, 1.0]
## Faixa preferida, de -1 a 1 da meia largura.
var faixa := 0.0
## Segundos em que toca para empurrar.
var toque_largada := 0.0

var _sorte := RandomNumberGenerator.new()
var _comando := Comando.new()
var _vai := {}  # atalho -> decidiu entrar
var _erro_ate := -1.0
var _erro := 0  # 1 vira torto, 2 esquece o freio, 3 freia sem precisar
var _torto := 0.0
var _preso := 0.0
var _abaixa_agora := true
var _troca := 0.0


func _init(c: Carrinho, semente := 0) -> void:
	carrinho = c
	_sorte.seed = semente


func habilitar(d: Dictionary) -> void:
	ousadia = d.ousadia
	erros = d.erros
	chance_atalho = d.atalho
	abaixa = d.abaixa
	arranque = d.arranque


## Novos sorteios a cada corrida.
func reiniciar() -> void:
	_vai.clear()
	_erro_ate = -1.0
	_preso = 0.0
	var x := _sorte.randf()
	toque_largada = 0.05
	if x > arranque[0]:
		toque_largada = 0.18
	if x > arranque[1]:
		toque_largada = 9.0
	for a in carrinho.pista.atalhos:
		_vai[a] = _sorte.randf() < chance_atalho


func forcar_atalhos(sim: bool) -> void:
	chance_atalho = 1.0 if sim else 0.0
	reiniciar()


## Linha e metro que estarao d metros a frente, seguindo a rota escolhida.
func _adiante(d: float) -> Array:
	var c := carrinho
	var s := c.metro + d
	if c.atalho:
		if s > c.atalho.linha.comprimento - 2.0:
			return [null, c.atalho.sai + s - c.atalho.linha.comprimento]
		return [c.atalho, s]
	for a: Atalho in _vai:
		if _vai[a] and c.metro < a.entra + a.solto_de and s > a.entra:
			var m := s - a.entra
			if m > a.linha.comprimento - 2.0:
				return [null, a.sai + m - a.linha.comprimento]
			return [a, m]
	return [null, s]


func ler(relogio := 1.0) -> Comando:
	var c := _comando
	var k := carrinho
	var v := k.rapidez()
	c.empurrar = relogio >= toque_largada
	if k.estado != Carrinho.Estado.CORRENDO:
		c.direcao = 0.0
		c.freio = 0.0
		c.abaixar = false
		return c
	_sortear_erro(relogio)

	var onde := _adiante(4.0 + v * 0.42)
	var linha: Tracado = onde[0].linha if onde[0] else k.pista.tracado
	var meia := maxf(linha.largura_em(onde[1]) * 0.5 - 0.75, 0.0)
	var desvio := _desviar(onde[0], onde[1], v, clampf(faixa, -1, 1) * meia * 0.6, meia)
	var b := linha.transformar(onde[1])
	var alvo := b.origin + b.basis.x * desvio - k.global_position
	var falta := wrapf(atan2(-alvo.x, -alvo.z) - k.rumo, -PI, PI)
	c.direcao = clampf(-falta * 4.5, -1.0, 1.0)
	if _erro == 1:
		c.direcao = clampf(c.direcao + _torto, -1.0, 1.0)

	# Maior velocidade com que da para chegar em cada ponto a frente
	var limite := INF
	var segura := k.dados.aderencia * (1.0 + k.dados.bonus_inclinar) * ousadia * (Carrinho.NA_CHUVA if k.pista.chuva else 1.0)
	var frenagem := k.dados.freio * k.eficiencia_freio() * 0.55
	var curva_perto := 0.0
	for i in range(0, 60, 4):
		var q := _adiante(i)
		var cv := absf((q[0].linha if q[0] else k.pista.tracado).curvatura_em(q[1]))
		var pega := segura
		pega *= Carrinho.PISOS[q[0].piso if q[0] else k.pista.piso_rua].aderencia
		if i < 24:
			curva_perto = maxf(curva_perto, cv)
		if cv > 0.001:
			limite = minf(limite, sqrt(pega / cv + 2.0 * frenagem * i))
	c.freio = clampf((v - limite) * 0.6, 0.0, 1.0)
	if _erro == 2:
		c.freio = 0.0
	elif _erro == 3:
		c.freio = 0.7
	if relogio > _troca:
		_troca = relogio + 2.5
		_abaixa_agora = _sorte.randf() < abaixa
	c.abaixar = _abaixa_agora and c.freio == 0.0 and curva_perto < 0.012 and k.atalho == null
	var perto := _adiante(v * 0.35)
	var kf := (perto[0].linha if perto[0] else k.pista.tracado as Tracado).curvatura_em(perto[1])
	c.inclinar = signf(kf) if absf(kf) > 0.012 else c.direcao
	return c


func _sortear_erro(relogio: float) -> void:
	if relogio < _erro_ate:
		return
	_erro = 0
	if erros > 0.0 and _sorte.randf() < erros / 60.0:
		_erro = _sorte.randi_range(1, 3)
		_torto = _sorte.randf_range(0.5, 0.9) * (1.0 if _sorte.randf() < 0.5 else -1.0)
		_erro_ate = relogio + _sorte.randf_range(0.35, 0.8)


## Escolhe por onde passar para nao bater no que esta na frente.
func _desviar(atalho: Atalho, s: float, v: float, quero: float, meia: float) -> float:
	var melhor := quero
	var nota := -INF
	var opcoes := [quero, -meia, -meia * 0.5, 0.0, meia * 0.5, meia]
	for d: float in opcoes:
		var n := -absf(d - quero) * 0.15 - absf(d - carrinho.lateral) * 0.12
		for o in carrinho.pista.obstaculos:
			var ds: float = o.s - s
			if o.atalho != atalho or ds < -4.0 - v * 0.42 or ds > v * 0.9 + 4.0:
				continue
			var folga: float = absf(o.desvio - d) - o.raio - 0.42
			if folga < 0.75:
				n -= (0.75 - folga) * 6.0
		for o in carrinho.pista.buracos:
			var ds: float = o.s - s
			if o.atalho == atalho and ds > -3.0 - v * 0.42 and ds < v * 0.6 and absf(o.desvio - d) < o.raio + 0.5:
				n -= 1.2
		for o in carrinho.pista.manchas:
			var ds: float = o.s - s
			if o.atalho == atalho and ds > -3.0 - v * 0.42 and ds < v * 0.7 + o.m * 0.5 and absf(o.desvio - d) < o.largura * 0.5 + 0.2:
				n -= 0.7
		if n > nota:
			nota = n
			melhor = d
	return melhor
