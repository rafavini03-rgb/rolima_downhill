class_name ControleJogador
extends Node
## Junta teclado, controle e toque em um Comando. Unico lugar que le entradas de corrida.

const ACOES := {
	"virar_esquerda": [KEY_A, KEY_LEFT],
	"virar_direita": [KEY_D, KEY_RIGHT],
	"peso_esquerda": [KEY_Q],
	"peso_direita": [KEY_E],
	"frear": [KEY_S, KEY_DOWN],
	"abaixar": [KEY_W, KEY_UP],
	"empurrar": [KEY_SPACE],
	"reiniciar": [KEY_R],
	"pausar": [KEY_ESCAPE],
}
const NOMES := {
	"virar_esquerda": "Virar à esquerda", "virar_direita": "Virar à direita", "peso_esquerda": "Peso à esquerda", "peso_direita": "Peso à direita",
	"frear": "Frear", "abaixar": "Abaixar", "empurrar": "Empurrar", "reiniciar": "Recomeçar", "pausar": "Pausar",
}
const BOTOES := {
	"frear": JOY_BUTTON_B, "abaixar": JOY_BUTTON_A, "empurrar": JOY_BUTTON_X, "reiniciar": JOY_BUTTON_Y, "pausar": JOY_BUTTON_START,
	"virar_esquerda": JOY_BUTTON_DPAD_LEFT, "virar_direita": JOY_BUTTON_DPAD_RIGHT,
}
const EIXOS := {
	"virar_esquerda": [JOY_AXIS_LEFT_X, -1.0], "virar_direita": [JOY_AXIS_LEFT_X, 1.0],
	"peso_esquerda": [JOY_AXIS_RIGHT_X, -1.0], "peso_direita": [JOY_AXIS_RIGHT_X, 1.0],
	"frear": [JOY_AXIS_TRIGGER_LEFT, 1.0], "abaixar": [JOY_AXIS_TRIGGER_RIGHT, 1.0],
}

var toque: Toque
var _comando := Comando.new()


static func registrar_acoes() -> void:
	for nome: String in ACOES:
		if InputMap.has_action(nome):
			InputMap.action_erase_events(nome)
		else:
			InputMap.add_action(nome, 0.2)
		for tecla: int in teclas_de(nome):
			var e := InputEventKey.new()
			e.physical_keycode = tecla
			InputMap.action_add_event(nome, e)
		if BOTOES.has(nome):
			var b := InputEventJoypadButton.new()
			b.button_index = BOTOES[nome]
			b.device = -1
			InputMap.action_add_event(nome, b)
		if EIXOS.has(nome):
			var m := InputEventJoypadMotion.new()
			m.axis = EIXOS[nome][0]
			m.axis_value = EIXOS[nome][1]
			m.device = -1
			InputMap.action_add_event(nome, m)


## A primeira tecla e a que o jogador escolhe. A segunda e fixa, se ninguem mais a usa.
static func teclas_de(nome: String) -> Array:
	var minhas: Dictionary = Ajustes.ler("teclas")
	var t: Array = ACOES[nome].duplicate()
	if minhas.has(nome):
		t[0] = int(minhas[nome])
	for outra: String in minhas:
		if outra != nome:
			t.erase(int(minhas[outra]))
	return t


static func mudar_tecla(nome: String, tecla: int) -> void:
	var minhas: Dictionary = Ajustes.ler("teclas").duplicate()
	for outra: String in ACOES:
		# Se outra acao usava a tecla, as duas trocam
		if outra != nome and teclas_de(outra).has(tecla) and teclas_de(outra)[0] == tecla:
			var atual := teclas_de(nome)
			minhas[outra] = atual[0] if atual else KEY_NONE
	minhas[nome] = tecla
	Ajustes.mudar("teclas", minhas)
	registrar_acoes()


## Gira o aparelho como um volante.
func _inclinacao_aparelho() -> float:
	if not Ajustes.ler("inclinar"):
		return 0.0
	var a := Input.get_accelerometer()
	if a.length() < 1.0:
		return 0.0
	var x := a.x / a.length() * (1.0 if not Ajustes.ler("inclinar_inverte") else -1.0)
	var cheio := lerpf(0.6, 0.2, Ajustes.ler("inclinar_forca"))
	return clampf(signf(x) * maxf(absf(x) - 0.03, 0.0) / cheio, -1.0, 1.0)


func ler() -> Comando:
	var c := _comando
	c.direcao = Input.get_axis("virar_esquerda", "virar_direita")
	c.freio = Input.get_action_strength("frear")
	c.abaixar = Input.is_action_pressed("abaixar")
	c.empurrar = Input.is_action_pressed("empurrar")
	if toque:
		c.direcao = clampf(c.direcao + toque.direcao() + _inclinacao_aparelho(), -1.0, 1.0)
		c.freio = maxf(c.freio, 1.0 if toque.apertado("frear") else 0.0)
		c.abaixar = c.abaixar or toque.apertado("abaixar")
		c.empurrar = c.empurrar or toque.tocando()
	# O corpo acompanha a direcao com atraso. Q e E jogam o peso antes da curva.
	var peso := Input.get_axis("peso_esquerda", "peso_direita")
	c.inclinar = peso if absf(peso) > 0.1 else c.direcao
	return c
