#!/bin/sh
# Renders of the fully modelled left half (plus the right half's floor) (tofu_internals.scad) into ../../doc images/.
# Run from anywhere: sh render_internals.sh
cd "$(dirname "$0")"
OUT="../../doc images"
r() { openscad -o "$OUT/$1" -D "part=\"$2\"" $3 --imgsize=1600,1100 --colorscheme=Tomorrow --projection=${4:-p} tofu_internals.scad 2>&1 | grep -E "^(ERROR|WARNING)"; }
r w_full_assembly.png all       "--camera=215,-300,200,292,-100,12"
r w_inside_iso.png    inside    "--camera=215,-270,170,292,-95,8"
r w_inside_top.png    inside    "--camera=292,-95,300,292,-95,0 --viewall" o
r w_floor_iso.png     floor     "--camera=245,-190,120,305,-65,6"
r w_floor_back.png    floor     "--camera=290,-125,75,330,-50,8"
r w_inside_section.png section  "--render --camera=500,-95,15,269.5,-95,15" o
openscad -o "$OUT/w_floor_right.png" -D 'part="floor"' -D 'half="right"' --camera=944,-190,120,884,-65,6 --imgsize=1600,1100 --colorscheme=Tomorrow tofu_internals.scad 2>&1 | grep -E "^(ERROR|WARNING)"
openscad -o "$OUT/w_wireless_layout_left.png" -D 'part="layout"' --camera=292,-330,430,292,-127,0 --imgsize=1000,1040 --colorscheme=Tomorrow tofu_internals.scad 2>&1 | grep -E "^(ERROR|WARNING)"
echo done
