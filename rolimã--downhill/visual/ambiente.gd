class_name Ambiente
extends Node3D
## Sol, ceu, neblina, brilho, correcao de cor e chuva. Cada mapa tem as suas cores em TEMAS.

const TEMAS := {
	"padrao": {"ceu": Color("3f8fdc"), "horizonte": Color("cfe9f2"), "sol": Color("fff0d0"), "forca": 0.85, "angulo": Vector3(-48, -38, 0), "sombra": Color("b9cdf0"), "ambiente": 0.42, "perto": 90.0, "longe": 420.0, "densa": 0.6, "cor": 1.12},
	"serra": {"ceu": Color("8fb0c4"), "horizonte": Color("d5dfe0"), "sol": Color("fff4e0"), "forca": 0.62, "angulo": Vector3(-38, 40, 0), "sombra": Color("bccfdc"), "ambiente": 0.55, "perto": 26.0, "longe": 190.0, "densa": 0.96, "cor": 1.02},
	"centro": {"ceu": Color("5aa0dc"), "horizonte": Color("ffe6c0"), "sol": Color("ffdca0"), "forca": 0.92, "angulo": Vector3(-34, -52, 0), "sombra": Color("c3bfe6"), "ambiente": 0.44, "perto": 90.0, "longe": 420.0, "densa": 0.55, "cor": 1.14},
	"orla": {"ceu": Color("2f9be8"), "horizonte": Color("d8f4f6"), "sol": Color("fff6dc"), "forca": 0.8, "angulo": Vector3(-56, 30, 0), "sombra": Color("b4dcf0"), "ambiente": 0.45, "perto": 130.0, "longe": 470.0, "densa": 0.5, "cor": 1.18},
	"fazenda": {"ceu": Color("5a9ad8"), "horizonte": Color("ffd9a8"), "sol": Color("ffc987"), "forca": 0.95, "angulo": Vector3(-26, -48, 0), "sombra": Color("c0b8dc"), "ambiente": 0.45, "perto": 80.0, "longe": 420.0, "densa": 0.6, "cor": 1.12},
	"festa": {"ceu": Color("141a45"), "horizonte": Color("4a3f7a"), "sol": Color("c4c4ee"), "forca": 0.36, "angulo": Vector3(-52, 35, 0), "sombra": Color("b4aabf"), "ambiente": 0.6, "perto": 60.0, "longe": 330.0, "densa": 0.75, "cor": 1.15},
}

var _sol := DirectionalLight3D.new()
var _amb := Environment.new()
var _ceu := ProceduralSkyMaterial.new()
var _gotas := CPUParticles3D.new()
var _chove := false
var _tema: Dictionary = TEMAS.padrao
## Ate onde a camera desenha. O perfil leve corta o fundo, e a neblina esconde o corte.
static var alcance := 480.0


func _init() -> void:
	var leve := OS.has_feature("mobile")
	_sol.shadow_bias = 0.16 if leve else 0.08
	_sol.shadow_normal_bias = 5.0 if leve else 3.0
	_sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if leve else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sol.directional_shadow_max_distance = 45.0 if leve else 90.0
	add_child(_sol)
	var e := _amb
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = _ceu
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_sky_affect = 0.0
	e.glow_intensity = 0.35
	e.glow_bloom = 0.05
	e.glow_hdr_threshold = 1.0
	e.adjustment_contrast = 1.04
	var w := WorldEnvironment.new()
	w.environment = e
	add_child(w)
	_montar_chuva(leve)
	vestir("padrao", false)
	Ajustes.ouvir(_aplicar)


func vestir(id: String, chuva: bool) -> void:
	var t: Dictionary = TEMAS.get(id, TEMAS.padrao)
	_chove = chuva
	var cinza := Color("7d8a9c") if t.forca > 0.5 else Color("1d2440")
	var ceu: Color = t.ceu
	var horizonte: Color = t.horizonte
	if chuva:
		ceu = ceu.lerp(cinza, 0.75)
		horizonte = horizonte.lerp(cinza.lightened(0.25), 0.7)
	_sol.rotation_degrees = t.angulo
	_sol.light_color = t.sol if not chuva else Color(t.sol).lerp(Color("c8d6ea"), 0.7)
	_sol.light_energy = t.forca * (0.55 if chuva else 1.0)
	_ceu.sky_top_color = ceu
	_ceu.sky_horizon_color = horizonte
	_ceu.ground_horizon_color = horizonte
	_ceu.ground_bottom_color = horizonte.darkened(0.15)
	_amb.ambient_light_color = t.sombra
	_amb.ambient_light_energy = t.ambiente * (1.2 if chuva else 1.0)
	_amb.fog_light_color = horizonte
	_tema = t
	_amb.adjustment_saturation = t.cor * (0.9 if chuva else 1.0)
	Malha.molhar(chuva)
	_aplicar()


func _montar_chuva(leve: bool) -> void:
	var g := _gotas
	g.amount = 260 if leve else 520
	g.lifetime = 0.55
	g.local_coords = false
	g.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	g.emission_box_extents = Vector3(11, 1.5, 13)
	g.direction = Vector3.DOWN
	g.spread = 2.0
	g.gravity = Vector3.ZERO
	g.initial_velocity_min = 19.0
	g.initial_velocity_max = 24.0
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b := BoxMesh.new()
	b.size = Vector3(0.012, 0.5, 0.012)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.82, 0.9, 1.0, 0.42)
	b.material = m
	g.mesh = b
	add_child(g)


func _process(_dt: float) -> void:
	if not _chove:
		return
	# A chuva acompanha a camera, um pouco a frente
	var c := get_viewport().get_camera_3d()
	if c:
		var f := -c.global_basis.z
		f.y = 0.0
		_gotas.global_position = c.global_position + f.normalized() * 9.0 + Vector3.UP * 7.0


func _aplicar() -> void:
	_sol.shadow_enabled = Ajustes.ler("sombras")
	_amb.glow_enabled = Ajustes.ler("brilho")
	_amb.adjustment_enabled = Ajustes.ler("cores")
	_amb.fog_enabled = Ajustes.ler("neblina")
	var tudo: bool = Ajustes.ler("longe")
	var fim: float = _tema.longe * (0.7 if _chove else 1.0)
	_amb.fog_depth_begin = _tema.perto * (0.6 if _chove else 1.0)
	_amb.fog_depth_end = fim if tudo else minf(fim, 215.0)
	_amb.fog_density = minf(_tema.densa + (0.2 if _chove else 0.0), 1.0) if tudo else 1.0
	alcance = 480.0 if tudo else 220.0
	_gotas.visible = _chove and Ajustes.ler("particulas")
	_gotas.emitting = _gotas.visible
