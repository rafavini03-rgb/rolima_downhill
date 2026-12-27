class_name Modo
extends RefCounted
## Regras de um modo: quem corre, o que conta e quanto paga. A pista e o carrinho nao sabem dele.

## Como cada modo aparece no menu.
const MODOS := {
	"tempo": {"nome": "Contra o tempo", "texto": "Você, a ladeira e o fantasma da sua melhor descida."},
	"bots": {"nome": "Corrida", "texto": "Seis na largada. Vale vácuo, encontrão e atalho."},
	"copa": {"nome": "Campeonato", "texto": "Várias pistas, pontos por posição e troféu no fim."},
	"eliminacao": {"nome": "Eliminação", "texto": "De tempos em tempos, o último sai. Sobre até o fim."},
	"latas": {"nome": "Caça às latinhas", "texto": "Junte latinhas antes de o tempo acabar. As douradas valem 5."},
	"diario": {"nome": "Desafio do dia", "texto": "Mesma pista, piloto e rolimã para todos. Muda à meia-noite."},
}

var corrida: Corrida
var id_pista := ""
var chuva := false
var jogador: Dictionary
var raspoes := 0


static func criar(id: String) -> Modo:
	match id:
		"bots": return ModoBots.new()
		"copa": return ModoCopa.new()
		"eliminacao": return ModoEliminacao.new()
		"latas": return ModoLatas.new()
		"diario": return ModoDiario.new()
	return ModoTempo.new()


func chave() -> String:
	return CatalogoPistas.chave(id_pista, chuva)


## Poe os outros participantes na corrida.
func montar() -> void:
	pass


## A cada tick, depois da simulacao.
func tick() -> void:
	pass


func reiniciar() -> void:
	raspoes = 0


## Linha embaixo do relogio durante a corrida.
func aviso() -> String:
	return ""


## Relogio que aparece no alto. Alguns modos contam para tras.
func relogio() -> float:
	return corrida.relogio


## Chamado uma vez quando o jogador chega. Devolve {titulo, linhas: [[texto, moedas]], medalha}
## e, se quiser, {tempo, ordem, proxima, sem_repetir}.
func resultado() -> Dictionary:
	return {}


func _linha_raspoes() -> Array:
	var n := mini(raspoes, 12)
	return [["%d raspões" % raspoes if raspoes != 1 else "1 raspão", n * 3]] if raspoes > 0 else []


func _bonus_chuva(linhas: Array) -> void:
	if not chuva:
		return
	var soma := 0
	for l: Array in linhas:
		soma += l[1]
	linhas.append(["Correu na chuva", roundi(soma * 0.25)])
