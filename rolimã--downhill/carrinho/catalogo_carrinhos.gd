class_name CatalogoCarrinhos
extends RefCounted
## Os rolimas que da para escolher. Os numeros da fisica ficam em um .tres por modelo,
## e a aparencia em VisualCarrinho. preco 0 ja vem liberado.

const CARRINHOS := {
	"tabua": {"nome": "Tábua clássica", "texto": "Equilibrada. Boa para tudo.", "preco": 0},
	"caixote": {"nome": "Caixote de feira", "texto": "Aguenta pancada, mas segura o vento.", "preco": 0},
	"porta": {"nome": "Porta velha", "texto": "Larga e firme na curva. Demora a virar.", "preco": 250},
	"carrinho_de_mao": {"nome": "Carrinho de mão", "texto": "Vira num instante. Freia pouco.", "preco": 400},
	"sofa": {"nome": "Sofá da sala", "texto": "Pesado: embala bem e quase não tomba.", "preco": 600},
	"tambor": {"nome": "Tambor turbinado", "texto": "O mais rápido em linha reta. Escorrega fácil.", "preco": 900},
}


static func dados(id: String) -> DadosCarrinho:
	return load("res://carrinho/%s.tres" % id)


## De 0 a 1, para as barras do menu: velocidade, curva, freio e resistencia.
static func notas(d: DadosCarrinho) -> Dictionary:
	return {
		"Velocidade": clampf(inverse_lerp(1.88, 2.25, d.puxada * (0.0046 / d.arrasto) ** 0.35), 0.05, 1.0),
		"Curva": clampf(inverse_lerp(11.5, 18.0, d.aderencia * (d.resposta / 6.0) ** 0.25), 0.05, 1.0),
		"Freio": clampf(inverse_lerp(6.0, 14.0, d.freio), 0.05, 1.0),
		"Resistência": clampf(inverse_lerp(6.0, 14.5, d.impacto_tombo), 0.05, 1.0),
	}
