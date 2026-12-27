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
teste mapa mapa & pids+=($!)
teste jogo jogo --auto & pids+=($!)
teste toque toque --toque --modo=tempo & pids+=($!)
teste atalhos descida 0.95 --atalhos & pids+=($!)
for d in facil medio dificil; do teste "$d" bots "$d" & pids+=($!); done
for p in "${pids[@]}"; do wait "$p" || ok=1; done
for n in mapa jogo toque atalhos facil medio dificil; do
  echo "== $n"; grep -aE "^ok   |FALHA|PERTO|RESULTADO|ousadia" "$n.txt" || true
  grep -q "RESULTADO falhas=0\|RESULTADO falhas= 0" "$n.txt" || ok=1
  if grep -a -A3 "SCRIPT ERROR" "$n.txt"; then ok=1; fi
done
exit $ok
