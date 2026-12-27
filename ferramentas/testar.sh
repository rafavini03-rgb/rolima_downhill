#!/usr/bin/env bash
# Roda os testes em um pacote exportado, porque a exportacao pode perder dados que o projeto mostra certo.
# Uso: testar.sh <godot>
set -euo pipefail
GODOT="$1"; cd "$(dirname "$0")/../rolimã--downhill"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
cp export_presets.cfg "$T/presets"
sed -i 's/exclude_filter="testes\/\*"/exclude_filter=""/' export_presets.cfg
"$GODOT" --headless --path . --export-pack Windows "$T/teste.pck" > "$T/pacote.txt" 2>&1 || { cat "$T/pacote.txt"; cp "$T/presets" export_presets.cfg; exit 1; }
cp "$T/presets" export_presets.cfg
cd "$T"; ok=0; pids=()
teste() { local n="$1" r="$2"; shift 2; mkdir -p "dados_$n"; timeout 180 "$GODOT" --headless --fixed-fps 60 --main-pack teste.pck --script "res://testes/$r.gd" -- "$@" --dados="$T/dados_$n" > "$n.txt" 2>&1; }
PISTAS="ladeira serra centro orla fazenda festa"
# Duas execucoes seguidas na mesma pasta: o que foi comprado precisa voltar
teste salvar salvar comprar || ok=1
teste salvar salvar conferir || ok=1
teste jogo jogo --auto & pids+=($!)
teste toque toque --toque --modo=tempo & pids+=($!)
todos="salvar jogo toque"
# Um bloco por vez, para nao faltar processador no GitHub
for d in facil medio dificil; do teste "$d" bots "$d" & pids+=($!); todos+=" $d"; done
for p in "${pids[@]}"; do wait "$p" || ok=1; done; pids=()
for p in $PISTAS; do
  teste "mapa_$p" mapa "$p" & pids+=($!)
  teste "atalhos_$p" descida 0.95 "$p" --atalhos & pids+=($!)
  teste "chuva_$p" descida 0.95 "$p" --chuva & pids+=($!)
  todos+=" mapa_$p atalhos_$p chuva_$p"
  if [ "$p" = orla ] || [ "$p" = centro ]; then for q in "${pids[@]}"; do wait "$q" || ok=1; done; pids=(); fi
done
for p in serra centro orla fazenda festa; do teste "bots_$p" bots medio "$p" & pids+=($!); todos+=" bots_$p"; done
for p in "${pids[@]}"; do wait "$p" || ok=1; done
for n in $todos; do
  echo "== $n"; grep -aE "^ok   |FALHA|PERTO|CRUZA|RESULTADO|ousadia" "$n.txt" || true
  grep -q "RESULTADO falhas=0\|RESULTADO falhas= 0" "$n.txt" || ok=1
  if grep -a -A3 "SCRIPT ERROR" "$n.txt"; then ok=1; fi
done
exit $ok
