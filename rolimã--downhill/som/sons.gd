class_name Sons
extends Node
## Canais de volume, musica, ambiente e sons avulsos. Existe um so, criado pelo Principal.

static var _eu: Sons

var _musica := AudioStreamPlayer.new()
var _ambiente := AudioStreamPlayer.new()
var _chuva := AudioStreamPlayer.new()
var _avulsos: Array[AudioStreamPlayer] = []


func _init() -> void:
	_eu = self
	process_mode = PROCESS_MODE_ALWAYS
	for nome: String in ["Musica", "Efeitos", "Ambiente"]:
		if AudioServer.get_bus_index(nome) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, nome)
	_musica.bus = "Musica"
	_ambiente.bus = "Ambiente"
	add_child(_musica)
	_chuva.bus = "Ambiente"
	add_child(_ambiente)
	add_child(_chuva)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		add_child(p)
		_avulsos.append(p)
	Ajustes.ouvir(_volumes)


func _volumes() -> void:
	for par: Array in [["Master", "vol_geral"], ["Musica", "vol_musica"], ["Efeitos", "vol_efeitos"], ["Ambiente", "vol_ambiente"]]:
		var i := AudioServer.get_bus_index(par[0])
		var v: float = Ajustes.ler(par[1])
		AudioServer.set_bus_mute(i, v < 0.01)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v * v, 0.0001)))


static func _abrir(nome: String, volta: bool) -> AudioStream:
	var s: AudioStreamWAV = load("res://sons/%s.wav" % nome)
	if volta and s.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)
	return s


static func tocar(nome: String, tom := 1.0, volume := 0.0) -> void:
	if _eu == null:
		return
	for p in _eu._avulsos:
		if not p.playing:
			p.stream = _abrir(nome, false)
			p.pitch_scale = tom
			p.volume_db = volume
			p.play()
			return


static func musica(nome: String) -> void:
	_trocar(_eu._musica, "musica_" + nome)


static func ambiente(nome: String, chuva := false) -> void:
	_trocar(_eu._ambiente, "ambiente_" + nome)
	if chuva:
		_trocar(_eu._chuva, "ambiente_chuva")
	else:
		_eu._chuva.stop()


static func _trocar(p: AudioStreamPlayer, nome: String) -> void:
	var s := _abrir(nome, true)
	if p.stream != s or not p.playing:
		p.stream = s
		p.play()
