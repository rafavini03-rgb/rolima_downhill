class_name Oficina
extends RefCounted
## O que se compra e o que cada nivel muda no carrinho.

const PRECOS := [120, 300, 700]
const PRECO_COR := 80
const PECAS := {
	"rodas": {"nome": "Rodas", "texto": "Rolamentos melhores: mais velocidade"},
	"eixo": {"nome": "Eixo", "texto": "Eixo firme: segura mais nas curvas"},
	"freio": {"nome": "Chinelo", "texto": "Sola grossa: freia mais e dura mais"},
}
const CORES := {
	"vermelho": Color("e23d3d"), "azul": Color("2f6fd0"), "verde": Color("2f9e4f"), "amarelo": Color("f2b91e"),
	"rosa": Color("e85a9b"), "roxo": Color("7d4bc4"), "laranja": Color("f07a22"), "preto": Color("34343f"),
}


## Copia do modelo com as pecas aplicadas. niveis: {peca: 0 a 3}.
static func montar(base: DadosCarrinho, niveis: Dictionary) -> DadosCarrinho:
	var d: DadosCarrinho = base.duplicate()
	var r: int = niveis.get("rodas", 0)
	var e: int = niveis.get("eixo", 0)
	var f: int = niveis.get("freio", 0)
	d.puxada *= 1.0 + 0.02 * r
	d.arrasto *= 1.0 - 0.035 * r
	d.atrito *= 1.0 - 0.15 * r
	d.aderencia *= 1.0 + 0.045 * e
	d.resposta *= 1.0 + 0.06 * e
	d.freio *= 1.0 + 0.09 * f
	d.vida_chinelo *= 1.0 + 0.25 * f
	return d


static func meus_niveis() -> Dictionary:
	var n := {}
	for p: String in PECAS:
		n[p] = Progresso.nivel(p)
	return n


static func meu_carrinho() -> DadosCarrinho:
	return CatalogoPilotos.ajustar(montar(CatalogoCarrinhos.dados(Progresso.carro()), meus_niveis()), Progresso.piloto())


static func minha_aparencia() -> Dictionary:
	return {"carro": Progresso.carro(), "piloto": Progresso.piloto(), "cor": CORES[Progresso.cor()]}


## Devolve falso se faltam moedas ou se ja esta no maximo.
static func comprar(peca: String) -> bool:
	var n := Progresso.nivel(peca)
	if n >= PRECOS.size() or not Progresso.pagar(PRECOS[n]):
		return false
	Progresso.subir(peca)
	Progresso.gravar()
	return true


static func pintar(cor: String) -> bool:
	if not Progresso.tem_cor(cor) and not Progresso.pagar(PRECO_COR):
		return false
	Progresso.usar_cor(cor)
	Progresso.gravar()
	return true
