class_name ModoTempo
extends Modo
## Contra o tempo, com o fantasma da melhor descida.

const NOMES := ["Sem medalha", "Bronze", "Prata", "Ouro"]
const PREMIOS := [0, 50, 100, 200]

var fantasma: Fantasma
var _recorde := 0.0


func montar() -> void:
	fantasma = Fantasma.new(corrida, jogador.carrinho)
	corrida.add_child(fantasma)
	fantasma.melhor = Progresso.ler_fantasma(chave())
	fantasma.vestir(Progresso.aparencia_fantasma(chave()))


func reiniciar() -> void:
	super()
	_recorde = Progresso.recorde(chave())
	fantasma.reiniciar()


func tick() -> void:
	fantasma.tick()


func aviso() -> String:
	return "Melhor: " + Painel.relogio(_recorde) if _recorde > 0.0 else ""


func resultado() -> Dictionary:
	var tempo: float = jogador.fim
	var antes := Progresso.recorde(chave())
	var medalha := CatalogoPistas.medalha(id_pista, tempo, chuva)
	var tinha := CatalogoPistas.medalha(id_pista, antes, chuva)
	var linhas: Array = [["Descida completa", 20]]
	linhas.append_array(_linha_raspoes())
	for m in range(tinha + 1, medalha + 1):
		linhas.append(["Medalha de %s" % NOMES[m].to_lower(), PREMIOS[m]])
	var titulo := Painel.relogio(tempo)
	if antes <= 0.0 or tempo < antes:
		if antes > 0.0:
			linhas.append(["Novo recorde, %.2f s mais rápido" % (antes - tempo), 30])
		Progresso.novo_recorde(chave(), tempo)
		Progresso.gravar_fantasma(chave(), fantasma.gravando, jogador.aparencia)
		fantasma.melhor = fantasma.gravando.duplicate()
		fantasma.vestir(jogador.aparencia)
	else:
		titulo += "  (+%.2f)" % (tempo - antes)
	return {"titulo": titulo, "linhas": linhas, "medalha": medalha}
