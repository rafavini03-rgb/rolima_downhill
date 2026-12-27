class_name CatalogoPilotos
extends RefCounted
## Quem pode pilotar. ajuste multiplica numeros do carrinho, sempre pouco: o jeito de cada um
## aparece, mas ninguem ganha so pela escolha. cabelo e enfeite dizem o que VisualCarrinho monta.

const PILOTOS := {
	"zeca": {"nome": "Zeca", "texto": "O moleque da rua. Bom em tudo.", "preco": 0, "ajuste": {},
		"pele": Color("9c6239"), "camisa": Color("f7d038"), "detalhe": Color("2c9a55"), "short": Color("2f6fd0"), "pe": Color("3fa7e0"),
		"cabelo": "curto", "cor_cabelo": Color("241a17"), "enfeite": "bone", "tam": Vector3(1, 1, 1)},
	"tonha": {"nome": "Tonha", "texto": "Rainha das curvas.", "preco": 0, "ajuste": {"aderencia": 1.03, "puxada": 0.988},
		"pele": Color("6e4329"), "camisa": Color("e85a9b"), "detalhe": Color("ffd84d"), "short": Color("7d4bc4"), "pe": Color("ffffff"),
		"cabelo": "black", "cor_cabelo": Color("2a1b16"), "enfeite": "laco", "tam": Vector3(0.96, 1.0, 0.96)},
	"bigode": {"nome": "Seu Bigode", "texto": "Pesado: embala mais e freia menos.", "preco": 0, "ajuste": {"puxada": 1.018, "freio": 0.92, "resposta": 0.94},
		"pele": Color("d79a6b"), "camisa": Color("d9543f"), "detalhe": Color("fbf6ea"), "short": Color("4a4d62"), "pe": Color("5a3a2a"),
		"cabelo": "careca", "cor_cabelo": Color("2f2320"), "enfeite": "bigode", "tam": Vector3(1.22, 1.0, 1.24)},
	"pipoca": {"nome": "Pipoca", "texto": "Leve e ligeiro, com a panela da mãe na cabeça.", "preco": 0, "ajuste": {"resposta": 1.1, "arrasto": 0.985, "impacto_tombo": 0.92},
		"pele": Color("f0c49b"), "camisa": Color("3fa7e0"), "detalhe": Color("ffffff"), "short": Color("e2483d"), "pe": Color("ffd23f"),
		"cabelo": "curto", "cor_cabelo": Color("c9742a"), "enfeite": "panela", "tam": Vector3(0.86, 0.84, 0.86)},
	"cida": {"nome": "Dona Cida", "texto": "Freia como ninguém. O chinelo dela é lenda.", "preco": 0, "ajuste": {"freio": 1.14, "vida_chinelo": 1.25, "puxada": 0.99},
		"pele": Color("c98f66"), "camisa": Color("5fb3b3"), "detalhe": Color("fbf6ea"), "short": Color("8a5bb5"), "pe": Color("e2483d"),
		"cabelo": "coque", "cor_cabelo": Color("dcdce4"), "enfeite": "oculos", "tam": Vector3(1.08, 0.94, 1.08)},
	"ligeirinho": {"nome": "Ligeirinho", "texto": "Corta o vento, mas sofre nas batidas.", "preco": 0, "ajuste": {"arrasto": 0.965, "impacto_tombo": 0.9, "aderencia": 0.985},
		"pele": Color("8a5535"), "camisa": Color("2f9e4f"), "detalhe": Color("ffd84d"), "short": Color("ffffff"), "pe": Color("23242c"),
		"cabelo": "topete", "cor_cabelo": Color("f2c14e"), "enfeite": "natacao", "tam": Vector3(0.88, 1.08, 0.88)},
	"severino": {"nome": "Severino", "texto": "Vaqueiro. Aguenta qualquer tranco.", "preco": 300, "ajuste": {"impacto_tombo": 1.15, "impacto_dano": 1.15, "aderencia": 1.01, "puxada": 0.992},
		"pele": Color("a86a42"), "camisa": Color("a8713c"), "detalhe": Color("6b4128"), "short": Color("7a4f2c"), "pe": Color("4a2e1c"),
		"cabelo": "curto", "cor_cabelo": Color("241a17"), "enfeite": "couro", "tam": Vector3(1.02, 1.02, 1.02)},
	"caramelo": {"nome": "Caramelo", "texto": "O vira-lata mais amado do Brasil. Fareja vácuo.", "preco": 500, "ajuste": {"arrasto": 0.975, "aderencia": 1.015, "freio": 0.92},
		"pele": Color("d99a4e"), "camisa": Color("d99a4e"), "detalhe": Color("e23d3d"), "short": Color("cf8d42"), "pe": Color("f3dcb8"),
		"cabelo": "cachorro", "cor_cabelo": Color("b9772f"), "enfeite": "coleira", "tam": Vector3(0.95, 0.92, 0.95)},
}


static func ajustar(d: DadosCarrinho, id: String) -> DadosCarrinho:
	var ajuste: Dictionary = PILOTOS[id].ajuste
	for k: String in ajuste:
		d.set(k, d.get(k) * ajuste[k])
	return d
