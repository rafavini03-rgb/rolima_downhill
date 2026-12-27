class_name Painel
extends CanvasLayer
## Informacoes da corrida na tela e desfoque das bordas.

var corrida: Corrida
var jogador: Dictionary
var carrinho: Carrinho
var modo: Modo
var _bordas := ColorRect.new()
var _velocidade: Label
var _tempo: Label
var _sub: Label
var _posicao: Label
var _aviso: Label
var _pecas: Label
var _chinelo := ProgressBar.new()
var _vacuo := ProgressBar.new()
var _resta := 0.0
var _contou := 0


func _init(r: Corrida, p: Dictionary, m0: Modo) -> void:
	corrida = r
	modo = m0
	jogador = p
	carrinho = p.carrinho
	var c := carrinho
	_bordas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bordas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://visual/bordas.gdshader")
	_bordas.material = m
	add_child(_bordas)
	_tempo = _texto(40, Control.PRESET_CENTER_TOP, Vector2(-150, 14), Vector2(300, 50))
	_sub = _texto(18, Control.PRESET_CENTER_TOP, Vector2(-200, 62), Vector2(400, 28))
	_posicao = _texto(50, Control.PRESET_TOP_LEFT, Vector2(28, 14), Vector2(220, 60))
	_posicao.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_velocidade = _texto(46, Control.PRESET_BOTTOM_LEFT, Vector2(28, -124), Vector2(300, 56))
	_velocidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_pecas = _texto(18, Control.PRESET_BOTTOM_LEFT, Vector2(28, -152), Vector2(300, 28))
	_pecas.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_pecas.add_theme_color_override("font_color", Color("ff9a5a"))
	_aviso = _texto(64, Control.PRESET_CENTER, Vector2(-500, -190), Vector2(1000, 90))
	add_child(Trajeto.new(r, p))
	_barra(_chinelo, "CHINELO", -64, Color("3fa7e0"))
	_barra(_vacuo, "VÁCUO", -36, Color("f2b91e"))
	c.raspou.connect(func() -> void: avisar("RASPÃO!", 0.7))
	c.tombou.connect(func() -> void: avisar("EITA!", 1.2))
	c.perdeu_peca.connect(func(_n: int) -> void: avisar("PERDEU PEÇA", 1.0))
	r.arrancou.connect(func(q: Dictionary, n: int) -> void:
		if q == jogador:
			avisar(["ARRANQUE PERFEITO!", "BOM ARRANQUE", "JÁ!"][n], 0.9))


func _barra(b: ProgressBar, nome: String, y: float, cor: Color) -> void:
	b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	b.offset_left = 28
	b.offset_right = 218
	b.offset_top = y
	b.offset_bottom = y + 22
	b.show_percentage = false
	b.max_value = 1.0
	b.step = 0.001
	for par: Array in [["fill", cor], ["background", Color(0, 0, 0, 0.45)]]:
		var e := StyleBoxFlat.new()
		e.bg_color = par[1]
		e.set_corner_radius_all(5)
		b.add_theme_stylebox_override(par[0], e)
	add_child(b)
	_texto(15, Control.PRESET_BOTTOM_LEFT, Vector2(28, y), Vector2(190, 22)).text = nome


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
	_contou = 0


func _process(dt: float) -> void:
	var v := carrinho.rapidez()
	var forca: float = clampf((v - 13.0) / 14.0, 0.0, 1.0) * Ajustes.ler("desfoque")
	(_bordas.material as ShaderMaterial).set_shader_parameter("forca", forca)
	_bordas.visible = forca > 0.01
	_velocidade.text = "%d km/h" % roundi(v * 3.6)
	_chinelo.value = 1.0 - carrinho.desgaste
	_vacuo.value = carrinho.vacuo
	_pecas.text = "" if carrinho.pecas_perdidas == 0 else "Peças perdidas: %d" % carrinho.pecas_perdidas
	var dentro := corrida.pilotos.filter(func(p: Dictionary) -> bool: return p.fora < 0.0).size()
	_posicao.text = "%dº/%d" % [corrida.posicao(jogador), maxi(dentro, 1)] if corrida.pilotos.size() > 1 else ""
	_sub.text = modo.aviso()
	if corrida.fase == Corrida.Fase.CONTAGEM:
		var n := ceili(-corrida.relogio)
		if n != _contou and n > 0:
			_contou = n
			Sons.tocar("bip")
		_aviso.text = str(n)
		_tempo.text = relogio(maxf(modo.relogio(), 0.0))
		return
	if _contou > 0:
		_contou = 0
		Sons.tocar("ja")
	if corrida.fase == Corrida.Fase.CORRENDO:
		_tempo.text = relogio(modo.relogio())
	elif jogador.fim >= 0.0:
		_tempo.text = relogio(modo.relogio() if modo is ModoLatas else jogador.fim)
	if _resta > 0.0:
		_resta -= dt
	elif _aviso.text != "":
		_aviso.text = ""
