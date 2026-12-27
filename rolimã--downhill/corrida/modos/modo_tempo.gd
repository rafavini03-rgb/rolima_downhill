class_name ModoTempo
extends Modo
## Contra o tempo, com o fantasma da melhor descida.

const NOMES := ["Sem medalha", "Bronze", "Prata", "Ouro"]
const PREMIOS := [0, 50, 100, 200]

var fantasma: Fantasma


func montar() -> void:
	fantasma = Fantasma.new(corrida, jogador.carrinho)
	corrida.add_child(fantasma)
	fantasma.melhor = Progresso.ler_fantasma(id_pista)


func reiniciar() -> void:
	super()
	fantasma.reiniciar()


func tick() -> void:
	fantasma.tick()


func resultado() -> Dictionary:
	var tempo: float = jogador.fim
	var antes := Progresso.recorde(id_pista)
	var medalha := CatalogoPistas.medalha(id_pista, tempo)
	var tinha := CatalogoPistas.medalha(id_pista, antes)
	var linhas: Array = [["Descida completa", 20]]
	linhas.append_array(_linha_raspoes())
	for m in range(tinha + 1, medalha + 1):
		linhas.append(["Medalha de %s" % NOMES[m].to_lower(), PREMIOS[m]])
	var titulo := Painel.relogio(tempo)
	if antes <= 0.0 or tempo < antes:
		if antes > 0.0:
			linhas.append(["Novo recorde, %.2f s mais rápido" % (antes - tempo), 30])
		Progresso.novo_recorde(id_pista, tempo)
		Progresso.gravar_fantasma(id_pista, fantasma.gravando)
		fantasma.melhor = fantasma.gravando.duplicate()
	else:
		titulo += "  (+%.2f)" % (tempo - antes)
	return {"titulo": titulo, "linhas": linhas, "medalha": medalha}
