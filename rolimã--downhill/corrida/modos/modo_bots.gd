class_name ModoBots
extends Modo
## Corrida contra cinco bots, com as mesmas regras do jogador.

const QUANTOS := 5
## Rolima e cor de cada piloto quando ele e um bot.
const GOSTOS := {
	"zeca": ["tabua", "vermelho"], "tonha": ["porta", "rosa"], "bigode": ["sofa", "verde"], "pipoca": ["caixote", "azul"], "cida": ["tabua", "roxo"],
	"ligeirinho": ["tambor", "amarelo"], "severino": ["carrinho_de_mao", "laranja"], "caramelo": ["caixote", "vermelho"],
}
const PREMIOS := [100, 70, 50, 35, 25, 15]
const FATOR := {"facil": 1.0, "medio": 1.4, "dificil": 2.0}

var dificuldade := "medio"
var bots: Array[PilotoAuto] = []


## Quem corre contra o jogador, sem repetir o piloto dele.
func _rivais() -> Array:
	var r := CatalogoPilotos.PILOTOS.keys()
	r.erase(jogador.get("aparencia", {}).get("piloto", ""))
	r.shuffle()
	return r.slice(0, QUANTOS)


func montar() -> void:
	# As pecas dos bots acompanham as do jogador, para a oficina nao acabar com a disputa
	var n := Oficina.meus_niveis()
	var media := roundi((n.rodas + n.eixo + n.freio) / 3.0)
	var nivel: int = {"facil": 0, "medio": media, "dificil": mini(media + 1, 3)}[dificuldade]
	var i := 0
	for id: String in _rivais():
		var gosto: Array = GOSTOS[id]
		var dados := CatalogoPilotos.ajustar(Oficina.montar(CatalogoCarrinhos.dados(gosto[0]), {"rodas": nivel, "eixo": nivel, "freio": nivel}), id)
		var lugar := i + 1
		var p := corrida.entrar(CatalogoPilotos.PILOTOS[id].nome, dados, {"carro": gosto[0], "piloto": id, "cor": Oficina.CORES[gosto[1]]}, [-2.4, 0.0, 2.4][lugar % 3], true, 2.6 * (lugar / 3))
		var b := PilotoAuto.new(p.carrinho, randi())
		b.habilitar(PilotoAuto.DIFICULDADES[dificuldade])
		# Cada um tem seu jeito: uns arriscam mais, uns preferem um lado
		b.ousadia *= 1.0 + 0.035 * (i - 2)
		b.faixa = [-0.8, 0.7, 0.0, 0.4, -0.4][i]
		b.reiniciar()
		p.ler = func() -> Comando: return b.ler(corrida.relogio)
		bots.append(b)
		i += 1


func reiniciar() -> void:
	super()
	for b in bots:
		b.reiniciar()


func _nomes_em_ordem() -> String:
	var t := ""
	var i := 0
	for p in corrida.ordem():
		i += 1
		t += "%dº %s   " % [i, p.nome]
	return t.strip_edges()


func resultado() -> Dictionary:
	var lugar := corrida.posicao(jogador)
	var linhas: Array = [["%dº lugar" % lugar, roundi(PREMIOS[lugar - 1] * FATOR[dificuldade])]]
	linhas.append_array(_linha_raspoes())
	_bonus_chuva(linhas)
	return {"titulo": "VITÓRIA!" if lugar == 1 else "%dº LUGAR" % lugar, "linhas": linhas, "medalha": maxi(4 - lugar, 0), "tempo": jogador.fim, "ordem": _nomes_em_ordem()}
