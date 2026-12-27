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
}
const BOTOES := {
	"frear": JOY_BUTTON_B, "abaixar": JOY_BUTTON_A, "empurrar": JOY_BUTTON_X, "reiniciar": JOY_BUTTON_Y,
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
			continue
		InputMap.add_action(nome, 0.2)
		for tecla: Key in ACOES[nome]:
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


func ler() -> Comando:
	var c := _comando
	c.direcao = Input.get_axis("virar_esquerda", "virar_direita")
	c.freio = Input.get_action_strength("frear")
	c.abaixar = Input.is_action_pressed("abaixar")
	c.empurrar = Input.is_action_pressed("empurrar")
	if toque:
		c.direcao = clampf(c.direcao + toque.direcao(), -1.0, 1.0)
		c.freio = maxf(c.freio, 1.0 if toque.apertado("frear") else 0.0)
		c.abaixar = c.abaixar or toque.apertado("abaixar")
		c.empurrar = c.empurrar or toque.tocando()
	# O corpo acompanha a direcao com atraso. Q e E jogam o peso antes da curva.
	var peso := Input.get_axis("peso_esquerda", "peso_direita")
	c.inclinar = peso if absf(peso) > 0.1 else c.direcao
	return c
