"""Showcase: Celestial Seraph Dragon, a high-detail voxel hero model.

Builds a voxel grid with numpy (1 voxel = 1 unit), meshes only the outside
faces, and renders it in Cycles with glow, a reflective floor and depth of field.

  python3 assets/blender/showcase/celestial_dragon.py [--out DIR] [--size 900] [--samples 48] [--view q|side|front]
  blender -b -P assets/blender/showcase/celestial_dragon.py -- [same options]

Grid axes: x right, y up, z back (the face looks at -z, like Roblox).
"""
import argparse
import math
import os
import sys

import bpy  # noqa: F401  (pip bpy needs this first)
import numpy as np

A = argparse.ArgumentParser()
A.add_argument("--out", default=os.path.join(os.path.dirname(__file__), "..", "..", "..", "build", "blender"))
A.add_argument("--size", type=int, default=900)
A.add_argument("--samples", type=int, default=48)
A.add_argument("--view", default="q")
A.add_argument("--views", default=None, help="comma-separated views: q,front,back,left,right,top,bottom")
A.add_argument("--bg", default="dark")
A.add_argument("--fbx", action="store_true")
a = A.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:])

# ---------- palette: (rgb, glow strength) ----------
PAL = [None,
    ((238, 238, 246), 0),   # 1 pearl
    ((212, 216, 234), 0),   # 2 pearl shade
    ((176, 206, 246), 0),   # 3 pale sky
    ((120, 156, 222), 0),   # 4 deep sky
    ((255, 198, 72), 0),    # 5 gold
    ((196, 132, 38), 0),    # 6 gold dark
    ((255, 232, 150), 0),   # 7 gold light
    ((255, 252, 236), 5),   # 8 glow white
    ((255, 210, 100), 5),   # 9 glow gold
    ((150, 228, 255), 5),   # 10 glow cyan
    ((34, 28, 58), 0),      # 11 ink
    ((130, 245, 255), 9),   # 12 eye glow
    ((206, 192, 246), 0),   # 13 lavender
    ((96, 66, 128), 0),     # 14 mouth
    ((255, 240, 200), 2.5), # 15 soft feather glow
]
X, Y, Z = 200, 176, 200
OX, OZ = 100, 100
col = np.zeros((X, Y, Z), np.uint8)
gx, gy, gz = np.meshgrid(np.arange(X, dtype=np.float32) - OX, np.arange(Y, dtype=np.float32),
                         np.arange(Z, dtype=np.float32) - OZ, indexing="ij")
rng = np.random.default_rng(7)


def sub(lo, hi):
    i0, i1 = max(0, int(lo[0] + OX) - 1), min(X, int(hi[0] + OX) + 2)
    j0, j1 = max(0, int(lo[1]) - 1), min(Y, int(hi[1]) + 2)
    k0, k1 = max(0, int(lo[2] + OZ) - 1), min(Z, int(hi[2] + OZ) + 2)
    if i0 >= i1 or j0 >= j1 or k0 >= k1:
        return None
    return (slice(i0, i1), slice(j0, j1), slice(k0, k1))


def paint(s, mask, c):
    if s is None:
        return
    view = col[s]
    vals = c(gx[s], gy[s], gz[s]) if callable(c) else np.full(view.shape, c, np.uint8)
    view[mask] = vals[mask]


def ellipsoid(c, r, colr, shell=None, keep=None):
    s = sub((c[0] - r[0], c[1] - r[1], c[2] - r[2]), (c[0] + r[0], c[1] + r[1], c[2] + r[2]))
    if s is None:
        return
    d = ((gx[s] - c[0]) / r[0]) ** 2 + ((gy[s] - c[1]) / r[1]) ** 2 + ((gz[s] - c[2]) / r[2]) ** 2
    m = d <= 1
    if shell:
        m &= d >= shell
    if keep is not None:
        m &= keep(gx[s], gy[s], gz[s])
    paint(s, m, colr)


def capsule(p0, p1, r0, r1, colr):
    p0, p1 = np.array(p0, np.float32), np.array(p1, np.float32)
    rm = max(r0, r1)
    s = sub(np.minimum(p0, p1) - rm, np.maximum(p0, p1) + rm)
    if s is None:
        return
    d = p1 - p0
    L2 = float(d @ d) or 1e-6
    px, py, pz = gx[s] - p0[0], gy[s] - p0[1], gz[s] - p0[2]
    t = np.clip((px * d[0] + py * d[1] + pz * d[2]) / L2, 0, 1)
    qx, qy, qz = px - t * d[0], py - t * d[1], pz - t * d[2]
    m = qx * qx + qy * qy + qz * qz <= (r0 + (r1 - r0) * t) ** 2
    paint(s, m, colr)


def chain(points, radii, colr):
    for i in range(len(points) - 1):
        capsule(points[i], points[i + 1], radii[i], radii[i + 1], colr)


def hashn(x, y, z):
    h = np.sin(x * 12.9898 + y * 78.233 + z * 37.719) * 43758.5453
    return h - np.floor(h)


# ---------- colour functions ----------
def body_col(cy):
    def f(x, y, z):
        n = hashn(x, y, z)
        out = np.where(n < 0.72, 1, 2).astype(np.uint8)
        stripe = ((np.floor(z / 3) + np.floor(y / 3)) % 4 == 0) & (y > cy + 4)
        out[stripe] = 2
        out[y < cy - 9] = 3          # pale sky belly
        out[(y < cy - 9) & (n < 0.25)] = 13
        return out
    return f


def gold_col(x, y, z):
    n = hashn(x, y, z)
    return np.select([n < 0.18, n > 0.85], [6, 7], 5).astype(np.uint8)


def flame_col(frac):
    def f(x, y, z):
        n = hashn(x, y, z)
        base = 9 if frac < 0.45 else 10 if frac < 0.8 else 8
        out = np.full(x.shape, base, np.uint8)
        out[n < 0.18] = 5 if frac < 0.45 else 15
        return out
    return f


# ---------- body ----------
ellipsoid((0, 66, 6), (22, 20, 37), body_col(66))                 # v2 larger stepped torso
ellipsoid((0, 70, -24), (21, 24, 20), body_col(70))                # v2 chest
ellipsoid((0, 63, 34), (20, 18, 19), body_col(63))                 # hips

# neck: a curve up and forward
neck = [(0, 76, -30), (0, 88, -42), (0, 102, -52), (0, 116, -55), (0, 128, -48)]
chain(neck, [16, 14, 13, 12, 11], body_col(80))
# head
ellipsoid((0, 124, -58), (15, 14, 16), body_col(112))
ellipsoid((0, 118, -76), (12, 9, 16), body_col(108))            # snout
ellipsoid((0, 113.5, -78), (8.5, 3.8, 13), 2)                      # jaw
capsule((-8.5, 114, -88), (8.5, 114, -88), 1.0, 1.0, 14)       # mouth line front
for sx in (-1, 1):
    capsule((sx * 8.5, 114, -88), (sx * 10, 114, -70), 1.0, 1.0, 14)
    for zz in (-86, -81, -76):                                     # teeth
        capsule((sx * 7.5, 113, zz), (sx * 7.5, 111.5, zz), 0.8, 0.4, 1)
    capsule((sx * 6.5, 115, -88.5), (sx * 6.5, 111.5, -89), 1.0, 0.5, 1)  # fangs
    capsule((sx * 4, 128.0, -88.5), (sx * 4, 128.0, -88.6), 0.8, 0.8, 11)    # nostrils
    # glowing eye slits and gold brows on the enlarged head
    capsule((sx * 10.5, 129.5, -66), (sx * 13.5, 131, -58), 1.4, 1.1, 12)
    capsule((sx * 9.5, 132.5, -68), (sx * 15.5, 134.5, -57), 2.0, 1.5, gold_col)
    capsule((sx * 11, 122, -58), (sx * 19, 126, -47), 2.0, 0.7, gold_col)
    capsule((sx * 10, 119, -57), (sx * 18, 118, -47), 1.5, 0.5, 7)
    # long blocky horns with glowing tips
    chain([(sx * 7, 136, -58), (sx * 11, 145, -50), (sx * 15, 153, -37), (sx * 16, 155, -24)], [4, 3, 2, 0.9], gold_col)
    capsule((sx * 16, 155, -24), (sx * 16.5, 155.5, -18), 1.0, 0.5, 9)
    chain([(sx * 10, 132, -52), (sx * 16, 137, -43), (sx * 21, 138, -32)], [2.0, 1.3, 0.6], 7)
    # stepped whiskers
    pts = [(sx * 8, 119, -88)]
    for k in range(1, 9):
        pts.append((sx * (8 + k * 3.2), 119 - k * 1.0 + (k > 5) * (k - 5) * 2.5, -88 + k * 1.7))
    chain(pts, [0.8] * len(pts), 9)
# nose gem
ellipsoid((0, 129, -88), (1.8, 1.8, 1.8), 10)

# glowing light mane down the neck and back (the "fire" of the reference, as light)
neck_pts = [np.array(p, np.float32) for p in [(0, 124, -56), (0, 114, -48), (0, 102, -42), (0, 90, -34), (0, 82, -22), (0, 84, -8), (0, 84, 6)]]
for k in range(420):
    t = rng.random() * (len(neck_pts) - 1)
    i = int(t)
    p = neck_pts[i] + (neck_pts[i + 1] - neck_pts[i]) * (t - i)
    p = p + np.array([rng.normal(0, 3.0), 0, rng.normal(0, 1.5)], np.float32)
    d = np.array([rng.normal(0, 0.25), 1.0, 0.55 + rng.random() * 0.6], np.float32)
    d /= np.linalg.norm(d)
    L = (8 + rng.random() * 16) * (1.15 - t / (len(neck_pts) - 1) * 0.5)
    steps = int(L / 1.5)
    for st in range(steps):
        f = st / max(1, steps - 1)
        q = p + d * st * 1.5 + np.array([math.sin(st * 0.7 + k) * 0.8, 0, 0], np.float32)
        r = 2.4 * (1 - f) + 0.6
        ellipsoid(tuple(q), (r, r, r), flame_col(f))

# back crystals between the wings
for i, (y, z, h) in enumerate(((86, 10, 9), (85, 20, 8), (83, 30, 7), (80, 40, 6), (76, 50, 5))):
    capsule((0, y - 2, z), (0, y + h, z + 2), 2.4, 0.5, 10)

# chest armour: gold shell with a glowing gem, like the bone armour in the reference
ellipsoid((0, 70, -24), (19.5, 23, 19), gold_col, shell=0.80, keep=lambda x, y, z: (z < -30) & (np.abs(x) < 14) & (y < 84) & (y > 52))
ellipsoid((0, 74, -42.5), (4, 5, 2.5), 10)
ellipsoid((0, 74, -43.5), (2, 2.6, 1.5), 8)
for sx in (-1, 1):
    # shoulder plates with spikes
    ellipsoid((sx * 16, 74, -20), (8, 7, 10), gold_col, shell=0.55, keep=lambda x, y, z: y > 72)
    for k in range(3):
        capsule((sx * (17 + k), 79, -26 + k * 6), (sx * (22 + k * 2), 86 - k, -28 + k * 6), 1.6, 0.4, 7)

# legs: thigh, shin, gold paw with claws, and light wisps around the paws
LEGS = [(-12, -22, True), (12, -22, True), (-13, 34, False), (13, 34, False)]
for lx, lz, front in LEGS:
    sx = 1 if lx > 0 else -1
    knee = (lx + sx * 2, 34, lz + (-4 if front else 6))
    capsule((lx, 62, lz), knee, 8.5, 6, body_col(48))
    capsule(knee, (lx + sx * 1, 9, lz - 2), 5.5, 4.2, body_col(20))
    capsule((lx + sx * 1, 30, lz - 2), (lx + sx * 1, 24, lz - 2), 6.2, 6.0, gold_col)   # gold bracer
    ellipsoid((lx + sx * 1, 5, lz - 4), (6, 4.5, 7.5), gold_col)                     # paw
    for cx in (-3.5, 0, 3.5):
        capsule((lx + sx + cx, 3, lz - 10), (lx + sx + cx, 1, lz - 13), 1.3, 0.6, 1)
    for k in range(40):                                                              # light wisps
        q = (lx + sx + rng.normal(0, 4.5), 3 + rng.random() * 9, lz - 4 + rng.normal(0, 5))
        r = 1.0 + rng.random() * 1.6
        ellipsoid(q, (r, r, r), [8, 9, 10, 15][k % 4])

# tail: long curve that sweeps to the side, ending in a fan of light feathers
tail = [(0, 64, 44), (2, 56, 58), (6, 48, 70), (12, 44, 82), (20, 44, 90), (30, 48, 94), (40, 54, 94)]
chain(tail, [11, 9.5, 8, 6.5, 5, 3.8, 2.6], body_col(50))
for i in range(1, len(tail) - 1):
    p = tail[i]
    capsule((p[0], p[1] + 4, p[2]), (p[0], p[1] + 9 - i * 0.6, p[2] + 2), 1.8, 0.4, 10)
for k in range(9):
    ang = math.radians(-50 + k * 14)
    tip = (40 + math.cos(ang) * 16, 54 + math.sin(ang) * 16, 94 + rng.normal(0, 2))
    capsule((40, 54, 94), tip, 2.2, 0.8, 15 if k % 2 else 8)

# wings: angelic, layered feathers, gold arm bone
for sx in (-1, 1):
    S = np.array([sx * 15, 84, -6], np.float32)
    D1 = np.array([sx * 0.8, 0.62, 0.06], np.float32); D1 /= np.linalg.norm(D1)
    span = 78
    bone = [S + D1 * u for u in (0, 26, 52, 78)]
    chain([tuple(b) for b in bone], [4.2, 3.4, 2.4, 1.4], gold_col)
    for row, (scale, colr, tipc, offs) in enumerate(((1.0, 1, 9, 0.0), (0.62, 13, 7, 1.8), (0.34, 3, 5, 3.4))):
        n = 22 - row * 4
        for k in range(n):
            u = span * (k + 0.5) / n
            base = S + D1 * u + np.array([0, -1.5, 0], np.float32) + np.array([0, 0, -offs], np.float32)
            fan = u / span
            D2 = np.array([sx * (0.12 + 0.95 * fan ** 2), -1.0 + 1.1 * fan ** 1.6, 0.42], np.float32)
            D2 /= np.linalg.norm(D2)
            length = (26 + 26 * math.sin(math.pi * min(1, fan * 0.95 + 0.1))) * scale
            tipp = base + D2 * length
            mid = base + D2 * length * 0.78
            capsule(tuple(base), tuple(mid), 2.6, 1.9, colr)
            capsule(tuple(mid), tuple(tipp), 1.9, 0.7, tipc if row == 0 else colr)
            if row == 0 and k % 2 == 0:
                capsule(tuple(base + D2 * 3), tuple(mid), 0.6, 0.6, 15)   # glowing quill line

# halo behind the head, with short rays
H = np.array([0, 128, -40], np.float32)
R = 17
for k in range(72):
    t = 2 * math.pi * k / 72
    p = H + np.array([math.cos(t) * R, math.sin(t) * R, math.sin(t) * 3], np.float32)
    ellipsoid(tuple(p), (1.8, 1.8, 1.8), 9)
    if k % 6 == 0:
        q = H + np.array([math.cos(t) * (R + 6), math.sin(t) * (R + 6), math.sin(t) * 3.6], np.float32)
        capsule(tuple(p), tuple(q), 1.0, 0.3, 8)

# sparkles in the air
for k in range(70):
    q = (rng.normal(0, 45), 20 + rng.random() * 140, rng.normal(0, 45))
    if abs(q[0]) < 24 and abs(q[2]) < 40 and q[1] < 95:
        continue
    r = 0.6 + rng.random() * 0.8
    ellipsoid(q, (r, r, r), [8, 9, 10][k % 3])

# ---------- mesh: only faces that touch air ----------
filled = col > 0
print("voxels:", int(filled.sum()))
STEP = 0.1  # Blender units per voxel (the scene scale; FBX uses studs = voxel * STEP * 10)


def build_mesh(name, glow):
    vs, cs, fs = [], [], []
    is_glow = np.array([False] + [p[1] > 0 for p in PAL[1:]])
    want = filled & (is_glow[col] if glow else ~is_glow[col])
    nv = 0
    for axis in range(3):
        for sgn in (1, -1):
            nb = np.zeros_like(filled)
            src = [slice(None)] * 3
            dst = [slice(None)] * 3
            if sgn > 0:
                dst[axis] = slice(0, -1); src[axis] = slice(1, None)
            else:
                dst[axis] = slice(1, None); src[axis] = slice(0, -1)
            nb[tuple(dst)] = filled[tuple(src)]
            exp = want & ~nb
            idx = np.argwhere(exp).astype(np.float32)
            if len(idx) == 0:
                continue
            b, c = (axis + 1) % 3, (axis + 2) % 3
            eb = np.zeros(3, np.float32); eb[b] = 1
            ec = np.zeros(3, np.float32); ec[c] = 1
            base = idx.copy()
            if sgn > 0:
                base[:, axis] += 1
                quad = [base, base + eb, base + eb + ec, base + ec]
            else:
                quad = [base, base + ec, base + eb + ec, base + eb]
            q = np.stack(quad, axis=1)  # n,4,3
            vs.append(q.reshape(-1, 3))
            n = len(idx)
            fs.append(np.arange(nv, nv + n * 4, dtype=np.int32).reshape(n, 4))
            nv += n * 4
            cc = col[exp]
            shade = 1.0
            rgb = np.array([PAL[i][0] if i else (0, 0, 0) for i in range(len(PAL))], np.float32) / 255
            cs.append(np.repeat(rgb[cc] * shade, 4, axis=0))
    if not vs:
        return None
    V = np.concatenate(vs)
    # grid index -> Blender: x right, -z (grid) forward as +Y? keep handedness: (i, j, k) -> (i, -k, j)
    Bv = np.empty_like(V)
    Bv[:, 0] = (V[:, 0] - OX) * STEP
    Bv[:, 1] = -(V[:, 2] - OZ) * STEP
    Bv[:, 2] = V[:, 1] * STEP
    F = np.concatenate(fs)
    C = np.concatenate(cs)
    me = bpy.data.meshes.new(name)
    me.vertices.add(len(Bv))
    me.vertices.foreach_set("co", Bv.ravel())
    me.loops.add(len(F) * 4)
    me.loops.foreach_set("vertex_index", F.ravel())
    me.polygons.add(len(F))
    me.polygons.foreach_set("loop_start", np.arange(0, len(F) * 4, 4, dtype=np.int32))
    me.update()
    attr = me.color_attributes.new("Col", "BYTE_COLOR", "POINT")
    rgba = np.concatenate([C, np.ones((len(C), 1), np.float32)], axis=1)
    attr.data.foreach_set("color_srgb", rgba.ravel())
    me.validate()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    print(name, "faces:", len(F))
    return ob


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
body = build_mesh("Dragon", False)
glow = build_mesh("Dragon_Neon", True)


def material(name, emit):
    m = bpy.data.materials.new(name)
    if getattr(m, "node_tree", None) is None:
        m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    at = nt.nodes.new("ShaderNodeVertexColor")
    at.layer_name = "Col"
    nt.links.new(at.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.5
    if emit:
        nt.links.new(at.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = 6.0
    return m


body.data.materials.append(material("Pearl", False))
glow.data.materials.append(material("Light", True))

# floor: dark glossy, reflects the glow like the reference
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0))
floor = bpy.context.active_object
fm = bpy.data.materials.new("Floor")
if getattr(fm, "node_tree", None) is None:
    fm.use_nodes = True
fb = fm.node_tree.nodes.get("Principled BSDF")
fb.inputs["Base Color"].default_value = (0.035, 0.035, 0.09, 1)
fb.inputs["Roughness"].default_value = 0.22
floor.data.materials.append(fm)

world = bpy.data.worlds.new("Sky")
scene.world = world
if getattr(world, "node_tree", None) is None:
    world.use_nodes = True
bg = world.node_tree.nodes.get("Background")
bg.inputs["Color"].default_value = (0.045, 0.05, 0.12, 1)
bg.inputs["Strength"].default_value = 1.0


def light(kind, loc, rot, energy, color, size=4):
    d = bpy.data.lights.new(kind, kind)
    d.energy = energy
    d.color = color
    if kind == "AREA":
        d.size = size
    o = bpy.data.objects.new(kind, d)
    o.location = loc
    o.rotation_euler = rot
    scene.collection.objects.link(o)


light("SUN", (0, 0, 10), (math.radians(50), 0, math.radians(215)), 2.0, (1.0, 0.92, 0.78))
light("AREA", (-9, 10, 12), (math.radians(-55), math.radians(-30), 0), 1600, (0.55, 0.8, 1.0), 8)   # cool rim from behind
light("AREA", (8, -12, 6), (math.radians(70), 0, math.radians(35)), 500, (1.0, 0.85, 0.6), 6)       # warm fill

VIEWS = {
    "q": (-62, 54, 38),
    "front": (0, 58, 12),
    "back": (0, -62, 12),
    "left": (-62, 0, 12),
    "right": (62, 0, 12),
    "top": (0, 5, 78),
    "bottom": (0, 5, -42),
    "side": (-62, 0, 12),
}
cam_d = bpy.data.cameras.new("Cam")
cam_d.lens = 55
cam = bpy.data.objects.new("Cam", cam_d)
scene.collection.objects.link(cam)
scene.camera = cam
from mathutils import Vector  # noqa: E402
target = Vector((0, 1.5, 8.0))
cam.location = Vector(VIEWS[a.view])
cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
cam_d.dof.use_dof = True
cam_d.dof.focus_distance = (Vector((0, 5.8, 11.6)) - cam.location).length
cam_d.dof.aperture_fstop = 4.0

scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = a.samples
scene.cycles.use_denoising = True
scene.cycles.max_bounces = 4
scene.render.resolution_x = scene.render.resolution_y = a.size
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Medium High Contrast"
os.makedirs(a.out, exist_ok=True)
raw = os.path.join(a.out, "celestial_dragon_%s_raw.png" % a.view)
scene.render.filepath = raw
scene.render.image_settings.file_format = "PNG"
bpy.ops.render.render(write_still=True)
print("rendered", raw)

if a.fbx:
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    glow.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(a.out, "CelestialDragon.fbx"), use_selection=True,
                             object_types={"MESH"}, axis_forward="-Z", axis_up="Y", colors_type="SRGB")
