class_name Arquivo
extends RefCounted
## Grava JSON sem risco de ficar pela metade: escreve ao lado e so depois troca.

static func gravar(caminho: String, dados: Dictionary) -> void:
	var f := FileAccess.open(caminho + ".novo", FileAccess.WRITE)
	if f == null:
		push_warning("Nao deu para gravar " + caminho)
		return
	f.store_string(JSON.stringify(dados, "\t"))
	f.close()
	if FileAccess.file_exists(caminho):
		DirAccess.copy_absolute(caminho, caminho + ".antigo")
	DirAccess.rename_absolute(caminho + ".novo", caminho)


static func ler(caminho: String) -> Dictionary:
	for c: String in [caminho, caminho + ".antigo"]:
		if FileAccess.file_exists(c):
			var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(c))
			if v is Dictionary:
				return v
	return {}
