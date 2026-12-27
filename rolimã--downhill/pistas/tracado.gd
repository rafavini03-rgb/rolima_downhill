class_name Tracado
extends RefCounted
## Linha central de uma pista ou de um atalho, com um ponto por metro.

const PASSO := 1.0
## Metros usados para suavizar a passagem de um trecho para outro.
const SUAVE_CURVA := 9
const SUAVE_DESCIDA := 14

var pontos: PackedVector3Array
var rumos: PackedFloat32Array
var larguras: PackedFloat32Array
var curvaturas: PackedFloat32Array  # + direita, em 1/m
var tombos: PackedFloat32Array  # inclinacao lateral da pista, em radianos
var comprimento := 0.0


## Trechos em sequencia, como quem anda e vira:
## {m: metros, curva: graus (+ direita), desce: % de inclinacao, largura: metros}.
## relevos: {s: metro central, m: comprimento, h: altura (negativa para valeta)}.
static func de_trechos(trechos: Array, relevos: Array = []) -> Tracado:
	var t := Tracado.new()
	var curva := PackedFloat32Array()
	var desce := PackedFloat32Array()
	var larg := PackedFloat32Array()
	for e: Dictionary in trechos:
		var n: int = roundi(e.m / PASSO)
		for i in n:
			curva.append(deg_to_rad(e.get("curva", 0.0)) / e.m)
			desce.append(e.get("desce", 10.0) / 100.0)
			larg.append(e.get("largura", 8.0))
	curva = _suavizar(curva, SUAVE_CURVA)
	desce = _suavizar(desce, SUAVE_DESCIDA)
	t.larguras = _suavizar(larg, SUAVE_DESCIDA)
	var p := Vector3.ZERO
	var r := 0.0
	for i in curva.size():
		var alto := 0.0
		for e: Dictionary in relevos:
			var x: float = absf(i * PASSO - e.s) / (e.m * 0.5)
			if x < 1.0:
				alto += e.h * 0.5 * (1.0 + cos(x * PI))
		t.pontos.append(p + Vector3.UP * alto)
		t.rumos.append(r)
		t.curvaturas.append(curva[i])
		t.tombos.append(clampf(curva[i] * 1.6, -0.13, 0.13))
		r -= curva[i] * PASSO
		p += Vector3(-sin(r), -desce[i], -cos(r)) * PASSO
	t.comprimento = (t.pontos.size() - 1) * PASSO
	return t


## Curva suave entre dois lugares da pista principal, um ponto por metro no plano.
static func de_ligacao(a: Vector3, rumo_a: float, b: Vector3, rumo_b: float, largura: float) -> Tracado:
	var t := Tracado.new()
	var puxa := a.distance_to(b) * 0.38
	var a2 := a + Vector3(-sin(rumo_a), 0, -cos(rumo_a)) * puxa
	var b2 := b - Vector3(-sin(rumo_b), 0, -cos(rumo_b)) * puxa
	var antes := a
	var sobra := 0.0
	t.pontos.append(a)
	for i in range(1, 1501):
		var p := a.bezier_interpolate(a2, b2, b, i / 1500.0)
		sobra += Vector2(p.x - antes.x, p.z - antes.z).length()
		antes = p
		if sobra >= PASSO:
			sobra -= PASSO
			t.pontos.append(p)
	var n := t.pontos.size()
	for i in n:
		var d := t.pontos[mini(i + 1, n - 1)] - t.pontos[maxi(i - 1, 0)]
		t.rumos.append(atan2(-d.x, -d.z))
		t.larguras.append(largura)
		t.tombos.append(0.0)
	for i in n:
		t.curvaturas.append(-wrapf(t.rumos[mini(i + 1, n - 1)] - t.rumos[maxi(i - 1, 0)], -PI, PI) * 0.5)
	t.comprimento = (n - 1) * PASSO
	return t


static func _suavizar(v: PackedFloat32Array, janela: int) -> PackedFloat32Array:
	var saida := PackedFloat32Array()
	saida.resize(v.size())
	var meia := janela / 2
	for i in v.size():
		var soma := 0.0
		for k in range(-meia, meia + 1):
			soma += v[clampi(i + k, 0, v.size() - 1)]
		saida[i] = soma / (meia * 2 + 1)
	return saida


func ponto_em(s: float) -> Vector3:
	var x := clampf(s / PASSO, 0.0, pontos.size() - 1.001)
	return pontos[int(x)].lerp(pontos[int(x) + 1], fposmod(x, 1.0))


func rumo_em(s: float) -> float:
	var x := clampf(s / PASSO, 0.0, pontos.size() - 1.001)
	return lerp_angle(rumos[int(x)], rumos[int(x) + 1], fposmod(x, 1.0))


func largura_em(s: float) -> float:
	return larguras[clampi(roundi(s / PASSO), 0, larguras.size() - 1)]


func curvatura_em(s: float) -> float:
	return curvaturas[clampi(roundi(s / PASSO), 0, curvaturas.size() - 1)]


## Origem na pista, -Z para a frente, X para a direita, Y saindo do asfalto.
func transformar(s: float) -> Transform3D:
	var i := clampi(int(s / PASSO), 0, pontos.size() - 2)
	var f := (pontos[i + 1] - pontos[i]).normalized()
	var b := Basis.looking_at(f, Vector3.UP).rotated(f, tombos[i])
	return Transform3D(b, ponto_em(s))


## Devolve (metro da linha, desvio do centro), procurando perto do ultimo metro conhecido.
func localizar(p: Vector3, perto: float, alcance := 25) -> Vector2:
	var c := int(perto / PASSO)
	var melhor := clampi(c, 0, pontos.size() - 1)
	var menor := INF
	for i in range(maxi(c - alcance, 0), mini(c + alcance, pontos.size())):
		var d := pontos[i].distance_squared_to(p)
		if d < menor:
			menor = d
			melhor = i
	var t := transformar(melhor * PASSO)
	var v := p - t.origin
	return Vector2(clampf(melhor * PASSO - v.dot(t.basis.z), 0.0, comprimento), v.dot(t.basis.x))
