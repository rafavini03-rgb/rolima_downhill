class_name ModoLatas
extends Modo
## Latinhas espalhadas pela descida, com tempo contado. As douradas ficam nos atalhos.

const PREMIOS := [0, 50, 100, 200]
## Parte das latinhas da rua que da bronze, prata e ouro.
const METAS := [0.35, 0.52, 0.7]
const ALCANCE := 1.15

var latas: Array[Dictionary] = []  # {pos, vale, atalho, s, pega}
var pontos := 0
var na_rua := 0
var tempo := 90.0
var _comum: MultiMeshInstance3D
var _ouro: MultiMeshInstance3D


func montar() -> void:
	var pista := corrida.pista
	var s := RandomNumberGenerator.new()
	s.seed = hash(id_pista)
	var m := pista.metro_largada + 35.0
	var x := 0.0
	while m < pista.metro_chegada - 15.0:
		var meia := pista.tracado.largura_em(m) * 0.5 - 1.0
		var vai := s.randf_range(-meia, meia)
		for i in 5:
			var onde := m + i * 3.2
			_por(pista, onde, lerpf(x, vai, minf(i / 2.0, 1.0)), null)
		x = vai
		m += s.randf_range(26.0, 38.0)
	na_rua = latas.size()
	for a in pista.atalhos:
		for i in 5:
			_por(pista, lerpf(a.solto_de + 6.0, a.solto_ate - 6.0, i / 4.0), 0.5 * sin(i * 2.1), a)
	tempo = CatalogoPistas.metas(id_pista, chuva)[2] * 1.02
	_comum = _desenho(Color("e2483d"))
	_ouro = _desenho(Color("ffcf3f"))
	_arrumar()


func _por(pista: Pista, s: float, desvio: float, a: Atalho) -> void:
	for o in pista.obstaculos:
		if o.atalho == a and absf(o.s - s) < 2.0 and absf(o.desvio - desvio) < o.raio + 0.9:
			return
	var t := pista._onde(s, desvio, a)
	latas.append({"pos": t.origin, "vale": 5 if a else 1, "atalho": a, "s": s, "pega": false})


func _desenho(cor: Color) -> MultiMeshInstance3D:
	var m := Malha.new()
	m.cilindro(Transform3D.IDENTITY, 0.13, 0.16, 0.05, Color("d5dae4"), 9)
	m.cilindro(Transform3D(Basis.IDENTITY, Vector3(0, 0.05, 0)), 0.16, 0.16, 0.34, cor, 9)
	m.cilindro(Transform3D(Basis.IDENTITY, Vector3(0, 0.17, 0)), 0.164, 0.164, 0.1, Color("fbf6ea"), 9)
	m.cilindro(Transform3D(Basis.IDENTITY, Vector3(0, 0.39, 0)), 0.16, 0.13, 0.05, Color("d5dae4"), 9)
	m.acesa = true
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = MultiMesh.new()
	mi.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mi.multimesh.mesh = m.malha()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	corrida.add_child(mi)
	return mi


## So as proximas aparecem, girando.
func _arrumar() -> void:
	for ouro in 2:
		var mm := (_ouro if ouro else _comum).multimesh
		var vistas := latas.filter(func(l: Dictionary) -> bool: return not l.pega and (l.vale == 5) == (ouro == 1))
		if mm.instance_count == 0:
			mm.instance_count = maxi(vistas.size(), 1)
		var giro := Basis(Vector3.UP, corrida.relogio * 3.0) * Basis(Vector3.BACK, 0.25).scaled(Vector3.ONE * 1.6)
		mm.visible_instance_count = vistas.size()
		for i in vistas.size():
			mm.set_instance_transform(i, Transform3D(giro, vistas[i].pos + Vector3.UP * (0.4 + 0.08 * sin(corrida.relogio * 4.0 + i))))


func reiniciar() -> void:
	super()
	pontos = 0
	for l in latas:
		l.pega = false


func tick() -> void:
	var c: Carrinho = jogador.carrinho
	if corrida.fase == Corrida.Fase.CORRENDO:
		for l in latas:
			if l.pega or l.atalho != c.atalho or absf(l.s - c.metro) > 4.0:
				continue
			var d: Vector3 = l.pos - c.global_position
			if Vector2(d.x, d.z).length() < ALCANCE and absf(d.y) < 2.0:
				l.pega = true
				pontos += l.vale
				Sons.tocar("lata", 1.0 + (pontos % 5) * 0.06, -3.0)
		if corrida.relogio >= tempo:
			corrida.encerrar()
	_arrumar()


func aviso() -> String:
	var m := medalha()
	return "%d latinhas" % pontos + ("   %s: %d" % [ModoTempo.NOMES[m + 1], meta(m)] if m < 3 else "   Ouro!")


func relogio() -> float:
	return maxf(tempo - maxf(corrida.relogio, 0.0), 0.0)


func meta(i: int) -> int:
	return roundi(na_rua * METAS[i])


func medalha() -> int:
	for i in [2, 1, 0]:
		if pontos >= meta(i):
			return i + 1
	return 0


func resultado() -> Dictionary:
	var ch := "latas_" + chave()
	var antes := int(Progresso.recorde(ch))
	var m := medalha()
	var linhas: Array = [["%d latinhas" % pontos, pontos]]
	linhas.append_array(_linha_raspoes())
	var tinha := 0
	for i in 3:
		if antes >= meta(i):
			tinha = i + 1
	for k in range(tinha + 1, m + 1):
		linhas.append(["Medalha de %s" % ModoTempo.NOMES[k].to_lower(), PREMIOS[k]])
	if pontos > antes:
		if antes > 0:
			linhas.append(["Novo recorde", 30])
		Progresso.novo_recorde(ch, pontos)
	return {"titulo": "%d LATINHAS" % pontos, "linhas": linhas, "medalha": m, "ordem": "Seu melhor: %d" % maxi(pontos, antes)}
