class_name ModoBots
extends Modo
## Corrida contra cinco bots, com as mesmas regras do jogador.

const NOMES := ["Zeca", "Tonha", "Bigode", "Pipoca", "Ligeirinho"]
const CORES := [Color("2f6fd0"), Color("e85a9b"), Color("2f9e4f"), Color("f2b91e"), Color("7d4bc4")]
const CAMISAS := [Color("e8e8ee"), Color("7ad0c0"), Color("d9543f"), Color("5a86d8"), Color("4bbf5f")]
const PREMIOS := [100, 70, 50, 35, 25, 15]
const FATOR := {"facil": 1.0, "medio": 1.4, "dificil": 2.0}

var dificuldade := "medio"
var bots: Array[PilotoAuto] = []


func montar() -> void:
	# As pecas dos bots acompanham as do jogador, para a oficina nao acabar com a disputa
	var n := Oficina.meus_niveis()
	var media := roundi((n.rodas + n.eixo + n.freio) / 3.0)
	var nivel: int = {"facil": 0, "medio": media, "dificil": mini(media + 1, 3)}[dificuldade]
	var dados := Oficina.montar(load("res://carrinho/tabua.tres"), {"rodas": nivel, "eixo": nivel, "freio": nivel})
	for i in NOMES.size():
		var lugar := i + 1
		var p := corrida.entrar(NOMES[i], dados, CORES[i], [-2.4, 0.0, 2.4][lugar % 3], true, 2.6 * (lugar / 3), CAMISAS[i])
		var b := PilotoAuto.new(p.carrinho, randi())
		b.habilitar(PilotoAuto.DIFICULDADES[dificuldade])
		# Cada um tem seu jeito: uns arriscam mais, uns preferem um lado
		b.ousadia *= 1.0 + 0.035 * (i - 2)
		b.faixa = [-0.8, 0.7, 0.0, 0.4, -0.4][i]
		b.reiniciar()
		p.ler = func() -> Comando: return b.ler(corrida.relogio)
		bots.append(b)


func reiniciar() -> void:
	super()
	for b in bots:
		b.reiniciar()


func resultado() -> Dictionary:
	var lugar := corrida.posicao(jogador)
	var linhas: Array = [["%dº lugar" % lugar, roundi(PREMIOS[lugar - 1] * FATOR[dificuldade])]]
	linhas.append_array(_linha_raspoes())
	return {"titulo": "VITÓRIA!" if lugar == 1 else "%dº LUGAR" % lugar, "linhas": linhas, "medalha": maxi(4 - lugar, 0), "tempo": jogador.fim,
		"ordem": "   ".join(corrida.ordem().map(func(p: Dictionary) -> String: return p.nome))}
