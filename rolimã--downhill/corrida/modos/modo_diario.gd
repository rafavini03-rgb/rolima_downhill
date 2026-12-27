class_name ModoDiario
extends ModoTempo
## Desafio do dia: a data sorteia pista, clima, piloto e rolima, sem as pecas da oficina.
## Todo mundo recebe as mesmas condicoes, sem precisar de internet.

const PREMIO := 150

## Fixado ao entrar: quem comeca antes da meia-noite termina no mesmo desafio.
var _data: String = hoje().data


static func hoje() -> Dictionary:
	return do_dia(Time.get_date_string_from_system())


static func do_dia(data: String) -> Dictionary:
	var s := RandomNumberGenerator.new()
	s.seed = hash("rolima " + data)
	var pistas := CatalogoPistas.PISTAS.keys()
	var pilotos := CatalogoPilotos.PILOTOS.keys()
	var carros := CatalogoCarrinhos.CARRINHOS.keys()
	return {"data": data, "pista": pistas[s.randi() % pistas.size()], "chuva": s.randf() < 0.4, "piloto": pilotos[s.randi() % pilotos.size()],
		"carro": carros[s.randi() % carros.size()], "cor": Oficina.CORES.keys()[s.randi() % Oficina.CORES.size()]}


func chave() -> String:
	return "diario_" + _data


func montar() -> void:
	Progresso.limpar_diarios(chave())
	super()


func resultado() -> Dictionary:
	var primeira := Progresso.recorde(chave()) <= 0.0
	var r := super()
	if primeira:
		r.linhas.append(["Desafio de hoje cumprido", PREMIO])
	return r
