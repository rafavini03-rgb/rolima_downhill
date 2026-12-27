class_name Comando
extends RefCounted
## O que um piloto pede ao carrinho em um tick. Jogador, bot, fantasma e, no futuro,
## jogador remoto produzem isto, e a simulacao nao sabe de quem veio.

## -1 esquerda, 1 direita.
var direcao := 0.0
## Peso do corpo: -1 esquerda, 1 direita.
var inclinar := 0.0
var freio := 0.0
var abaixar := false
## Pe no chao: arranque na largada e embalo quando o carrinho esta quase parado.
var empurrar := false
