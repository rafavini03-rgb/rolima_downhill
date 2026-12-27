class_name CatalogoPistas
extends RefCounted
## Pistas que aparecem no menu. Uma pista nova so precisa entrar aqui.
## medalhas: segundos para ouro, prata e bronze.

const PISTAS := {
	"ladeira": {"nome": "Ladeira do Bairro", "script": "res://pistas/ladeira/ladeira.gd", "medalhas": [63.0, 70.0, 80.0], "ambiente": "bairro"},
}


static func criar(id: String) -> Pista:
	return load(PISTAS[id].script).new()


## 3 ouro, 2 prata, 1 bronze, 0 nada.
static func medalha(id: String, tempo: float) -> int:
	if tempo <= 0.0:
		return 0
	for i in 3:
		if tempo <= PISTAS[id].medalhas[i]:
			return 3 - i
	return 0
