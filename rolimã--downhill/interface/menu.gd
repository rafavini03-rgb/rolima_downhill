class_name Menu
extends CanvasLayer
## Todas as telas fora da corrida. Avisa o que o jogador escolheu e nao mexe na corrida.

signal correr(modo: String, dificuldade: String)
signal continuar
signal recomecar
signal sair_da_corrida
signal pintou

const AMARELO := Color("ffcf3f")
const ESCURO := Color(0.09, 0.07, 0.16, 0.88)

var tela := ""
var _raiz := Control.new()
var _volta := ""  # tela para onde o botao Voltar leva
var _aba := "Som"
var _espera_tecla := ""
var _ultimo_resultado := {}
var _editor: Toque


func _init() -> void:
	layer = 10
	process_mode = PROCESS_MODE_ALWAYS
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.theme = _tema()
	add_child(_raiz)


static func _caixa(cor: Color, borda := Color.TRANSPARENT, raio := 10) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = cor
	e.set_corner_radius_all(raio)
	e.content_margin_left = 18
	e.content_margin_right = 18
	e.content_margin_top = 9
	e.content_margin_bottom = 9
	if borda.a > 0.0:
		e.border_color = borda
		e.set_border_width_all(3)
	return e


static func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 22
	t.set_stylebox("normal", "Button", _caixa(Color("2f6fd0")))
	t.set_stylebox("hover", "Button", _caixa(Color("4486ec")))
	t.set_stylebox("pressed", "Button", _caixa(Color("e23d3d")))
	t.set_stylebox("disabled", "Button", _caixa(Color(0.3, 0.3, 0.38, 0.8)))
	var foco := _caixa(Color.TRANSPARENT, AMARELO)
	foco.draw_center = false
	t.set_stylebox("focus", "Button", foco)
	for e: String in ["normal", "hover", "pressed", "hover_pressed"]:
		t.set_stylebox(e, "CheckButton", _caixa(Color(1, 1, 1, 0.07 if e == "normal" or e == "pressed" else 0.14)))
	t.set_color("font_pressed_color", "CheckButton", Color.WHITE)
	t.set_color("font_hover_pressed_color", "CheckButton", Color.WHITE)
	t.set_stylebox("focus", "CheckButton", foco)
	t.set_stylebox("focus", "HSlider", foco)
	t.set_stylebox("panel", "PanelContainer", _caixa(ESCURO, Color.TRANSPARENT, 16))
	t.set_constant("separation", "VBoxContainer", 10)
	t.set_constant("separation", "HBoxContainer", 12)
	return t


func fechar() -> void:
	tela = ""
	_espera_tecla = ""
	for n in _raiz.get_children():
		n.queue_free()
	_editor = null


## Coluna dentro de um painel. lado: -1 esquerda, 0 centro.
func _coluna(lado: int, largura: float, rolar := false) -> VBoxContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size.x = largura
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for l: String in ["left", "right"]:
		margem.add_theme_constant_override("margin_" + l, 44)
	for l: String in ["top", "bottom"]:
		margem.add_theme_constant_override("margin_" + l, 22)
	margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(margem)
	margem.add_child(p)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if lado < 0 else Control.SIZE_SHRINK_CENTER
	p.size_flags_vertical = Control.SIZE_FILL if rolar else Control.SIZE_SHRINK_CENTER
	var v := VBoxContainer.new()
	p.add_child(v)
	return v


func _rotulo(pai: Node, texto: String, tam := 22, cor := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
	return l


func _botao(pai: Node, texto: String, faz: Callable, altura := 52.0) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size.y = altura
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void:
		Sons.tocar("clique")
		faz.call())
	pai.add_child(b)
	return b


func _abrir(nome: String, volta := "") -> void:
	fechar()
	tela = nome
	_volta = volta


func inicio() -> void:
	_abrir("inicio")
	var v := _coluna(-1, 400)
	_rotulo(v, "ROLIMÃ", 72, AMARELO)
	_rotulo(v, "DOWNHILL", 34)
	_moedas(v)
	_botao(v, "Contra o tempo", func() -> void: correr.emit("tempo", "")).grab_focus()
	_botao(v, "Corrida contra bots", dificuldade)
	_botao(v, "Oficina", oficina)
	_botao(v, "Ajustes", ajustes.bind("inicio"))
	if not OS.has_feature("mobile"):
		_botao(v, "Sair", func() -> void: get_tree().quit())
	var info: Dictionary = CatalogoPistas.PISTAS["ladeira"]
	var r := Progresso.recorde("ladeira")
	_rotulo(v, "%s   Melhor: %s" % [info.nome, Painel.relogio(r) if r > 0.0 else "ainda não"], 17)
	_rotulo(v, "Ouro %s   Prata %s   Bronze %s" % [Painel.relogio(info.medalhas[0]), Painel.relogio(info.medalhas[1]), Painel.relogio(info.medalhas[2])], 15, Color("cfcbe0"))
	_rotulo(v, "Versão " + str(ProjectSettings.get_setting("application/config/version")), 13, Color("a8a4bd"))


func _moedas(pai: Node) -> void:
	_rotulo(pai, "%d moedas" % Progresso.moedas(), 24, AMARELO)


func dificuldade() -> void:
	_abrir("dificuldade", "inicio")
	var v := _coluna(-1, 400)
	_rotulo(v, "Corrida contra bots", 32, AMARELO)
	_rotulo(v, "Cinco rivais, mesma física para todos.", 18)
	for d: String in PilotoAuto.DIFICULDADES:
		var b := _botao(v, "%s   (até %d moedas)" % [PilotoAuto.DIFICULDADES[d].nome, roundi(ModoBots.PREMIOS[0] * ModoBots.FATOR[d])], func() -> void:
			Ajustes.mudar("dificuldade", d)
			correr.emit("bots", d))
		if d == Ajustes.ler("dificuldade"):
			b.grab_focus()
	_botao(v, "Voltar", inicio)


func oficina(foco := "rodas") -> void:
	_abrir("oficina", "inicio")
	var v := _coluna(-1, 520)
	_rotulo(v, "Oficina", 36, AMARELO)
	_moedas(v)
	for p: String in Oficina.PECAS:
		var n := Progresso.nivel(p)
		var cheio := n >= Oficina.PRECOS.size()
		_rotulo(v, "%s  %s" % [Oficina.PECAS[p].nome, "●".repeat(n) + "○".repeat(Oficina.PRECOS.size() - n)], 22)
		_rotulo(v, Oficina.PECAS[p].texto, 16, Color("cfcbe0"))
		var b := _botao(v, "No máximo" if cheio else "Melhorar por %d" % Oficina.PRECOS[n], func() -> void:
			if Oficina.comprar(p):
				Sons.tocar("moeda")
				pintou.emit()
				oficina(p), 44)
		b.disabled = cheio or Progresso.moedas() < Oficina.PRECOS[n]
		if p == foco and not b.disabled:
			b.grab_focus()
	_rotulo(v, "Pintura: cor nova custa %d" % Oficina.PRECO_COR, 20)
	var g := HBoxContainer.new()
	g.add_theme_constant_override("separation", 6)
	v.add_child(g)
	for c: String in Oficina.CORES:
		var b := _botao(g, "✓" if c == Progresso.cor() else ("" if Progresso.tem_cor(c) else "$"), func() -> void:
			if Oficina.pintar(c):
				pintou.emit()
				oficina(c), 48)
		b.tooltip_text = c
		b.disabled = not Progresso.tem_cor(c) and Progresso.moedas() < Oficina.PRECO_COR
		for e: String in ["normal", "hover", "pressed", "disabled"]:
			var cor: Color = Oficina.CORES[c]
			b.add_theme_stylebox_override(e, _caixa(cor if e != "disabled" else cor.darkened(0.45), Color.WHITE if c == Progresso.cor() else Color.TRANSPARENT))
		if c == foco:
			b.grab_focus()
	var volta := _botao(v, "Voltar", inicio)
	if _raiz.get_viewport().gui_get_focus_owner() == null:
		volta.grab_focus()


func ajustes(volta := "inicio", aba := "") -> void:
	if aba != "":
		_aba = aba
	_abrir("ajustes", volta)
	var v := _coluna(0, 780, true)
	_rotulo(v, "Ajustes", 32, AMARELO)
	var abas := HBoxContainer.new()
	v.add_child(abas)
	var nomes := ["Som", "Imagem", "Toque"] if OS.has_feature("mobile") else ["Som", "Imagem", "Teclas", "Toque"]
	for a: String in nomes:
		var b := _botao(abas, a, ajustes.bind(volta, a), 44)
		if a == _aba:
			b.add_theme_stylebox_override("normal", _caixa(Color("e23d3d")))
			b.grab_focus()
	var rolo := ScrollContainer.new()
	rolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolo.follow_focus = true
	rolo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(rolo)
	var c := VBoxContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolo.add_child(c)
	match _aba:
		"Som":
			_regua(c, "Geral", "vol_geral", 0, 1)
			_regua(c, "Música", "vol_musica", 0, 1)
			_regua(c, "Efeitos", "vol_efeitos", 0, 1)
			_regua(c, "Ambiente", "vol_ambiente", 0, 1)
		"Imagem":
			var l := HBoxContainer.new()
			c.add_child(l)
			_botao(l, "Perfil leve", func() -> void:
				Ajustes.aplicar(Ajustes.LEVE)
				ajustes(volta), 44)
			_botao(l, "Perfil completo", func() -> void:
				Ajustes.aplicar(Ajustes.COMPLETO)
				ajustes(volta), 44)
			_regua(c, "Desfoque nas bordas", "desfoque", 0, 1)
			_regua(c, "Tremor da câmera", "tremor", 0, 1)
			_regua(c, "Nitidez 3D", "escala", 0.5, 1)
			for par: Array in [["Sombras", "sombras"], ["Brilho suave", "brilho"], ["Correção de cor", "cores"], ["Neblina", "neblina"], ["Faíscas e poeira", "particulas"], ["Marcas na pista", "marcas"]]:
				_chave(c, par[0], par[1])
			if not OS.has_feature("mobile"):
				_chave(c, "Tela cheia", "tela_cheia")
			var f := HBoxContainer.new()
			c.add_child(f)
			_rotulo(f, "Limite de FPS").size_flags_horizontal = Control.SIZE_EXPAND_FILL
			for n: int in [30, 60, 0]:
				var b := _botao(f, str(n) if n else "Livre", func() -> void:
					Ajustes.mudar("fps", n)
					ajustes(volta), 40)
				if int(Ajustes.ler("fps")) == n:
					b.add_theme_stylebox_override("normal", _caixa(Color("e23d3d")))
		"Teclas":
			_rotulo(c, "Escolha uma ação e aperte a tecla nova. O controle já funciona sozinho.", 17, Color("cfcbe0"))
			for a: String in ControleJogador.ACOES:
				var l := HBoxContainer.new()
				c.add_child(l)
				_rotulo(l, ControleJogador.NOMES[a]).size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var t := ControleJogador.teclas_de(a).filter(func(k: int) -> bool: return k != KEY_NONE).map(_nome_tecla)
				var b := _botao(l, " ou ".join(t) if t else "nenhuma", func() -> void: pass, 42)
				b.pressed.connect(func() -> void:
					b.text = "aperte a tecla..."
					_espera_tecla = a)
			_botao(c, "Voltar às teclas originais", func() -> void:
				Ajustes.mudar("teclas", {})
				ControleJogador.registrar_acoes()
				ajustes(volta), 44)
		"Toque":
			_regua(c, "Tamanho dos botões", "toque_tamanho", 0.7, 1.6)
			_botao(c, "Mudar a posição dos botões", editar_toque.bind(volta), 44)
			_chave(c, "Virar inclinando o aparelho", "inclinar")
			_regua(c, "Sensibilidade da inclinação", "inclinar_forca", 0, 1)
			_chave(c, "Inverter a inclinação", "inclinar_inverte")
	_botao(v, "Voltar", voltar)


static func _nome_tecla(k: int) -> String:
	var especiais := {KEY_LEFT: "←", KEY_RIGHT: "→", KEY_UP: "↑", KEY_DOWN: "↓", KEY_SPACE: "Espaço", KEY_ESCAPE: "Esc"}
	return especiais.get(k, OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(k)))


func _regua(pai: Node, texto: String, nome: String, de: float, ate: float) -> void:
	var l := HBoxContainer.new()
	pai.add_child(l)
	_rotulo(l, texto).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var valor := _rotulo(l, "%d%%" % roundi(Ajustes.ler(nome) * 100))
	var s := HSlider.new()
	s.custom_minimum_size = Vector2(330, 44)
	s.min_value = de
	s.max_value = ate
	s.step = 0.05
	s.value = Ajustes.ler(nome)
	s.value_changed.connect(func(x: float) -> void:
		valor.text = "%d%%" % roundi(x * 100)
		Ajustes.mudar(nome, x))
	l.add_child(s)


func _chave(pai: Node, texto: String, nome: String) -> void:
	var b := CheckButton.new()
	b.text = texto
	b.custom_minimum_size.y = 44
	b.button_pressed = Ajustes.ler(nome)
	b.toggled.connect(func(x: bool) -> void: Ajustes.mudar(nome, x))
	pai.add_child(b)


func editar_toque(volta: String) -> void:
	_abrir("editar_toque", volta)
	_editor = Toque.new()
	_editor.editando = true
	_raiz.add_child(_editor)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_raiz.add_child(v)
	_rotulo(v, "Arraste os botões para onde quiser", 24, AMARELO)
	_botao(v, "Pronto", ajustes.bind(volta, "Toque")).grab_focus()
	_botao(v, "Posições originais", func() -> void: Ajustes.mudar("toque", {}))


func pausa() -> void:
	_abrir("pausa")
	var v := _coluna(0, 380)
	_rotulo(v, "Pausa", 36, AMARELO)
	_botao(v, "Continuar", func() -> void: continuar.emit()).grab_focus()
	_botao(v, "Recomeçar", func() -> void: recomecar.emit())
	_botao(v, "Ajustes", ajustes.bind("pausa"))
	_botao(v, "Sair da corrida", func() -> void: sair_da_corrida.emit())


func resultado(r: Dictionary) -> void:
	_ultimo_resultado = r
	_abrir("resultado")
	var v := _coluna(0, 480)
	_rotulo(v, r.titulo, 44, AMARELO).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if r.has("tempo"):
		_rotulo(v, "Tempo: " + Painel.relogio(r.tempo), 22).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if r.medalha > 0:
		_rotulo(v, "● " + ModoTempo.NOMES[r.medalha].to_upper(), 34, [Color.WHITE, Color("d08a4e"), Color("d7dde8"), Color("ffcf3f")][r.medalha]).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for l: Array in r.linhas:
		var h := HBoxContainer.new()
		v.add_child(h)
		_rotulo(h, l[0], 20).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_rotulo(h, "+%d" % l[1], 20, AMARELO)
	_moedas(v)
	if r.has("ordem") and r.ordem != "":
		_rotulo(v, r.ordem, 16, Color("cfcbe0"))
	_botao(v, "Correr de novo", func() -> void: recomecar.emit()).grab_focus()
	_botao(v, "Menu", func() -> void: sair_da_corrida.emit())


func voltar() -> void:
	match _volta if tela != "pausa" else "continuar":
		"inicio": inicio()
		"pausa": pausa()
		"continuar": continuar.emit()


func _input(e: InputEvent) -> void:
	if _espera_tecla != "" and e is InputEventKey and e.pressed:
		get_viewport().set_input_as_handled()
		if e.physical_keycode != KEY_ESCAPE:
			ControleJogador.mudar_tecla(_espera_tecla, e.physical_keycode)
		_espera_tecla = ""
		ajustes(_volta)
		return
	if tela != "" and (e.is_action_pressed("ui_cancel") or e.is_action_pressed("pausar")):
		get_viewport().set_input_as_handled()
		voltar()


func _notification(oque: int) -> void:
	if oque == NOTIFICATION_WM_GO_BACK_REQUEST and tela != "":
		if tela == "inicio":
			get_tree().quit()
		else:
			voltar()
