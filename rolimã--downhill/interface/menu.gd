class_name Menu
extends CanvasLayer
## Todas as telas fora da corrida. Avisa o que o jogador escolheu e nao mexe na corrida.

signal correr(modo: String, dificuldade: String)
signal continuar
signal recomecar
signal sair_da_corrida
signal pintou
## Mostra um piloto e um rolima atras do menu, sem trocar a escolha.
signal espiou(piloto: String, carro: String)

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


func carregando(nome: String) -> void:
	_abrir("carregando")
	var f := ColorRect.new()
	f.color = Color("1a1430")
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(f)
	var v := _coluna(0, 480)
	for par: Array in [[nome, 40, AMARELO], ["Subindo a ladeira a pé...", 20, Color.WHITE]]:
		_rotulo(v, par[0], par[1], par[2]).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func inicio() -> void:
	_abrir("inicio")
	espiou.emit(Progresso.piloto(), Progresso.carro())
	var v := _coluna(-1, 400)
	_rotulo(v, "ROLIMÃ", 72, AMARELO)
	_rotulo(v, "DOWNHILL", 34)
	_moedas(v)
	var jogar := _botao(v, "JOGAR", modos, 70)
	jogar.add_theme_font_size_override("font_size", 32)
	jogar.add_theme_stylebox_override("normal", _caixa(Color("e2483d")))
	jogar.add_theme_stylebox_override("hover", _caixa(Color("f0625a")))
	jogar.grab_focus()
	_botao(v, "Desafio do dia" + ("  ✓" if _diario_feito() else ""), diario)
	var l := HBoxContainer.new()
	v.add_child(l)
	_botao(l, "Piloto", pilotos.bind("inicio"))
	_botao(l, "Rolimã", rolimas.bind("inicio"))
	_botao(v, "Oficina", oficina)
	_botao(v, "Ajustes", ajustes.bind("inicio"))
	if not OS.has_feature("mobile"):
		_botao(v, "Sair", func() -> void: get_tree().quit())
	_rotulo(v, "Versão " + str(ProjectSettings.get_setting("application/config/version")), 13, Color("a8a4bd"))


func _moedas(pai: Node) -> void:
	_rotulo(pai, "%d moedas" % Progresso.moedas(), 24, AMARELO)


# --- Escolhas antes da corrida: modo, mapa, piloto e rolima ---

const FOTOS := "res://interface/fotos/%s.jpg"


## Cabecalho das telas de escolha, com o passo e as moedas.
func _titulo(v: Node, texto: String, passo := "") -> void:
	var l := HBoxContainer.new()
	v.add_child(l)
	_rotulo(l, texto, 34, AMARELO).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if passo != "":
		_rotulo(l, passo, 18, Color("cfcbe0"))
	_rotulo(l, "%d moedas" % Progresso.moedas(), 20, AMARELO)


## Botao com foto e texto embaixo. marcado pinta a borda.
func _cartao(pai: Node, foto: String, texto: String, tam: Vector2, marcado: bool, faz: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = tam
	b.pressed.connect(func() -> void:
		Sons.tocar("clique")
		faz.call())
	for e: String in ["normal", "hover", "pressed"]:
		var c := _caixa(Color("33306b") if e == "normal" else Color("4a479a"), AMARELO if marcado else Color(1, 1, 1, 0.15), 12)
		b.add_theme_stylebox_override(e, c)
	var legenda := 30.0
	if ResourceLoader.exists(foto):
		var t := TextureRect.new()
		t.texture = load(foto)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.offset_left = 6
		t.offset_right = -6
		t.offset_top = 6
		t.offset_bottom = -legenda
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(t)
	var l := _rotulo(b, texto, 17)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	l.offset_top = -legenda
	l.offset_bottom = -3
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(b)
	return b


func _grade(pai: Node, colunas: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = colunas
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	pai.add_child(g)
	return g


## Voltar a esquerda e seguir a direita.
func _rodape(v: Node, frente: String, faz: Callable) -> Button:
	var l := HBoxContainer.new()
	v.add_child(l)
	_botao(l, "Voltar", voltar)
	var b := _botao(l, frente, faz)
	b.add_theme_stylebox_override("normal", _caixa(Color("e2483d")))
	b.add_theme_stylebox_override("hover", _caixa(Color("f0625a")))
	return b


func _medalhas(n: int) -> String:
	return ["", "Bronze", "Prata", "Ouro"][n]


func modos() -> void:
	_abrir("modos", "inicio")
	var v := _coluna(0, 900)
	_titulo(v, "Escolha o modo")
	var g := _grade(v, 2)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m: String in Modo.MODOS:
		var info: Dictionary = Modo.MODOS[m]
		var b := _botao(g, info.nome, func() -> void:
			if m == "diario":
				diario()
				return
			Ajustes.mudar("modo", m)
			if m == "copa":
				copas()
			else:
				mapas(), 104)
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.text = ""
		var t := VBoxContainer.new()
		t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		t.offset_left = 16
		t.offset_right = -16
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		t.add_theme_constant_override("separation", 2)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(t)
		_rotulo(t, info.nome, 25).mouse_filter = Control.MOUSE_FILTER_IGNORE
		var d := _rotulo(t, info.texto, 16, Color("e4e8fa"))
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if m == Ajustes.ler("modo"):
			b.grab_focus()
	_botao(v, "Voltar", voltar, 46)


func _dificuldades(v: Node, refazer: Callable) -> void:
	var l := HBoxContainer.new()
	v.add_child(l)
	_rotulo(l, "Rivais", 20)
	for d: String in PilotoAuto.DIFICULDADES:
		var b := _botao(l, PilotoAuto.DIFICULDADES[d].nome, func() -> void:
			Ajustes.mudar("dificuldade", d)
			refazer.call(), 42)
		if d == Ajustes.ler("dificuldade"):
			b.add_theme_stylebox_override("normal", _caixa(Color("e2483d")))


func mapas() -> void:
	_abrir("mapas", "modos")
	var modo: String = Ajustes.ler("modo")
	var v := _coluna(0, 960)
	_titulo(v, "Escolha o mapa", Modo.MODOS[modo].nome)
	var g := _grade(v, 3)
	var chuva: bool = Ajustes.ler("chuva")
	var escolhido: String = Ajustes.ler("pista")
	for id: String in CatalogoPistas.PISTAS:
		var ganhou := CatalogoPistas.medalha(id, Progresso.recorde(CatalogoPistas.chave(id, chuva)), chuva)
		var nome: String = CatalogoPistas.PISTAS[id].nome
		var b := _cartao(g, FOTOS % ("mapa_" + id), nome + ("   ● " + _medalhas(ganhou) if ganhou and modo == "tempo" else ""), Vector2(290, 168), id == escolhido, func() -> void:
			if id == Ajustes.ler("pista"):
				pilotos("mapas")
				return
			Ajustes.mudar("pista", id)
			mapas())
		if id == escolhido:
			b.grab_focus()
	var info: Dictionary = CatalogoPistas.PISTAS[escolhido]
	var linha := "%s   Dificuldade %s" % [info.texto, "★".repeat(info.dificil) + "☆".repeat(3 - info.dificil)]
	if modo == "tempo":
		var r := Progresso.recorde(CatalogoPistas.chave(escolhido, chuva))
		var m := CatalogoPistas.metas(escolhido, chuva)
		linha += "\nMelhor: %s     Ouro %s   Prata %s   Bronze %s" % [Painel.relogio(r) if r > 0.0 else "ainda não", Painel.relogio(m[0]), Painel.relogio(m[1]), Painel.relogio(m[2])]
	_rotulo(v, linha, 17, Color("e4e8fa"))
	var l := HBoxContainer.new()
	v.add_child(l)
	_rotulo(l, "Tempo", 20)
	for par: Array in [["Sol" if escolhido != "festa" else "Noite limpa", false], ["Chuva: escorrega e paga 25% a mais" if modo in ["bots", "eliminacao"] else "Chuva: pista escorregadia", true]]:
		var b := _botao(l, par[0], func() -> void:
			Ajustes.mudar("chuva", par[1])
			mapas(), 42)
		if par[1] == chuva:
			b.add_theme_stylebox_override("normal", _caixa(Color("e2483d")))
	if modo in ["bots", "eliminacao"]:
		_dificuldades(v, mapas)
	_rodape(v, "Escolher piloto", pilotos.bind("mapas"))


func copas() -> void:
	_abrir("copas", "modos")
	var v := _coluna(0, 900)
	_titulo(v, "Escolha a copa")
	for id: String in ModoCopa.COPAS:
		var c: Dictionary = ModoCopa.COPAS[id]
		var t := Progresso.trofeu(id)
		var b := _botao(v, "", func() -> void:
			Ajustes.mudar("copa", id)
			copas(), 92)
		var x := VBoxContainer.new()
		x.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		x.alignment = BoxContainer.ALIGNMENT_CENTER
		x.add_theme_constant_override("separation", 2)
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(x)
		for par: Array in [[c.nome + ("   ● Troféu de " + _medalhas(t).to_lower() if t else ""), 25, Color.WHITE], [", ".join(c.pistas.map(func(p: String) -> String: return CatalogoPistas.PISTAS[p].nome)), 15, Color("e4e8fa")]]:
			var r := _rotulo(x, par[0], par[1], par[2])
			r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if id == Ajustes.ler("copa"):
			b.add_theme_stylebox_override("normal", _caixa(Color("33306b"), AMARELO))
			b.grab_focus()
	_dificuldades(v, copas)
	_rodape(v, "Escolher piloto", pilotos.bind("copas"))


## Barras de velocidade, curva, freio e resistencia do conjunto escolhido.
func _barras(v: Node) -> void:
	var notas := CatalogoCarrinhos.notas(Oficina.meu_carrinho())
	var g := _grade(v, 4)
	for n: String in notas:
		_rotulo(g, n, 16).custom_minimum_size.x = 100
		var b := ProgressBar.new()
		b.custom_minimum_size = Vector2(120, 14)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.show_percentage = false
		b.max_value = 1.0
		b.step = 0.01
		b.value = notas[n]
		for par: Array in [["fill", Color("ffcf3f")], ["background", Color(0, 0, 0, 0.45)]]:
			var e := StyleBoxFlat.new()
			e.bg_color = par[1]
			e.set_corner_radius_all(5)
			b.add_theme_stylebox_override(par[0], e)
		g.add_child(b)


func pilotos(volta := "inicio", olhando := "") -> void:
	_abrir("pilotos", volta)
	var atual := olhando if olhando != "" else Progresso.piloto()
	espiou.emit(atual, Progresso.carro())
	var v := _coluna(-1, 590)
	_titulo(v, "Escolha o piloto")
	var g := _grade(v, 4)
	for id: String in CatalogoPilotos.PILOTOS:
		var p: Dictionary = CatalogoPilotos.PILOTOS[id]
		var b := _cartao(g, FOTOS % ("piloto_" + id), p.nome if Progresso.tem_piloto(id) else "%d moedas" % p.preco, Vector2(130, 150), id == atual, func() -> void:
			if Progresso.tem_piloto(id):
				if id == atual and volta != "inicio":
					rolimas(volta)
					return
				Progresso.usar_piloto(id)
			pilotos(volta, id))
		if id == atual:
			b.grab_focus()
	var info: Dictionary = CatalogoPilotos.PILOTOS[atual]
	_rotulo(v, info.nome, 26)
	var t := _rotulo(v, info.texto, 17, Color("e4e8fa"))
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not Progresso.tem_piloto(atual):
		_comprar(v, info.preco, func() -> bool: return Progresso.usar_piloto(atual), pilotos.bind(volta, atual))
		_botao(v, "Voltar", pilotos.bind(volta), 46)
		return
	_barras(v)
	if volta == "inicio":
		_botao(v, "Pronto", inicio)
	else:
		_rodape(v, "Escolher rolimã", rolimas.bind(volta))


func rolimas(volta := "inicio", olhando := "") -> void:
	# Voltar daqui leva a tela de piloto, que lembra de onde a escolha comecou
	_abrir("rolimas", "inicio" if volta == "inicio" else "pilotos:" + volta)
	var atual := olhando if olhando != "" else Progresso.carro()
	espiou.emit(Progresso.piloto(), atual)
	var v := _coluna(-1, 590)
	_titulo(v, "Escolha o rolimã")
	var g := _grade(v, 3)
	for id: String in CatalogoCarrinhos.CARRINHOS:
		var c: Dictionary = CatalogoCarrinhos.CARRINHOS[id]
		var b := _cartao(g, FOTOS % ("carro_" + id), c.nome if Progresso.tem_carro(id) else "%d moedas" % c.preco, Vector2(176, 140), id == atual, func() -> void:
			if Progresso.tem_carro(id):
				if id == atual and volta != "inicio":
					_largar()
					return
				Progresso.usar_carro(id)
			rolimas(volta, id))
		if id == atual:
			b.grab_focus()
	var info: Dictionary = CatalogoCarrinhos.CARRINHOS[atual]
	_rotulo(v, info.nome, 26)
	_rotulo(v, info.texto, 17, Color("e4e8fa"))
	if not Progresso.tem_carro(atual):
		_comprar(v, info.preco, func() -> bool: return Progresso.usar_carro(atual), rolimas.bind(volta, atual))
		_botao(v, "Voltar", rolimas.bind(volta), 46)
		return
	_barras(v)
	if volta == "inicio":
		_botao(v, "Pronto", inicio)
	else:
		_rodape(v, "LARGAR!", _largar)


func _comprar(v: Node, preco: int, compra: Callable, depois: Callable) -> void:
	var b := _botao(v, "Liberar por %d moedas" % preco, func() -> void:
		if compra.call():
			Sons.tocar("moeda")
			depois.call())
	b.disabled = Progresso.moedas() < preco
	if b.disabled:
		b.text = "Faltam %d moedas" % (preco - Progresso.moedas())


func _largar() -> void:
	correr.emit(Ajustes.ler("modo"), "")


func _diario_feito() -> bool:
	return Progresso.recorde("diario_" + ModoDiario.hoje().data) > 0.0


func diario() -> void:
	_abrir("diario", "inicio")
	var d := ModoDiario.hoje()
	var data: PackedStringArray = d.data.split("-")
	var v := _coluna(0, 720)
	_titulo(v, "Desafio do dia", "%s/%s" % [data[2], data[1]])
	var l := HBoxContainer.new()
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(l)
	var ja := func() -> void: correr.emit("diario", "")
	_cartao(l, FOTOS % ("mapa_" + d.pista), CatalogoPistas.PISTAS[d.pista].nome, Vector2(300, 176), false, ja)
	_cartao(l, FOTOS % ("piloto_" + d.piloto), CatalogoPilotos.PILOTOS[d.piloto].nome, Vector2(150, 176), false, ja)
	_cartao(l, FOTOS % ("carro_" + d.carro), CatalogoCarrinhos.CARRINHOS[d.carro].nome, Vector2(210, 176), false, ja)
	var m := CatalogoPistas.metas(d.pista, d.chuva)
	_rotulo(v, "Pista na chuva" if d.chuva else "Pista seca", 22)
	_rotulo(v, "Ouro %s   Prata %s   Bronze %s" % [Painel.relogio(m[0]), Painel.relogio(m[1]), Painel.relogio(m[2])], 18, Color("e4e8fa"))
	var r := Progresso.recorde("diario_" + d.data)
	_rotulo(v, "Seu melhor hoje: " + Painel.relogio(r) if r > 0.0 else "Complete uma vez hoje e ganhe %d moedas. Pode tentar quantas vezes quiser." % ModoDiario.PREMIO, 18)
	_rodape(v, "LARGAR!", ja).grab_focus()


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
			for par: Array in [["Sombras", "sombras"], ["Brilho suave", "brilho"], ["Correção de cor", "cores"], ["Neblina", "neblina"], ["Cenário distante", "longe"], ["Faíscas e poeira", "particulas"], ["Marcas na pista", "marcas"]]:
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
	var v := _coluna(0, 560)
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
		var o := _rotulo(v, r.ordem, 16, Color("e4e8fa"))
		o.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		o.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if r.has("proxima"):
		_botao(v, "Próxima etapa: " + r.proxima, func() -> void: correr.emit("copa", "")).grab_focus()
		_botao(v, "Desistir da copa", func() -> void: sair_da_corrida.emit())
	elif r.get("sem_repetir", false):
		_botao(v, "Menu", func() -> void: sair_da_corrida.emit()).grab_focus()
	else:
		_botao(v, "Correr de novo", func() -> void: recomecar.emit()).grab_focus()
		_botao(v, "Menu", func() -> void: sair_da_corrida.emit())


func voltar() -> void:
	var destino := _volta if tela != "pausa" else "continuar"
	if destino.begins_with("pilotos:"):
		pilotos(destino.get_slice(":", 1))
		return
	match destino:
		"inicio": inicio()
		"modos": modos()
		"mapas": mapas()
		"copas": copas()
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
