class_name Atalho
extends RefCounted
## Desvio que sai da pista em `entra` e volta em `sai`, os dois em metros da pista principal.

var nome := ""
var linha: Tracado
var entra := 0.0
var sai := 0.0
var piso: StringName = &"asfalto"
## Metros do atalho entre os quais ele ja esta fora da rua.
var solto_de := 0
var solto_ate := 0


## Quanto da pista principal corresponde a este metro do atalho. Serve para as posicoes.
func progresso(metro: float) -> float:
	return lerpf(entra, sai, clampf(metro / linha.comprimento, 0.0, 1.0))


func economia() -> float:
	return sai - entra - linha.comprimento
