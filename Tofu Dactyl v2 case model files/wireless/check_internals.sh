#!/bin/sh
# Fit checks for the fully modelled left half (tofu_internals.scad) and the printed-part checks
# (tofu_wireless.scad). Each check is an intersection that must be EMPTY; an overlap prints its
# bounding box so you can find it. Run from this folder: sh check_internals.sh [name-filter]
cd "$(dirname "$0")"
TMP=$(mktemp -d)
fail=0
run() {  # file part
    out=$(openscad -o "$TMP/c.stl" -D "part=\"$2\"" "$1" 2>&1)
    if echo "$out" | grep -q "top level object is empty"; then echo "ok    $2"
    elif echo "$out" | grep -q "^ERROR"; then echo "ERROR $2: $(echo "$out" | grep '^ERROR' | head -1)"; fail=1
    else
        bb=$(python3 -I - "$TMP/c.stl" <<'PY'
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
        case "$bb" in TOUCH*) echo "touch $2 (no real overlap): ${bb#TOUCH }";; *) echo "HIT   $2: ${bb#HIT }"; fail=1;; esac
    fi
}
# a typo'd or undefined variable silently moves a part to the origin: treat any warning as a failure
w=$(openscad -o "$TMP/a.stl" -D 'part="all"' tofu_internals.scad 2>&1 | grep -i "warning" | sort -u)
[ -n "$w" ] && { echo "WARN  tofu_internals.scad:"; echo "$w"; fail=1; }
for p in $(grep -o 'part == "check_[a-z_]*"' tofu_wireless.scad | cut -d'"' -f2); do
    case "$p" in *$1*) run tofu_wireless.scad "$p";; esac; done
for p in $(grep -o 'part == "check_[a-z_]*"' tofu_internals.scad | cut -d'"' -f2); do
    case "$p" in *$1*) run tofu_internals.scad "$p";; esac; done
rm -rf "$TMP"
[ $fail = 0 ] && echo "ALL FITS CLEAR" || echo "SOME CHECKS HIT"
