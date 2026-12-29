#!/usr/bin/env bash
# Executar em Linux, pelo diretório raiz do projeto.
set -eu
workdir="$(mktemp -d)"
export HOME="$workdir"
export XDG_DATA_HOME="$HOME/data" XDG_CONFIG_HOME="$HOME/conf" XDG_CACHE_HOME="$HOME/cache"
trap 'rm -rf -- "$workdir"' EXIT
godot --headless --import
for name in homologation cinema_motion perspective rear_art checkpoint_recovery runtime_maps visual_layout rc2 general_art integrated_smoke pilot_smoke options smoke resume tutorial_smoke beta210_smoke exploration214_smoke learning_smoke; do
 timeout 60 godot --headless --script "tests/$name.gd" >"$HOME/check.log" 2>&1 || { cat "$HOME/check.log"; exit 1; }
 cat "$HOME/check.log"
 if grep -Eq 'SCRIPT ERROR|^ERROR|leaked at exit' "$HOME/check.log"; then exit 1; fi
done
for name in beta mobile exploration214 water213 beta2 tutorial terrain hotfix resgate; do
 python3 "tests/validate_$name.py"
done
