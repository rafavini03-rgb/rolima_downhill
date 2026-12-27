class_name Progresso
extends RefCounted
## Moedas, pecas, pinturas, recordes e fantasmas. Fica em user://progresso.json.

static var pasta := "user://"
static var _v := {}


static func _abrir() -> Dictionary:
	if _v.is_empty():
		_v = {"moedas": 0, "pecas": {}, "cor": "vermelho", "cores": ["vermelho", "azul"], "recordes": {},
			"piloto": "zeca", "carro": "tabua", "pilotos": [], "carros": [], "trofeus": {}}
		_v.merge(Arquivo.ler(pasta + "progresso.json"), true)
	return _v


static func gravar() -> void:
	Arquivo.gravar(pasta + "progresso.json", _abrir())


static func moedas() -> int:
	return int(_abrir().moedas)


static func ganhar(n: int) -> void:
	_abrir().moedas = moedas() + n


static func pagar(n: int) -> bool:
	if moedas() < n:
		return false
	_v.moedas = moedas() - n
	return true


static func nivel(peca: String) -> int:
	return int(_abrir().pecas.get(peca, 0))


static func subir(peca: String) -> void:
	_abrir().pecas[peca] = nivel(peca) + 1


static func cor() -> String:
	return _abrir().cor


static func usar_cor(c: String) -> void:
	if not tem_cor(c):
		_abrir().cores.append(c)
	_abrir().cor = c


static func tem_cor(c: String) -> bool:
	return _abrir().cores.has(c)


static func recorde(pista: String) -> float:
	return float(_abrir().recordes.get(pista, 0.0))


static func novo_recorde(pista: String, tempo: float) -> void:
	_abrir().recordes[pista] = tempo


static func tem_piloto(id: String) -> bool:
	return CatalogoPilotos.PILOTOS[id].preco == 0 or _abrir().pilotos.has(id)


static func tem_carro(id: String) -> bool:
	return CatalogoCarrinhos.CARRINHOS[id].preco == 0 or _abrir().carros.has(id)


static func piloto() -> String:
	var p: String = _abrir().piloto
	return p if CatalogoPilotos.PILOTOS.has(p) and tem_piloto(p) else "zeca"


static func carro() -> String:
	var c: String = _abrir().carro
	return c if CatalogoCarrinhos.CARRINHOS.has(c) and tem_carro(c) else "tabua"


## Compra se ainda nao tem. Devolve falso se faltam moedas.
static func usar_piloto(id: String) -> bool:
	if not tem_piloto(id):
		if not pagar(CatalogoPilotos.PILOTOS[id].preco):
			return false
		_v.pilotos.append(id)
	_abrir().piloto = id
	gravar()
	return true


static func usar_carro(id: String) -> bool:
	if not tem_carro(id):
		if not pagar(CatalogoCarrinhos.CARRINHOS[id].preco):
			return false
		_v.carros.append(id)
	_abrir().carro = id
	gravar()
	return true


## Usa sem comprar, para as opcoes de linha de comando.
static func emprestar(id_piloto: String, id_carro: String) -> void:
	_abrir().pilotos.append(id_piloto)
	_v.carros.append(id_carro)
	_v.piloto = id_piloto
	_v.carro = id_carro


## 3 ouro, 2 prata, 1 bronze.
static func trofeu(copa: String) -> int:
	return int(_abrir().trofeus.get(copa, 0))


static func ganhar_trofeu(copa: String, qual: int) -> void:
	_abrir().trofeus[copa] = maxi(trofeu(copa), qual)


## Os desafios de outros dias nao servem mais.
static func limpar_diarios(menos: String) -> void:
	for k: String in _abrir().recordes.keys():
		if k.begins_with("diario_") and k != menos:
			_v.recordes.erase(k)
			DirAccess.remove_absolute("%sfantasma_%s.bin" % [pasta, k])


static func gravar_fantasma(pista: String, fotos: PackedFloat32Array, aparencia := {}) -> void:
	var f := FileAccess.open("%sfantasma_%s.bin" % [pasta, pista], FileAccess.WRITE)
	if f:
		f.store_var({"versao": 1, "fotos": fotos, "aparencia": aparencia})


static func ler_fantasma(pista: String) -> PackedFloat32Array:
	return _abrir_fantasma(pista).get("fotos", PackedFloat32Array())


static func aparencia_fantasma(pista: String) -> Dictionary:
	return _abrir_fantasma(pista).get("aparencia", {})


static func _abrir_fantasma(pista: String) -> Dictionary:
	var c := "%sfantasma_%s.bin" % [pasta, pista]
	if FileAccess.file_exists(c):
		var d: Variant = FileAccess.open(c, FileAccess.READ).get_var()
		if d is Dictionary and d.get("versao") == 1 and d.get("fotos") is PackedFloat32Array:
			return d
	return {}
