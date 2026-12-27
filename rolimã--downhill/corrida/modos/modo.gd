class_name Modo
extends RefCounted
## Regras de um modo: quem corre, o que conta e quanto paga. A pista e o carrinho nao sabem dele.

var corrida: Corrida
var id_pista := ""
var jogador: Dictionary
var raspoes := 0


## Poe os outros participantes na corrida.
func montar() -> void:
	pass


## A cada tick, depois da simulacao.
func tick() -> void:
	pass


func reiniciar() -> void:
	raspoes = 0


## Chamado uma vez quando o jogador chega. Devolve {titulo, linhas: [[texto, moedas]], medalha}.
func resultado() -> Dictionary:
	return {}


func _linha_raspoes() -> Array:
	var n := mini(raspoes, 12)
	return [["%d raspões" % raspoes if raspoes != 1 else "1 raspão", n * 3]] if raspoes > 0 else []
