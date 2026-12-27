class_name PistaTeste
extends Pista
## Pista de teste da fisica: um exemplo de cada situacao, em cerca de um minuto.

func _descrever() -> void:
	tracado = Tracado.de_trechos([
		{"m": 70, "desce": 13, "largura": 9},                 # embalo
		{"m": 55, "curva": 50, "desce": 13},                  # curva aberta
		{"m": 30, "desce": 14},
		{"m": 40, "curva": -62, "desce": 12},                 # S
		{"m": 14, "desce": 12},
		{"m": 40, "curva": 62, "desce": 12},
		{"m": 75, "desce": 15, "largura": 8},                 # reta com lombadas
		{"m": 32, "curva": -125, "desce": 8, "largura": 10},  # cotovelo
		{"m": 60, "desce": 17},                               # descida forte e rampa
		{"m": 60, "desce": 11, "largura": 9},
		{"m": 48, "curva": 80, "desce": 12},                  # curva longa
		{"m": 60, "desce": 14, "largura": 6},                 # trecho estreito com pneus
		{"m": 26, "curva": 70, "desce": 9, "largura": 8},     # curva fechada
		{"m": 26, "curva": -70, "desce": 9},
		{"m": 90, "desce": 18, "largura": 9},                 # descida final, para velocidade maxima
		{"m": 60, "curva": -35, "desce": 14, "largura": 9},
		{"m": 50, "desce": 6, "largura": 10},
		{"m": 45, "desce": 0, "largura": 12},
	], [
		{"s": 268, "m": 3.0, "h": 0.16},                      # lombadas
		{"s": 292, "m": 3.0, "h": 0.16},
		{"s": 470, "m": 4.0, "h": -0.22},                     # valeta
		{"s": 735, "m": 14.0, "h": 0.9},                      # morrinho que tira do chao
	])
	metro_chegada = 850.0


func _enfeitar() -> void:
	rampa(395, 1.6, 3.4, 6.0, 0.95)
	for p: Vector2 in [Vector2(120, -2.2), Vector2(222, 2.0), Vector2(425, -2.4), Vector2(540, 1.5), Vector2(556, -1.5), Vector2(572, 1.5), Vector2(700, -2.2), Vector2(800, 2.6)]:
		pneus(p.x, p.y)
	portico(metro_largada + 2.0, Color("2f9e6e"))
	portico(metro_chegada, Color("e8b02e"))
	vizinhanca(32)
