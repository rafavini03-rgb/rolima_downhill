class_name Painel
extends CanvasLayer
## Informacoes da corrida na tela e desfoque das bordas.

var corrida: Corrida
var carrinho: Carrinho
var _bordas := ColorRect.new()
var _velocidade: Label
var _tempo: Label
var _aviso: Label
var _ajuda: Label
var _chinelo := ProgressBar.new()
var _ate := 0.0
var _resta := 0.0


func _init(r: Corrida, c: Carrinho, com_toque: bool) -> void:
	corrida = r
	carrinho = c
	_bordas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bordas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://visual/bordas.gdshader")
	_bordas.material = m
	add_child(_bordas)
	_tempo = _texto(40, Control.PRESET_CENTER_TOP, Vector2(-150, 14), Vector2(300, 50))
	_velocidade = _texto(46, Control.PRESET_BOTTOM_LEFT, Vector2(28, -112), Vector2(300, 56))
	_velocidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_aviso = _texto(64, Control.PRESET_CENTER, Vector2(-400, -190), Vector2(800, 90))
	_ajuda = _texto(17, Control.PRESET_BOTTOM_RIGHT, Vector2(-900, -46), Vector2(880, 30))
	_ajuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ajuda.text = "" if com_toque else "A/D vira   Q/E joga o peso   W abaixa   S freia   ESPAÇO empurra   R recomeça   F1 piloto automático"
	_chinelo.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_chinelo.position = Vector2(28, -52)
	_chinelo.size = Vector2(190, 22)
	_chinelo.show_percentage = false
	_chinelo.max_value = 1.0
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color("3fa7e0")
	cheio.set_corner_radius_all(5)
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0, 0, 0, 0.45)
	fundo.set_corner_radius_all(5)
	_chinelo.add_theme_stylebox_override("fill", cheio)
	_chinelo.add_theme_stylebox_override("background", fundo)
	add_child(_chinelo)
	var nome := _texto(15, Control.PRESET_BOTTOM_LEFT, Vector2(28, -52), Vector2(190, 22))
	nome.text = "CHINELO"
	c.raspou.connect(func() -> void: avisar("RASPÃO!", 0.7))
	c.tombou.connect(func() -> void: avisar("EITA!", 1.2))
	c.perdeu_peca.connect(func(_n: int) -> void: avisar("PERDEU PEÇA", 1.0))
	r.arrancou.connect(func(q: int) -> void: avisar(["ARRANQUE PERFEITO!", "BOM ARRANQUE", "JÁ!"][q], 0.9))
	r.chegou.connect(func(t: float) -> void: avisar("CHEGOU! " + relogio(t), 60.0))


func _texto(tam: int, onde: Control.LayoutPreset, pos: Vector2, area: Vector2) -> Label:
	var l := Label.new()
	l.set_anchors_preset(onde)
	l.offset_left = pos.x
	l.offset_top = pos.y
	l.offset_right = pos.x + area.x
	l.offset_bottom = pos.y + area.y
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.14))
	l.add_theme_constant_override("outline_size", maxi(tam / 5, 5))
	add_child(l)
	return l


static func relogio(t: float) -> String:
	return "%d:%05.2f" % [int(t / 60.0), fmod(t, 60.0)]


func avisar(texto: String, dura: float) -> void:
	_aviso.text = texto
	_resta = dura


func limpar() -> void:
	_aviso.text = ""
	_resta = 0.0


func _process(dt: float) -> void:
	var v := carrinho.rapidez()
	(_bordas.material as ShaderMaterial).set_shader_parameter("forca", clampf((v - 13.0) / 14.0, 0.0, 1.0))
	_bordas.visible = v > 13.0
	_velocidade.text = "%d km/h" % roundi(v * 3.6)
	_chinelo.value = 1.0 - carrinho.desgaste
	if corrida.fase == Corrida.Fase.CONTAGEM:
		_aviso.text = str(ceili(-corrida.relogio))
		_tempo.text = relogio(0.0)
		return
	if corrida.fase == Corrida.Fase.CORRENDO:
		_tempo.text = relogio(corrida.relogio)
	if _resta > 0.0:
		_resta -= dt
	elif _aviso.text != "":
		_aviso.text = ""
