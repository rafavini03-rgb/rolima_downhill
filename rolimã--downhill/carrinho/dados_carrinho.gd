class_name DadosCarrinho
extends Resource
## Numeros de um carrinho. Cada modelo e um .tres, e a oficina vai mexer em uma copia.

@export var nome := "Tábua clássica"

@export_group("Descida")
## Quanto a ladeira puxa, em relacao a gravidade real.
@export var puxada := 2.0
## Perda constante dos rolamentos, em m/s2.
@export var atrito := 0.25
## Resistencia do ar, multiplicada pela velocidade ao quadrado.
@export var arrasto := 0.0046
## Fracao do arrasto que sobra com o piloto abaixado.
@export var arrasto_abaixado := 0.66

@export_group("Curva")
## Aceleracao lateral que as rodas seguram, em m/s2.
@export var aderencia := 14.0
## Aderencia extra com o corpo todo para dentro da curva.
@export var bonus_inclinar := 0.35
## Aderencia perdida com o piloto abaixado.
@export var perda_abaixado := 0.3
## Raio da curva mais fechada em baixa velocidade, em metros.
@export var raio_minimo := 5.0
## Rapidez com que a direcao responde.
@export var resposta := 6.0

@export_group("Freio de chinelo")
@export var freio := 10.0
## Metros freando com forca total ate gastar o chinelo.
@export var vida_chinelo := 260.0
## Eficiencia do chinelo gasto.
@export var freio_gasto := 0.35

@export_group("Batidas")
@export var impacto_dano := 5.0
@export var impacto_tombo := 9.5
