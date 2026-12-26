#!/bin/sh
# Fit checks for the fully modelled left half (tofu_internals.scad) and the printed-part checks
# (tofu_wireless.scad). Each check is an intersection that must be EMPTY; an overlap prints its
# bounding box so you can find it. Run from this folder: sh check_internals.sh [name-filter]
# The internals are checked for both halves: bought parts are not mirrored, so the halves differ.
cd "$(dirname "$0")"
TMP=$(mktemp -d)
run() {  # file part half
    set -- "$1" "$2" "$3" "$TMP/$2-$3.stl"; name="$3 $2"
    out=$(openscad -o "$4" -D "part=\"$2\"" -D "half=\"$3\"" "$1" 2>&1)
    if echo "$out" | grep -q "top level object is empty"; then echo "ok    $name"
    elif echo "$out" | grep -q -E "^(ERROR|WARNING)"; then echo "ERROR $name: $(echo "$out" | grep -E '^(ERROR|WARNING)' | head -1)"
    else
        bb=$(python3 -I - "$4" <<'PY'
import sys, struct, re
d = open(sys.argv[1], 'rb').read()
if d[:5] == b'solid':
    v = [tuple(map(float, m)) for m in re.findall(rb'vertex\s+(\S+)\s+(\S+)\s+(\S+)', d)]
else:
    n = struct.unpack('<I', d[80:84])[0]
    v = [struct.unpack('<3f', d[84+50*i+12+12*k:84+50*i+24+12*k]) for i in range(n) for k in range(3)]
lo = [min(p[i] for p in v) for i in range(3)]; hi = [max(p[i] for p in v) for i in range(3)]
sz = [hi[i]-lo[i] for i in range(3)]
vol = abs(sum(a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])
              for a, b, c in zip(v[0::3], v[1::3], v[2::3]))) / 6
# under 1 mm3 in all is faces meeting or rounding in the imported meshes, not a real overlap
print(('TOUCH ' if vol < 1.0 else 'HIT ') + '%.2f mm3, bbox x %.1f..%.1f  y %.1f..%.1f  z %.1f..%.1f' % (vol, lo[0], hi[0], lo[1], hi[1], lo[2], hi[2]))
PY
)
        case "$bb" in TOUCH*) echo "touch $name (no real overlap): ${bb#TOUCH }";; *) echo "HIT   $name: ${bb#HIT }";; esac
    fi
}
# (a warning counts as a failure: an undefined variable silently moves a part to the origin)
parts() { grep -o 'part == "check_[a-z_]*"' "$1" | cut -d'"' -f2 | grep -- "$2"; }
N=0
job() { run "$@" > "$TMP/$N.txt" 2>&1 & N=$((N + 1)); [ $((N % 8)) = 0 ] && wait; }   # 8 at a time
for p in $(parts tofu_wireless.scad "$1"); do job tofu_wireless.scad "$p" both; done
for h in left right; do for p in $(parts tofu_internals.scad "$1"); do job tofu_internals.scad "$p" $h; done; done
wait
i=0; while [ $i -lt $N ]; do cat "$TMP/$i.txt"; i=$((i + 1)); done > "$TMP/all"
cat "$TMP/all"
good=$(grep -cE "^(ok|touch)" "$TMP/all")
[ "$N" -gt 0 ] && [ "$good" = "$N" ] && r=0 || r=1
rm -rf "$TMP"
[ $r = 0 ] && echo "ALL FITS CLEAR ($N checks)" || echo "SOME CHECKS HIT ($good of $N clear)"
exit $r
