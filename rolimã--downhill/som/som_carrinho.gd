class_name SomCarrinho
extends Node
## Sons do carrinho, todos gerados por conta na abertura. Nenhum arquivo externo.

const TAXA := 22050

var carrinho: Carrinho
var _rolar: AudioStreamPlayer
var _chiar: AudioStreamPlayer
var _vento: AudioStreamPlayer
var _chinelo: AudioStreamPlayer
var _pancada: AudioStreamPlayer
var _raspao: AudioStreamPlayer

static var _feitos := {}


func _init(c: Carrinho) -> void:
	carrinho = c
	if _feitos.is_empty():
		_gerar()
	_rolar = _tocador("rolar", true)
	_chiar = _tocador("chiar", true)
	_vento = _tocador("vento", true)
	_chinelo = _tocador("chinelo", true)
	_pancada = _tocador("pancada", false)
	_raspao = _tocador("raspao", false)
	c.bateu.connect(func(f: float, _p: Vector3) -> void: _bater(f / 10.0))
	c.pousou.connect(func(f: float) -> void: _bater(f / 14.0))
	c.tropecou.connect(func(o: StringName) -> void: Sons.tocar({&"cachorro": "latido", &"gato": "miado", &"galinha": "galinha", &"vaca": "mugido", &"capivara": "galinha", &"caranguejo": "buraco"}.get(o, "buraco"), randf_range(0.9, 1.1)))
	c.tombou.connect(func() -> void: Sons.tocar("tombo"))
	c.raspou.connect(func() -> void: _raspao.play())


func _tocador(nome: String, continuo: bool) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = _feitos[nome]
	p.bus = "Efeitos"
	p.autoplay = continuo
	p.volume_db = -80.0 if continuo else -4.0
	add_child(p)
	return p


func _bater(f: float) -> void:
	_pancada.volume_db = linear_to_db(clampf(f, 0.12, 1.0))
	_pancada.pitch_scale = randf_range(0.85, 1.15)
	_pancada.play()


func _process(_dt: float) -> void:
	var c := carrinho
	var v := c.rapidez()
	var x := clampf(v / 28.0, 0.0, 1.0)
	var chao := 1.0 if c.no_chao() and c.estado == Carrinho.Estado.CORRENDO else 0.0
	var aspero: float = {&"asfalto": 1.0, &"calcada": 0.85, &"escada": 0.55, &"terra": 0.65, &"terra_batida": 0.72, &"paralelepipedo": 0.8, &"pedras": 0.75, &"madeira": 0.9, &"areia": 0.45, &"lama": 0.4, &"poca": 0.6}.get(c.piso, 1.0)
	if c.piso == &"escada":
		# Batidinhas dos degraus, no ritmo da velocidade
		chao *= 0.6 + 0.8 * absf(sin(c.metro * PI * 2.0))
	elif c.piso == &"paralelepipedo" or c.piso == &"pedras" or c.piso == &"madeira":
		chao *= 0.75 + 0.45 * absf(sin(c.metro * PI))
	_nivel(_rolar, chao * minf(x * 2.2, 1.0) * 0.75, (0.45 + x * 1.15) * aspero)
	_nivel(_chiar, chao * clampf(c.derrapagem + absf(c.direcao) * x * 0.35, 0.0, 1.0) * minf(x * 2.0, 1.0) * 0.4, 0.8 + x * 0.5)
	_nivel(_vento, x * x * (0.8 - 0.25 * c.abaixado), 0.7 + x * 0.7)
	_nivel(_chinelo, chao * c.freando * minf(x * 3.0, 1.0) * 0.6, 0.7 + x * 0.6)


func _nivel(p: AudioStreamPlayer, alvo: float, tom: float) -> void:
	p.volume_db = linear_to_db(maxf(lerpf(db_to_linear(p.volume_db), alvo, 0.25), 0.0001))
	p.pitch_scale = tom


static func _gerar() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	# Rolamento: ronco grave, zumbido metalico e bolinhas batendo
	var rolar := PackedFloat32Array()
	var chiar := PackedFloat32Array()
	var vento := PackedFloat32Array()
	var chinelo := PackedFloat32Array()
	var g1 := 0.0
	var g2 := 0.0
	var g3 := 0.0
	var bola := 0.0
	var n := TAXA + 2000
	for i in n:
		var t := float(i) / TAXA
		var b := r.randf_range(-1, 1)
		g1 += (b - g1) * 0.12
		g2 += (b - g2) * 0.02
		g3 += (b - g3) * 0.35
		if i % 245 == 0:
			bola = r.randf_range(0.4, 1.0)
		bola *= 0.985
		rolar.append(g1 * 0.9 + sin(TAU * 90 * t) * 0.16 + sin(TAU * 1460 * t) * bola * 0.12 + b * bola * 0.22)
		chiar.append(sin(TAU * 2310 * t + sin(TAU * 31 * t) * 2.0) * 0.22 + sin(TAU * 3470 * t) * 0.1 + (b - g3) * 0.12)
		vento.append(g2 * 3.2 * (0.8 + 0.2 * sin(TAU * 2.0 * t)))
		chinelo.append((g3 - g1) * 1.3 * (0.7 + 0.3 * sin(TAU * 46 * t)))
	_feitos["rolar"] = _onda(rolar, true)
	_feitos["chiar"] = _onda(chiar, true)
	_feitos["vento"] = _onda(vento, true)
	_feitos["chinelo"] = _onda(chinelo, true)
	var pancada := PackedFloat32Array()
	var raspao := PackedFloat32Array()
	var f := 0.0
	for i in int(TAXA * 0.35):
		var t := float(i) / TAXA
		f += (r.randf_range(-1, 1) - f) * 0.3
		pancada.append((sin(TAU * (150.0 - 220.0 * t) * t) * 0.8 + f * 0.9) * exp(-t * 16.0))
		raspao.append(f * 1.4 * sin(PI * t / 0.35) * (0.4 + t * 2.0) + sin(TAU * (500 + 2200 * t) * t) * 0.14 * sin(PI * t / 0.35))
	_feitos["pancada"] = _onda(pancada, false)
	_feitos["raspao"] = _onda(raspao, false)


static func _onda(v: PackedFloat32Array, volta: bool) -> AudioStreamWAV:
	var n := v.size()
	if volta:
		# O fim se mistura com o comeco, e a emenda nao estala
		n -= 2000
		for i in 2000:
			v[i] = lerpf(v[n + i], v[i], i / 2000.0)
	var d := PackedByteArray()
	d.resize(n * 2)
	for i in n:
		d.encode_s16(i * 2, int(clampf(v[i], -1.0, 1.0) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = TAXA
	w.data = d
	if volta:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = n
	return w
