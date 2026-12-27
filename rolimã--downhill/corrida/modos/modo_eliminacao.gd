class_name ModoEliminacao
extends ModoBots
## De tempos em tempos o ultimo colocado sai. Vence quem sobrar ou cruzar a chegada primeiro.

const PRIMEIRA := 15.0
const INTERVALO := 9.0

var _proxima := PRIMEIRA


func reiniciar() -> void:
	super()
	_proxima = PRIMEIRA


func _vivos() -> Array[Dictionary]:
	return corrida.ordem().filter(func(p: Dictionary) -> bool: return p.fora < 0.0)


func tick() -> void:
	if corrida.fase != Corrida.Fase.CORRENDO or corrida.relogio < _proxima:
		return
	_proxima += INTERVALO
	var vivos := _vivos()
	if vivos.size() > 1 and vivos[-1].fim < 0.0:
		corrida.eliminar(vivos[-1])
	if _vivos().size() == 1 and jogador.fora < 0.0:
		corrida.encerrar()


func aviso() -> String:
	if corrida.fase != Corrida.Fase.CORRENDO:
		return "O último sai a cada %d segundos" % INTERVALO
	var falta := ceili(_proxima - corrida.relogio)
	var perigo := corrida.posicao(jogador) == _vivos().size()
	return ("CUIDADO! Você sai em %d" if perigo else "Próximo a sair em %d") % falta


func resultado() -> Dictionary:
	var r := super()
	if jogador.fora >= 0.0:
		r.titulo = "ELIMINADO EM %dº" % corrida.posicao(jogador)
		r.tempo = jogador.fora
	return r
