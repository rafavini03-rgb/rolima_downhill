class_name Trajeto
extends Control
## Linha na beira da tela com a posicao de cada um na descida.

var corrida: Corrida
var jogador: Dictionary


func _init(r: Corrida, p: Dictionary) -> void:
	corrida = r
	jogador = p
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_CENTER_LEFT)
	offset_left = 30
	offset_right = 60
	offset_top = -150
	offset_bottom = 130


func _process(_dt: float) -> void:
	queue_redraw()


func _lugar(metro: float) -> float:
	return size.y * clampf(inverse_lerp(corrida.pista.metro_largada, corrida.pista.metro_chegada, metro), 0.0, 1.0)


func _draw() -> void:
	draw_line(Vector2(8, 0), Vector2(8, size.y), Color(0, 0, 0, 0.45), 8.0)
	for a in corrida.pista.atalhos:
		draw_line(Vector2(8, _lugar(a.entra)), Vector2(8, _lugar(a.sai)), Color("ff7a1a"), 4.0)
	draw_rect(Rect2(0, size.y - 3, 17, 6), Color.WHITE)
	for p in corrida.pilotos:
		if p != jogador and p.fora < 0.0:
			draw_circle(Vector2(8, _lugar(p.carrinho.progresso)), 5.0, p.aparencia.get("cor", Color.WHITE))
	var y := _lugar(jogador.carrinho.progresso)
	draw_circle(Vector2(8, y), 9.0, Color.WHITE)
	draw_circle(Vector2(8, y), 6.5, jogador.aparencia.get("cor", Color.RED))
