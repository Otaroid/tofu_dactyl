"""Find every switch hole in a switch-plate STL and write its pose as OpenSCAD data.

Usage: python3 key_poses.py <plate.stl> <projection.svg> <out.scad>
The SVG is `projection() import(plate)` exported by OpenSCAD: its inner loops are the holes.
For each hole, the mesh vertices whose XY falls inside the hole's projected outline (grown 1.5 mm)
are the hole's wall corners. Their mean is the hole centre, the direction of least spread is the
plate normal, and the longest top edge sets the in-plane rotation. Plain Python, no dependencies.
"""
import itertools, math, re, struct, sys

def load_stl(p):
    d = open(p, 'rb').read()
    if d[:5] == b'solid' and b'facet' in d[:300]:
        vs = [tuple(map(float, m)) for m in re.findall(rb'vertex\s+(\S+)\s+(\S+)\s+(\S+)', d)]
    else:
        n = struct.unpack('<I', d[80:84])[0]
        vs = [struct.unpack('<3f', d[84 + 50*i + 12 + 12*k: 84 + 50*i + 24 + 12*k]) for i in range(n) for k in range(3)]
    return sorted(set((round(x, 4), round(y, 4), round(z, 4)) for x, y, z in vs))

def loops(svg):
    out = []
    for sub in re.findall(r'M[^Mz]*z?', open(svg).read()):
        pts = [(float(a), -float(b)) for a, b in re.findall(r'(-?[\d.]+),(-?[\d.]+)', sub)]
        if pts: out.append(pts)
    return out

def inside(pt, poly):
    x, y = pt; c = False
    for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]):
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1: c = not c
    return c

def grow(poly, d):  # push each vertex away from the centroid (fine for small convex holes)
    cx = sum(p[0] for p in poly) / len(poly); cy = sum(p[1] for p in poly) / len(poly)
    return [(cx + (x - cx) * (1 + d / max(1e-9, math.hypot(x - cx, y - cy))), cy + (y - cy) * (1 + d / max(1e-9, math.hypot(x - cx, y - cy)))) for x, y in poly]

def sub(a, b): return [a[i] - b[i] for i in range(3)]
def dot(a, b): return sum(a[i] * b[i] for i in range(3))
def cross(a, b): return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]
def norm(a): l = math.sqrt(dot(a, a)); return [c / l for c in a]

def smallest_axis(pts, c):
    # covariance + power iteration on (trace*I - C) gives the least-spread direction
    C = [[sum((p[i]-c[i])*(p[j]-c[j]) for p in pts) for j in range(3)] for i in range(3)]
    t = C[0][0] + C[1][1] + C[2][2]
    M = [[(t if i == j else 0) - C[i][j] for j in range(3)] for i in range(3)]
    v = [0.1, 0.2, 1.0]
    for _ in range(200): v = norm([dot(M[i], v) for i in range(3)])
    return v

def main(stl, svg, out):
    V = load_stl(stl)
    keys, enc = [], None
    for poly in loops(svg):
        xs = [p[0] for p in poly]; ys = [p[1] for p in poly]
        w, h = max(xs) - min(xs), max(ys) - min(ys)
        if w > 60 or w < 3: continue                       # outline, screw holes
        if len(poly) > 20:                                  # round: the encoder shaft hole
            enc = poly; continue                            # solved after the keys (needs their normals)
        if w > 25: continue                                 # display window
        g = grow(poly, 1.5); pts = [v for v in V if inside(v[:2], g)]
        c = [sum(p[i] for p in pts) / len(pts) for i in range(3)]
        n = smallest_axis(pts, c); n = n if n[2] > 0 else [-x for x in n]
        # Top rim: among the vertices near the hole, the four that form a 13.8 mm square (choc cutout)
        # and sit highest along the rough normal. Its plane gives the normal, its middle the centre.
        cand = sorted((p for p in pts if dot(sub(p, c), sub(p, c)) < 160), key=lambda p: -dot(p, n))[:30]
        squares = []
        for q in itertools.combinations(cand, 4):
            d = sorted(math.dist(a, b) for a, b in itertools.combinations(q, 2))
            planar = abs(dot(sub(q[3], q[0]), norm(cross(sub(q[1], q[0]), sub(q[2], q[0]))))) < 0.05
            if planar and all(abs(x - 13.8) < 0.12 for x in d[:4]) and all(abs(x - 19.52) < 0.12 for x in d[4:]):
                squares.append((sum(dot(p, n) for p in q) / 4, q))
        squares.sort(key=lambda t: -t[0])
        best = squares[0]
        # A choc hole is a 13.8 square top rim with the 1.3 mm clip ledge under it, whose lower edge is
        # another planar 13.8 square. If the highest planar square has no partner 1.3 below, the top
        # rim isn't flat (the plate curves there, T3) and that square is the ledge's lower edge: lift 1.3.
        lift = 0 if any(abs(best[0] - h - 1.3) < 0.15 for h, _ in squares) else 1.3
        q = best[1]
        a0 = max(q, key=lambda p: math.dist(p, q[0]))           # corner opposite q[0]
        b0, b1 = [p for p in q[1:] if p is not a0]
        n2 = norm(cross(sub(a0, q[0]), sub(b1, b0)))
        n = n2 if n2[2] > 0 else [-v for v in n2]
        c = [sum(p[i] for p in q) / 4 + lift * n[i] for i in range(3)]   # hole centre on the plate's TOP face
        edges = [norm(sub(b0, q[0])), norm(sub(b1, q[0]))]
        x = max(edges, key=lambda e: abs(e[0])); x = x if x[0] > 0 else [-v for v in x]
        flat = max(abs(dot(sub(p, c), n)) for p in q)
        keys.append((c, n, x, flat, math.dist(q[0], a0), lift))
    keys.sort(key=lambda k: (round(k[0][0] / 19), -k[0][1]))
    # Encoder hole: its wall vertices lie on two rim circles (top and bottom face). Split them by
    # height along the nearest key's normal; the axis runs from the lower ring's centre to the upper's.
    pts = list(set(v for v in V if inside(v[:2], grow(enc, 1.0))))
    c = [sum(p[i] for p in pts) / len(pts) for i in range(3)]
    pts = list(set(v for v in V if math.dist(v, c) < 5.5))   # the whole hole wall (Ø7 x ~4.3)
    c = [sum(p[i] for p in pts) / len(pts) for i in range(3)]
    n0 = min(keys, key=lambda k: dot(sub(k[0], c), sub(k[0], c)))[1]
    lo = [p for p in pts if dot(sub(p, c), n0) < 0]; hi = [p for p in pts if dot(sub(p, c), n0) >= 0]
    clo = [sum(p[i] for p in lo) / len(lo) for i in range(3)]; chi = [sum(p[i] for p in hi) / len(hi) for i in range(3)]
    enc = ([(clo[i] + chi[i]) / 2 for i in range(3)], norm(sub(chi, clo)), math.dist(clo, chi))
    with open(out, 'w') as f:
        f.write('// Generated by tools/key_poses.py from %s. Do not edit.\n' % stl.split('/')[-1])
        f.write('// Each entry: [hole centre on the plate TOP face, plate normal (up), in-plane X axis], left assembly frame.\n')
        f.write('key_poses = [\n')
        for c, n, x, cnt, diag, lift in keys:
            f.write('  [[%.3f, %.3f, %.3f], [%.4f, %.4f, %.4f], [%.4f, %.4f, %.4f]],  // rim out-of-plane %.3f, diagonal %.2f%s\n' % (*c, *n, *x, cnt, diag, ' (top rim not flat: ledge + 1.3)' if lift else ''))
        f.write('];\n')
        f.write('encoder_pose = [[%.3f, %.3f, %.3f], [%.4f, %.4f, %.4f]];  // hole mid-point, axis (up); hole length %.2f\n' % (*enc[0], *enc[1], enc[2]))
    print(len(keys), 'keys; encoder', [round(v, 2) for v in enc[0]])

if __name__ == '__main__':
    main(*sys.argv[1:4])
