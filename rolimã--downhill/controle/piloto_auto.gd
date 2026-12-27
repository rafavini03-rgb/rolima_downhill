class_name PilotoAuto
extends RefCounted
## Dirige seguindo o meio da pista e freando antes das curvas. Base dos futuros bots.

var carrinho: Carrinho
## 1 usa toda a aderencia que o carrinho tem. Menos que isso, dirige com cautela.
var ousadia := 0.92
## Onde passar em relacao ao centro, por metro da pista: [{de, ate, desvio}].
var desvios: Array = []
var _comando := Comando.new()


func _init(c: Carrinho) -> void:
	carrinho = c


func ler() -> Comando:
	var t := carrinho.pista.tracado
	var v := carrinho.rapidez()
	var s := carrinho.progresso
	var olhar := s + 4.0 + v * 0.42
	var desvio := 0.0
	for d: Dictionary in desvios:
		if olhar > d.de and olhar < d.ate:
			desvio = d.desvio
	var b := t.transformar(olhar)
	var alvo := b.origin + b.basis.x * desvio - carrinho.global_position
	var erro := wrapf(atan2(-alvo.x, -alvo.z) - carrinho.rumo, -PI, PI)
	var c := _comando
	c.direcao = clampf(-erro * 4.5, -1.0, 1.0)

	# Maior velocidade com que da para chegar em cada ponto a frente
	var limite := INF
	var segura := carrinho.dados.aderencia * (1.0 + carrinho.dados.bonus_inclinar) * ousadia
	var frenagem := carrinho.dados.freio * carrinho.eficiencia_freio() * 0.6
	var curva_perto := 0.0
	for i in range(0, 60, 3):
		var k := absf(t.curvatura_em(s + i))
		if i < 24:
			curva_perto = maxf(curva_perto, k)
		if k > 0.001:
			limite = minf(limite, sqrt(segura / k + 2.0 * frenagem * i))
	c.freio = clampf((v - limite) * 0.6, 0.0, 1.0)
	c.abaixar = c.freio == 0.0 and curva_perto < 0.012
	var k_frente := t.curvatura_em(s + v * 0.35)
	c.inclinar = signf(k_frente) if absf(k_frente) > 0.012 else c.direcao
	c.empurrar = true
	return c
