class_name Ambiente
extends Node3D
## Sol, ceu, neblina, brilho e correcao de cor. Cada mapa pode trocar as cores.

var _sol: DirectionalLight3D
var _amb: Environment


func _init() -> void:
	var leve := OS.has_feature("mobile")
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48, -38, 0)
	sol.light_color = Color("fff0d0")
	sol.light_energy = 0.85
	sol.shadow_enabled = true
	sol.shadow_bias = 0.16 if leve else 0.08
	sol.shadow_normal_bias = 5.0 if leve else 3.0
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if leve else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sol.directional_shadow_max_distance = 45.0 if leve else 90.0
	add_child(sol)
	var ceu := ProceduralSkyMaterial.new()
	ceu.sky_top_color = Color("3f8fdc")
	ceu.sky_horizon_color = Color("cfe9f2")
	ceu.ground_horizon_color = Color("cfe9f2")
	ceu.ground_bottom_color = Color("a9cfd8")
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = ceu
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("b9cdf0")
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = Color("cfe9f2")
	e.fog_depth_begin = 90.0
	e.fog_depth_end = 420.0
	e.fog_density = 0.6
	e.fog_sky_affect = 0.0
	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.glow_bloom = 0.05
	e.glow_hdr_threshold = 1.0
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.12
	e.adjustment_contrast = 1.04
	var w := WorldEnvironment.new()
	w.environment = e
	add_child(w)
	_sol = sol
	_amb = e
	Ajustes.ouvir(_aplicar)


func _aplicar() -> void:
	_sol.shadow_enabled = Ajustes.ler("sombras")
	_amb.glow_enabled = Ajustes.ler("brilho")
	_amb.adjustment_enabled = Ajustes.ler("cores")
	_amb.fog_enabled = Ajustes.ler("neblina")
