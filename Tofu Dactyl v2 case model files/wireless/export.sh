#!/bin/sh
# Export the wireless remix STLs next to the originals, in ../stl-models-wireless/.
# Needs OpenSCAD (any recent version). Run from this folder: sh export.sh
set -e
cd "$(dirname "$0")"
OUT=../stl-models-wireless
mkdir -p "$OUT"
x() { f="$1"; shift; echo "-> $OUT/$f"; openscad -q --export-format binstl -o "$OUT/$f" "$@" tofu_wireless.scad; }
for s in Left Right; do
  side=$(echo "$s" | tr 'LR' 'lr')
  x "${s}_mcu and power switch holder.stl" -D "part=\"holder\"" -D "side=\"$side\""
  x "${s}_Switch plate, with encoder, nice!view.stl" -D "part=\"plate\"" -D "side=\"$side\"" -D "encoder=true"
  x "${s}_Switch plate, no encoder, nice!view.stl" -D "part=\"plate\"" -D "side=\"$side\"" -D "encoder=false"
  x "${s}_Bottom plate, 2mm thick, with no palmrest, battery.stl" -D "part=\"bottom\"" -D "side=\"$side\"" -D "palmrest=\"none\""
  x "${s}_Bottom plate, 2mm thick, with 6.5cm palmrest, battery.stl" -D "part=\"bottom\"" -D "side=\"$side\"" -D "palmrest=\"6.5\""
  x "${s}_Bottom plate, 2mm thick, with 8.0cm palmrest, battery.stl" -D "part=\"bottom\"" -D "side=\"$side\"" -D "palmrest=\"8.0\""
done
