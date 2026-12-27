class_name Ajustes
extends RefCounted
## Configuracoes gravadas em user://ajustes.json.

const PADRAO := {
	"vol_geral": 0.9, "vol_musica": 0.55, "vol_efeitos": 0.9, "vol_ambiente": 0.7,
	"brilho": true, "cores": true, "neblina": true, "desfoque": 1.0, "tremor": 1.0,
	"sombras": true, "particulas": true, "marcas": true, "escala": 1.0, "longe": true, "fps": 0, "tela_cheia": false,
	"teclas": {}, "toque": {}, "toque_tamanho": 1.0, "inclinar": false, "inclinar_forca": 0.5, "inclinar_inverte": false,
	"dificuldade": "medio", "modo": "tempo", "pista": "ladeira", "chuva": false, "copa": "bairro",
}
const LEVE := {"brilho": false, "desfoque": 0.0, "sombras": false, "particulas": true, "marcas": false, "longe": false, "escala": 0.75}
const COMPLETO := {"brilho": true, "desfoque": 1.0, "sombras": true, "particulas": true, "marcas": true, "longe": true, "escala": 1.0}

static var caminho := "user://ajustes.json"
static var _v := {}
static var _ouvintes: Array[Callable] = []


static func _abrir() -> void:
	if not _v.is_empty():
		return
	_v = PADRAO.duplicate(true)
	if OS.has_feature("mobile"):
		_v.merge({"brilho": false, "desfoque": 0.5, "longe": false, "escala": 0.85}, true)
	var salvo := Arquivo.ler(caminho)
	for k: String in salvo:
		if PADRAO.has(k) and (typeof(salvo[k]) == typeof(PADRAO[k]) or (salvo[k] is float and PADRAO[k] is int)):
			_v[k] = salvo[k]


static func ler(nome: String) -> Variant:
	_abrir()
	return _v[nome]


static func mudar(nome: String, valor: Variant) -> void:
	aplicar({nome: valor})


static func aplicar(varios: Dictionary) -> void:
	_abrir()
	_v.merge(varios, true)
	Arquivo.gravar(caminho, _v)
	_ouvintes = _ouvintes.filter(func(c: Callable) -> bool: return c.is_valid())
	for c in _ouvintes:
		c.call()


## Vale so ate fechar o jogo. Para as opcoes de linha de comando.
static func usar(nome: String, valor: Variant) -> void:
	_abrir()
	_v[nome] = valor


## Chama agora e a cada mudanca.
static func ouvir(c: Callable) -> void:
	_ouvintes.append(c)
	c.call()
