class_name Progresso
extends RefCounted
## Moedas, pecas, pinturas, recordes e fantasmas. Fica em user://progresso.json.

static var pasta := "user://"
static var _v := {}


static func _abrir() -> Dictionary:
	if _v.is_empty():
		_v = {"moedas": 0, "pecas": {}, "cor": "vermelho", "cores": ["vermelho", "azul"], "recordes": {}}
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


static func gravar_fantasma(pista: String, fotos: PackedFloat32Array) -> void:
	var f := FileAccess.open("%sfantasma_%s.bin" % [pasta, pista], FileAccess.WRITE)
	if f:
		f.store_var({"versao": 1, "fotos": fotos})


static func ler_fantasma(pista: String) -> PackedFloat32Array:
	var c := "%sfantasma_%s.bin" % [pasta, pista]
	if FileAccess.file_exists(c):
		var d: Variant = FileAccess.open(c, FileAccess.READ).get_var()
		if d is Dictionary and d.get("versao") == 1 and d.get("fotos") is PackedFloat32Array:
			return d.fotos
	return PackedFloat32Array()
