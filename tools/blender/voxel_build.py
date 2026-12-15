"""Weather Eggs: build box/voxel models in Blender, render previews, export FBX.

Input is JSON (see .claude/skills/blender-voxel/SKILL.md):
  { "id": "Rain#3", "parts": [ {"n","s","p","r","c","neon"} ... ],
    "voxels": [ {"size":0.25, "origin":[x,y,z], "layers":[[row,...],...], "colors":{"#":[r,g,b]}} ] }
Coordinates are Roblox studs (+Y up, the face looks at -Z). Rotations are
degrees in CFrame.Angles order (Rx * Ry * Rz).

Run (Windows, Blender installed):
  blender -b -P tools/blender/voxel_build.py -- build/pets/Rain_3.json --render --fbx
Run (pip bpy, Linux/cloud):
  python3 tools/blender/voxel_build.py build/pets/Rain_3.json --render --fbx

Options:
  --out DIR         output folder (default build/blender)
  --render          write DIR/<name>.png (4 views: 3/4, front, side, back)
  --views a,b       pick views from: q (3/4), front, side, back, top
  --size N          pixels per view (default 512)
  --ref IMG         put this reference image beside the render (DIR/<name>-compare.png)
  --fbx             write DIR/<name>.fbx (1 Blender unit = 1 stud)
  --bevel F         edge round-off as a share of each box's smallest side (default 0.12, 0 = sharp)
  --single          join everything into one mesh (props). Default keeps moving parts apart.
  --palette FILE    shared palette (default assets/blender/palette.json); PNG written beside it
"""
import argparse
import json
import math
import os
import re
import sys

import bpy  # first: the pip build only provides bmesh after bpy loads
import bmesh
from mathutils import Matrix, Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
# Boxes with these names stay separate objects so code can move them
# (blink, walk, flap). Everything else joins into "Body".
MOVING = re.compile(r"^(Eye|EyeShine|Leg|Wing|Tail|Ear|Flipper|Fluke|Fin|Arm|Halo|Horn|Head)", re.I)
CELLS = 16  # palette grid: 16 x 16 colours
CELL_PX = 8


def args_in():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    a = argparse.ArgumentParser()
    a.add_argument("inputs", nargs="+")
    a.add_argument("--out", default=os.path.join(ROOT, "build", "blender"))
    a.add_argument("--render", action="store_true")
    a.add_argument("--views", default="q,front,side,back")
    a.add_argument("--size", type=int, default=512)
    a.add_argument("--ref")
    a.add_argument("--fbx", action="store_true")
    a.add_argument("--bevel", type=float, default=0.12)
    a.add_argument("--single", action="store_true")
    a.add_argument("--bg", default="light", help="light or dark preview background")
    a.add_argument("--palette", default=os.path.join(ROOT, "assets", "blender", "palette.json"))
    return a.parse_args(argv)


# ---------- palette: one shared texture for every model ----------
def hexof(c):
    return "%02x%02x%02x" % tuple(max(0, min(255, int(round(v)))) for v in c)


class Palette:
    def __init__(self, path):
        self.path = path
        self.colors = []
        if os.path.exists(path):
            with open(path) as f:
                self.colors = json.load(f)["colors"]
        self.changed = False

    def index(self, c):
        h = hexof(c)
        if h not in self.colors:
            if len(self.colors) >= CELLS * CELLS:
                raise SystemExit("palette full (256 colours)")
            self.colors.append(h)  # append only: old UVs never move
            self.changed = True
        return self.colors.index(h)

    def uv(self, i):
        return ((i % CELLS + 0.5) / CELLS, 1 - (i // CELLS + 0.5) / CELLS)

    def save(self):
        os.makedirs(os.path.dirname(self.path), exist_ok=True)
        with open(self.path, "w") as f:
            json.dump({"note": "append-only; cell i = column i%16, row i//16 from the top", "colors": self.colors}, f, indent=1)
        size = CELLS * CELL_PX
        img = bpy.data.images.get("Palette") or bpy.data.images.new("Palette", size, size, alpha=False)
        if img.size[0] != size:
            img.scale(size, size)
        px = [0.0] * (size * size * 4)
        for i, h in enumerate(self.colors):
            rgb = [int(h[k:k + 2], 16) / 255 for k in (0, 2, 4)]  # byte images take sRGB values as-is
            cx, cy = i % CELLS, CELLS - 1 - i // CELLS  # image rows start at the bottom
            for y in range(cy * CELL_PX, (cy + 1) * CELL_PX):
                for x in range(cx * CELL_PX, (cx + 1) * CELL_PX):
                    o = (y * size + x) * 4
                    px[o:o + 4] = rgb + [1.0]
        img.pixels = px
        img.filepath_raw = os.path.splitext(self.path)[0] + ".png"
        img.file_format = "PNG"
        img.save()
        return img


# ---------- geometry ----------
TO_BLENDER = Matrix.Rotation(math.radians(90), 4, "X")  # Roblox (x,y,z) -> Blender (x,-z,y)


def box_matrix(p, r):
    rx, ry, rz = (math.radians(v) for v in r)
    rot = Matrix.Rotation(rx, 4, "X") @ Matrix.Rotation(ry, 4, "Y") @ Matrix.Rotation(rz, 4, "Z")
    return TO_BLENDER @ Matrix.Translation(Vector(p)) @ rot


def add_box(bm, uvl, size, mat, uv, bevel):
    """Build one box alone (so ops only touch it), then append it to bm."""
    one = bmesh.new()
    ul = one.loops.layers.uv.new("UVMap")
    bmesh.ops.create_cube(one, size=1.0)
    bmesh.ops.scale(one, vec=Vector(size), verts=one.verts)
    if bevel > 0:
        bmesh.ops.bevel(one, geom=list(one.edges), offset=bevel * min(size) / 2, segments=2,
                        profile=0.5, affect="EDGES", clamp_overlap=True)
    bmesh.ops.transform(one, matrix=mat, verts=one.verts)
    for f in one.faces:
        for loop in f.loops:
            loop[ul].uv = uv
    me = bpy.data.meshes.new("_tmp")
    one.to_mesh(me)
    one.free()
    bm.from_mesh(me)
    bpy.data.meshes.remove(me)


def voxel_faces(bm, uvl, vox, pal):
    """Only faces that touch air: a clean, light mesh for stepped shapes."""
    size = vox["size"]
    ox, oy, oz = vox.get("origin", [0, 0, 0])
    colors = vox["colors"]
    grid = {}
    # layers go bottom to top (y); each layer is rows front (-z) to back, chars along +x
    for yi, layer in enumerate(vox["layers"]):
        for zi, row in enumerate(layer):
            for xi, ch in enumerate(row):
                if ch in colors:
                    grid[(xi, yi, zi)] = ch
    dirs = [((1, 0, 0), 0), ((-1, 0, 0), 0), ((0, 1, 0), 1), ((0, -1, 0), 1), ((0, 0, 1), 2), ((0, 0, -1), 2)]
    vcache = {}

    def vert(x, y, z):
        k = (x, y, z)
        if k not in vcache:
            co = TO_BLENDER @ Vector((ox + x * size, oy + y * size, oz + z * size))
            vcache[k] = bm.verts.new(co)
        return vcache[k]

    for (x, y, z), ch in grid.items():
        uv = pal.uv(pal.index(colors[ch]))
        for d, axis in dirs:
            if (x + d[0], y + d[1], z + d[2]) in grid:
                continue
            # the 4 corners of the face on side d of cell (x,y,z), cell spans [x,x+1]
            c = [x, y, z]
            if d[axis] > 0:
                c[axis] += 1
            a1, a2 = [i for i in range(3) if i != axis]
            quad = []
            for u, w in ((0, 0), (1, 0), (1, 1), (0, 1)):
                q = list(c)
                q[a1] += u
                q[a2] += w
                quad.append(vert(*q))
            if (d[axis] > 0) == (axis == 1):  # keep normals pointing out (Roblox->Blender flips handedness per axis)
                quad.reverse()
            f = bm.faces.new(quad)
            for loop in f.loops:
                loop[uvl].uv = uv


def new_object(name, bm, material):
    bm.normal_update()
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(material)
    for poly in me.polygons:
        poly.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def fresh_bm():
    bm = bmesh.new()
    uvl = bm.loops.layers.uv.new("UVMap")
    return bm, uvl


def build(model, pal, a, mats):
    groups = {}  # object name -> list of parts
    n_by_name = {}
    for part in model.get("parts", []):
        name = part["n"]
        neon = part.get("neon")
        if a.single or not MOVING.match(name):
            key = "Glow_Neon" if neon else "Body"
        else:
            n_by_name[name] = n_by_name.get(name, 0) + 1
            key = "%s_%d%s" % (name, n_by_name[name], "_Neon" if neon else "")
        groups.setdefault(key, []).append(part)
    objs = []
    for key, parts in groups.items():
        bm, uvl = fresh_bm()
        for part in parts:
            uv = pal.uv(pal.index(part["c"]))
            add_box(bm, uvl, part["s"], box_matrix(part["p"], part.get("r", [0, 0, 0])), uv, a.bevel)
        objs.append(new_object(key, bm, mats["neon" if key.endswith("_Neon") else "base"]))
    for i, vox in enumerate(model.get("voxels", [])):
        bm, uvl = fresh_bm()
        voxel_faces(bm, uvl, vox, pal)
        objs.append(new_object(vox.get("name", "Voxel_%d" % (i + 1)), bm, mats["base"]))
    # In --single mode join the rest into Body.
    if a.single and len(objs) > 1:
        bpy.ops.object.select_all(action="DESELECT")
        body = next((o for o in objs if o.name == "Body"), objs[0])
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.join()
        objs = [body]
    return objs


# ---------- materials, render ----------
def make_materials(img):
    def mat(name, emit):
        m = bpy.data.materials.new(name)
        if getattr(m, "node_tree", None) is None:  # Blender 4.x starts without nodes
            m.use_nodes = True
        nt = m.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        tex.interpolation = "Closest"
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        bsdf.inputs["Roughness"].default_value = 0.85
        if emit:
            nt.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
            bsdf.inputs["Emission Strength"].default_value = 2.0
        return m
    return {"base": mat("Palette", False), "neon": mat("PaletteNeon", True)}


def bounds(objs):
    lo = Vector((1e9,) * 3)
    hi = Vector((-1e9,) * 3)
    for o in objs:
        for v in o.data.vertices:
            w = o.matrix_world @ v.co
            lo = Vector(map(min, lo, w))
            hi = Vector(map(max, hi, w))
    return lo, hi


VIEW_DIRS = {  # Blender space; the face looks at +Y here
    "q": (0.75, 1.0, 0.55),
    "front": (0.0, 1.0, 0.18),
    "side": (1.0, 0.0, 0.18),
    "back": (0.0, -1.0, 0.18),
    "top": (0.0, 0.25, 1.0),
}


def render_views(objs, a, name):
    import numpy as np
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    sh = scene.display.shading
    sh.light = "FLAT"  # true palette colours; cavity + outline give the shape
    sh.color_type = "TEXTURE"
    sh.show_shadows = True
    sh.shadow_intensity = 0.35
    sh.cavity_ridge_factor = 1.0
    sh.cavity_valley_factor = 1.0
    sh.show_cavity = True
    sh.cavity_type = "WORLD"
    sh.show_object_outline = True
    sh.object_outline_color = (0.08, 0.06, 0.17)
    scene.display.render_aa = "8"
    scene.render.film_transparent = False
    world = bpy.data.worlds.new("W") if not scene.world else scene.world
    scene.world = world
    scene.render.resolution_x = scene.render.resolution_y = a.size
    scene.render.image_settings.file_format = "PNG"
    sh.background_type = "VIEWPORT"
    sh.background_color = (0.80, 0.90, 0.97) if a.bg == "light" else (0.012, 0.012, 0.03)
    scene.view_settings.view_transform = "Standard"

    lo, hi = bounds(objs)
    center = (lo + hi) / 2
    radius = (hi - lo).length / 2
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = radius * 1.7
    cam = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    tiles = []
    tmp = os.path.join(a.out, "_view.png")
    for v in [s.strip() for s in a.views.split(",") if s.strip()]:
        d = Vector(VIEW_DIRS[v]).normalized()
        cam.location = center + d * radius * 4
        cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = tmp
        bpy.ops.render.render(write_still=True)
        tiles.append(load_rgba(tmp))
    os.remove(tmp)
    sheet = np.concatenate(tiles, axis=1)
    path = os.path.join(a.out, name + ".png")
    save_rgba(sheet, path)
    if a.ref:
        ref = load_rgba(a.ref)
        h = sheet.shape[0]
        ref = resize_h(ref, h)
        save_rgba(np.concatenate([ref, sheet], axis=1), os.path.join(a.out, name + "-compare.png"))
    return path


def load_rgba(path):
    import numpy as np
    img = bpy.data.images.load(path, check_existing=False)
    w, h = img.size
    arr = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(arr)
    bpy.data.images.remove(img)
    return arr.reshape(h, w, 4)


def resize_h(arr, h):
    import numpy as np
    sh, sw = arr.shape[:2]
    w = max(1, round(sw * h / sh))
    ys = (np.arange(h) * sh / h).astype(int)
    xs = (np.arange(w) * sw / w).astype(int)
    return arr[ys][:, xs]


def save_rgba(arr, path):
    h, w = arr.shape[:2]
    img = bpy.data.images.new("out", w, h, alpha=True)
    img.pixels.foreach_set(arr.ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def main():
    a = args_in()
    os.makedirs(a.out, exist_ok=True)
    pal = Palette(a.palette)
    models = []
    for path in a.inputs:
        with open(path) as f:
            models.append((path, json.load(f)))
    # Register every colour first so the palette image is final before export.
    for _, m in models:
        for part in m.get("parts", []):
            pal.index(part["c"])
        for vox in m.get("voxels", []):
            for c in vox["colors"].values():
                pal.index(c)
    for path, m in models:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        img = pal.save()
        mats = make_materials(img)
        name = (m.get("id") or os.path.splitext(os.path.basename(path))[0]).replace("#", "_")
        objs = build(m, pal, a, mats)
        tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs)
        line = "%s: %d objects, %d triangles" % (name, len(objs), tris)
        if a.render:
            line += ", preview " + os.path.relpath(render_views(objs, a, name), ROOT)
        if a.fbx:
            fbx = os.path.join(a.out, name + ".fbx")
            bpy.ops.object.select_all(action="DESELECT")
            for o in objs:
                o.select_set(True)
            bpy.ops.export_scene.fbx(filepath=fbx, use_selection=True, object_types={"MESH"},
                                     apply_scale_options="FBX_SCALE_ALL", axis_forward="-Z", axis_up="Y",
                                     path_mode="COPY", embed_textures=False, mesh_smooth_type="FACE")
            line += ", " + os.path.relpath(fbx, ROOT)
        print(line)
    print("palette: %d colours -> %s" % (len(pal.colors), os.path.relpath(os.path.splitext(pal.path)[0] + ".png", ROOT)))


main()
