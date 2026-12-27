class_name ModoCopa
extends ModoBots
## Campeonato: varias corridas seguidas contra os mesmos rivais, com pontos por posicao.

const COPAS := {
	"bairro": {"nome": "Copa do Bairro", "pistas": ["ladeira", "centro", "festa"], "premio": 300},
	"interior": {"nome": "Copa do Interior", "pistas": ["fazenda", "serra", "orla"], "premio": 400},
	"brasil": {"nome": "Grande Copa Brasil", "pistas": ["ladeira", "fazenda", "centro", "orla", "festa", "serra"], "premio": 900},
}
const PONTOS := [10, 7, 5, 3, 2, 1]

## Copa em andamento: {id, etapa, rivais, pontos: {nome: total}}. Vazio quando nao ha nenhuma.
static var atual := {}


static func comecar(id: String) -> void:
	atual = {"id": id, "etapa": 0, "rivais": [], "pontos": {}}


static func pista_atual() -> String:
	return COPAS[atual.id].pistas[atual.etapa]


## Na copa grande, algumas etapas sao na chuva.
static func chove() -> bool:
	return atual.id == "brasil" and atual.etapa % 3 == 2


func _rivais() -> Array:
	if atual.rivais.is_empty():
		atual.rivais = super()
	return atual.rivais


func aviso() -> String:
	if atual.is_empty():
		return ""
	return "%s, etapa %d de %d" % [COPAS[atual.id].nome, atual.etapa + 1, COPAS[atual.id].pistas.size()]


func tabela() -> Array:
	var t: Array = atual.pontos.keys()
	t.sort_custom(func(a: String, b: String) -> bool: return atual.pontos[a] > atual.pontos[b])
	return t


func resultado() -> Dictionary:
	var r := super()
	var i := 0
	for p in corrida.ordem():
		atual.pontos[p.nome] = atual.pontos.get(p.nome, 0) + PONTOS[i]
		i += 1
	var t := tabela()
	r.ordem = "Pontos:  " + "   ".join(t.map(func(n: String) -> String: return "%s %d" % [n, atual.pontos[n]]))
	r.sem_repetir = true
	atual.etapa += 1
	if atual.etapa < COPAS[atual.id].pistas.size():
		r.proxima = CatalogoPistas.PISTAS[pista_atual()].nome
		return r
	var lugar := t.find(jogador.nome) + 1
	r.titulo = "CAMPEÃO!" if lugar == 1 else "%dº NA COPA" % lugar
	r.medalha = maxi(4 - lugar, 0)
	if lugar <= 3:
		r.linhas.append(["%s: %dº lugar" % [COPAS[atual.id].nome, lugar], roundi(COPAS[atual.id].premio * [1.0, 0.6, 0.35][lugar - 1] * FATOR[dificuldade])])
	Progresso.ganhar_trofeu(atual.id, r.medalha)
	atual = {}
	return r
