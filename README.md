# Rolimã: Downhill

Corrida de carrinho de rolimã em 3D low poly, para Windows e Android. Não há motor: a gravidade empurra, e o jogador controla direção, freio e peso do corpo. Godot 4.7.2, GDScript.

O projeto Godot fica em `rolimã--downhill/`.

## Estado

**Pista de teste da física pronta, esperando a opinião do Rafael.** A Ladeira do Bairro só começa depois disso.

## Plano da 0.1.0

1. **Física na pista de teste** (feito, em avaliação): descida, curvas, peso, abaixar, chinelo, arranque, raspão, batida, tombo e reinício.
2. **Ladeira do Bairro:** traçado com pelo menos dois atalhos (escadaria e quintal), buracos, valetas, carros e cachorros.
3. **Corrida:** contra o tempo com fantasma, bots em três dificuldades, vácuo, posições e medalhas.
4. **Oficina e progresso:** moedas, rodas, eixo, freio, pintura e jogo salvo.
5. **Menus e ajustes:** teclado configurável, toque com tamanho e posição, inclinação do aparelho, volumes, efeitos e perfil leve.
6. **Acabamento:** marcas na pista, música, sons do bairro, ícone, desempenho.
7. **Publicação:** exportar, assinar, o Rafael aprovar, Release e cadastro em `loja/apps.json` do launcher.

## Como testar

- Abra o projeto e aperte F5. A e D (ou setas) viram, W abaixa, S freia, Q e E jogam o peso antes da curva, R recomeça, F1 liga o piloto automático.
- Espaço bem na hora do JÁ dá o arranque melhor.
- Controle: analógico esquerdo vira, direito joga o peso, gatilho esquerdo freia, direito abaixa, X empurra, Y recomeça.
- Toque no PC: `-- --toque`. Piloto automático desde a largada: `-- --auto`. Com um tombo no meio: `-- --auto --tombo`.
- Teste automático: `godot --headless --fixed-fps 60 --path rolimã--downhill --script res://testes/descida.gd`. Mostra tempo, velocidade a cada 50 m, batidas e pousos.
- Teste do toque: o mesmo comando com `testes/toque.gd` e `-- --toque` no fim.
- Fotos da tela: `testes/fotos.gd`.

## Onde fica cada coisa

| Pasta | Conteúdo |
|---|---|
| `nucleo/` | `Comando`: o que um piloto pede em um tick |
| `controle/` | Quem produz comandos: `ControleJogador` (teclado, controle, `Toque`) e `PilotoAuto` (base dos bots) |
| `carrinho/` | `DadosCarrinho` com um `.tres` por modelo, `Carrinho` (simulação) e `VisualCarrinho` (só aparência) |
| `pistas/` | `Tracado` (linha central), `Pista` (rua, calçada, mureta, terreno), `Malha` e uma pasta por pista |
| `corrida/` | `Corrida`: largada, tempo e chegada em um só lugar |
| `visual/`, `som/`, `interface/` | Câmera, luz e desfoque; sons gerados; painel |
| `testes/` | Fora das versões publicadas |

## Decisões

- **Física própria, sem `VehicleBody3D`:** quatro raios acham o chão e uma esfera acha as paredes. É previsível, igual para todos e fácil de ajustar nos números de `tabua.tres`.
- **Aderência com limite:** dentro dele a curva não rouba velocidade. Passando dele, o carrinho escorrega e perde. Inclinar dá até 35% a mais, abaixar tira até 30%.
- **O corpo acompanha a direção com atraso,** o que resolve o toque sem mais botões. Quem joga o peso antes, com Q e E ou o analógico direito, entra na curva já firme.
- **O carrinho nunca vira para cima da ladeira:** o ângulo com a pista para em cerca de 70 graus.
- **Renderizador Compatibility nos dois sistemas:** mais amplo em celulares, e o PC mostra o mesmo visual.
- **Uma pista nova** herda de `Pista`, descreve o traçado em `_descrever()` e enfeita em `_enfeitar()`.
- **O "ã" na pasta não atrapalha:** exportação de depuração para Android testada com "ã" no projeto e na saída, e o APK abriu no emulador.
- **Pacote Android:** `br.com.addes.rolimadownhill`. Não pode mudar depois de publicado.
- **Multiplayer:** ainda não existe. `Carrinho.simular()` só recebe `Comando`, e `Corrida` decide tudo, para depois rodar no host.
