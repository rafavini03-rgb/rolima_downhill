# Rolimã: Downhill

Corrida de carrinho de rolimã em 3D low poly, para Windows e Android. Não há motor: a gravidade empurra, e o jogador controla direção, freio e peso do corpo. Godot 4.7.2, GDScript.

O projeto Godot fica em `rolimã--downhill/`.

## Estado

**0.2.0 aprovada para publicação em 27/12/2026**, depois de conferir os atalhos e o salvamento das moedas. Traz telas de escolha, seis mapas, oito pilotos, seis rolimãs, chuva e seis modos. A 0.1.0 já estava publicada e no launcher, assinada com a mesma chave.

Falta testar em celular real: FPS, toque com os dedos, inclinação do aparelho e volume dos sons. As pistas novas têm de três a cinco vezes mais triângulos que as da 0.1.0; por isso o celular começa com *Cenário distante* desligado.

## Como testar

- Abra o projeto e aperte F5. A e D (ou setas) viram, W abaixa, S freia, Q e E jogam o peso antes da curva, Espaço na hora do JÁ dá o arranque, R recomeça, Esc pausa. F1 liga o piloto automático nas versões de depuração.
- Controle: analógico esquerdo vira, direito joga o peso, gatilho esquerdo freia, direito abaixa, X empurra, Y recomeça, Start pausa.
- Opções de linha de comando: veja o topo de `principal.gd`. Por exemplo, `-- --toque` mostra os botões de toque no PC, e `-- --modo=bots --pista=serra --chuva` abre direto na corrida.
- **Testes automáticos** (`bash ferramentas/testar.sh <godot>` roda todos em um pacote exportado):

| Roteiro | O que confere |
|---|---|
| `testes/jogo.gd` | Todos os modos e telas, recorde, fantasma, pausa, reinício, moedas, compras, teclas e progresso salvo. Use `--auto` |
| `testes/bots.gd` | Duas corridas de bots na dificuldade e pista pedidas (`medio serra --chuva`): todos precisam chegar |
| `testes/descida.gd` | Tempo, velocidade e batidas de uma descida em qualquer pista. `--atalhos` entra em todos |
| `testes/salvar.gd` | Compra em uma execução e confere em outra se moedas e compras voltaram |
| `testes/toque.gd` | Arranque e direção pelo toque |
| `testes/toque_menu.gd` | Do menu à largada só com o dedo. Precisa de tela |
| `testes/mapa.gd` | Trechos que se cruzam, atalhos que encostam na rua fora das portas, e uma planta vista de cima |
| `testes/fotos.gd`, `testes/desempenho.gd` | Fotos da tela e FPS. Precisam de tela |

Os roteiros aceitam `--dados=pasta`, para não mexer no seu progresso.

## Onde fica cada coisa

| Pasta | Conteúdo |
|---|---|
| `nucleo/` | `Comando` (o que um piloto pede em um tick), `Ajustes`, `Progresso` e `Arquivo` |
| `controle/` | Quem produz comandos: `ControleJogador` (teclado, controle, `Toque`) e `PilotoAuto` (bots) |
| `carrinho/` | `DadosCarrinho` com um `.tres` por modelo, `CatalogoCarrinhos`, `CatalogoPilotos`, `Carrinho` (simulação) e `VisualCarrinho` (só aparência) |
| `pistas/` | `CatalogoPistas`, `Tracado` (linha central), `Atalho`, `Pista` (base e peças prontas), `Malha` (formas), `Modelos` (plantas, casas, carros, bichos e obstáculos) e uma pasta por pista |
| `corrida/` | `Corrida` (largada, tempos, vácuo, encontrões, posições), `Fantasma` e `modos/` |
| `oficina/` | Preços, peças e cores |
| `visual/`, `som/`, `sons/`, `interface/` | Câmera, luz, marcas; canais de som e arquivos; painel e menus |
| `ferramentas/` (na raiz) | `gerar_sons.py`, `icone.gd`, `retratos.gd` (fotos do menu), `testar.sh` e `montar.sh` |

## Decisões

- **Física própria, sem `VehicleBody3D`:** quatro raios acham o chão e uma esfera acha as paredes. É previsível, igual para todos e fácil de ajustar em `tabua.tres`.
- **Aderência com limite:** dentro dele a curva não rouba velocidade. Passando dele, o carrinho escorrega e perde.
- **O corpo acompanha a direção com atraso,** o que resolve o toque sem mais botões. Q e E, ou o analógico direito, jogam o peso antes da curva.
- **O carrinho nunca vira para cima da ladeira:** o ângulo com a pista para em cerca de 70 graus.
- **Renderizador Compatibility nos dois sistemas:** mais amplo em celulares, e o PC mostra o mesmo visual.
- **Rolimã ou piloto novo:** entra no catálogo, ganha um `.tres` ou os ajustes, um `_montar_<nome>()` em `VisualCarrinho`, e depois rode `retratos.gd`.
- **Chuva:** é a mesma pista com menos aderência e poças. Tem recorde, fantasma e medalhas próprios (`ladeira_chuva`).
- **Desafio do dia:** a data do aparelho sorteia tudo, sem internet. Usa rolimã sem peças da oficina, para ser igual para todos.
- **Copa em andamento** vive só na memória: sair para o menu desiste dela.
- **Pista nova:** herda de `Pista`, descreve o traçado em `_descrever()`, enfeita em `_enfeitar()` e entra em `CatalogoPistas` e em `Ambiente.TEMAS`. `_lote()`, `_beira()`, `_altura_mato()` e `_cor_do_mato()` mudam a vizinhança e o terreno. `abrir_atalho()` liga dois metros da rua, abre as muretas e põe o arco laranja.
- **Modo novo:** herda de `Modo`. Pista e carrinho não sabem em que modo estão.
- **Bots:** mesma física. No fácil usam peças originais, no médio o nível médio das suas peças, e no difícil um nível acima. Erram por sorteio: viram torto, esquecem o freio ou freiam à toa.
- **Bichos dependem só do relógio da corrida,** para serem iguais para todos.
- **Fantasma:** é um `Carrinho` movido por fotos (`foto()` e `aplicar_foto()`), que também servem para um jogador remoto.
- **Multiplayer:** ainda não existe. `Carrinho.simular()` só recebe `Comando`, e `Corrida` decide tudo, para depois rodar no host.
- **O "ã" na pasta não atrapalha** a exportação para Android.
- **Pacote Android:** `br.com.addes.rolimadownhill`. Não pode mudar depois de publicado.

## Publicar

1. Suba `config/version` em `project.godot` e escreva `NOVIDADES.md`. O `version code` vem do número: 0.2.0 vira 200.
2. Envie para `main`. O GitHub Actions testa, monta e assina com os Secrets `ANDROID_CHAVE_BASE64` e `ANDROID_SENHA`. O resultado fica em *Artifacts*, para experimentar.
3. **Depois que o Rafael aprovar**, envie a tag da versão (`git tag v0.2.0` e `git push origin v0.2.0`), e o GitHub publica a Release. Também dá para rodar *Actions > Montar e publicar > Run workflow* com *publicar* marcado.
4. Só na primeira vez: cadastre o jogo em `loja/apps.json`, no repositório do launcher.

Guarde uma cópia da chave e da senha fora do GitHub, porque os Secrets não podem ser baixados.

## Próximas versões

1. Ajustes que o Rafael pedir depois de jogar a 0.2.0, e o que aparecer no teste em celular real.
2. Multiplayer por Wi-Fi e Radmin.
