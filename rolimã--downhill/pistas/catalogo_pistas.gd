class_name CatalogoPistas
extends RefCounted
## Pistas que aparecem no menu. Uma pista nova so precisa entrar aqui.
## medalhas: segundos para ouro, prata e bronze.

const PISTAS := {
	"ladeira": {"nome": "Ladeira do Bairro", "texto": "Buracos, cachorros, carros e quintais.", "medalhas": [63.0, 70.0, 80.0], "som": "bairro", "musica": "corrida", "dificil": 1},
	"serra": {"nome": "Serra", "texto": "Neblina, cotovelos e guard-rail.", "medalhas": [59.0, 68.0, 78.0], "som": "serra", "musica": "viola", "dificil": 3},
	"centro": {"nome": "Centro Histórico", "texto": "Paralelepípedo, casarões e becos.", "medalhas": [59.0, 70.0, 80.0], "som": "centro", "musica": "samba", "dificil": 2},
	"orla": {"nome": "Orla", "texto": "Do morro à praia. A areia freia.", "medalhas": [55.0, 65.0, 75.0], "som": "orla", "musica": "samba", "dificil": 2},
	"fazenda": {"nome": "Fazenda", "texto": "Terra, lama, porteiras e galinhas.", "medalhas": [61.0, 71.0, 81.0], "som": "fazenda", "musica": "viola", "dificil": 2},
	"festa": {"nome": "Festa Junina", "texto": "Noite, bandeirinhas, barracas e fogueira.", "medalhas": [54.0, 61.0, 71.0], "som": "festa", "musica": "quadrilha", "dificil": 2},
}
## Na chuva a descida e mais lenta, e as medalhas acompanham.
const FATOR_CHUVA := 1.06


static func criar(id: String, chuva := false) -> Pista:
	return load("res://pistas/%s/%s.gd" % [id, id]).new(chuva)


## Nome usado nos recordes e fantasmas: cada pista tem um seco e um de chuva.
static func chave(id: String, chuva: bool) -> String:
	return id + "_chuva" if chuva else id


static func metas(id: String, chuva: bool) -> Array:
	return PISTAS[id].medalhas.map(func(t: float) -> float: return roundf(t * FATOR_CHUVA) if chuva else t)


## 3 ouro, 2 prata, 1 bronze, 0 nada.
static func medalha(id: String, tempo: float, chuva := false) -> int:
	if tempo <= 0.0:
		return 0
	var m := metas(id, chuva)
	for i in 3:
		if tempo <= m[i]:
			return 3 - i
	return 0
