#!/usr/bin/env python3
"""Bake the 3D padel mode's spectators from F's own athlete models.

Usage: /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup \
           --python tools/bake_padel3d_crowd.py -- game/art/padel3d/athletes game/art/padel3d/crowd.glb

To regenerate the three seated bands from the original posed bake:
    python3 tools/bake_padel3d_crowd.py --from-bake BASE.glb game/art/padel3d/crowd.glb

Each spectator is one athlete without the racket, put into a watching pose, then simplified to a few
hundred triangles so a MultiMesh can draw a whole stand in one call. The texture coordinate says what
a part is, not its colour (the crowd shader dresses each person by its instance data):
u = part / 8 (0 skin, 1 hair, 2 top, 3 shorts, 4 shoes, 5 leg skin), v = light and shade kept
from the paint. The mesh's origin is under the hips: on the seat for sitting poses, on the ground for
standing ones; everyone looks along +z.
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from split_padel3d_athletes import Subset, read_glb, write_glb

# Degrees about the model's axes, (bone, pitch forward, yaw, roll), applied from the hips outward.
SIT = [("hip1", -84, 0, 0), ("hip-1", -84, 0, 0), ("knee1", 80, 0, 0), ("knee-1", 80, 0, 0)]
POSES = {
    "sit_a": ("alex", 620, SIT + [("lumbar", 8, 0, 0), ("arm1", -38, 0, 0), ("arm-1", -34, 0, 0), ("elbow1", -42, 0, 0), ("elbow-1", -48, 0, 0)]),
    "sit_b": ("mia", 620, SIT + [("lumbar", 4, 0, 0), ("head", 0, 12, 0), ("arm1", -30, 0, 0), ("arm-1", -30, 0, 0), ("elbow1", -56, 0, 0), ("elbow-1", -60, 0, 0)]),
    "lean": ("leo", 620, SIT + [("lumbar", 30, 0, 0), ("chest", 8, 0, 0), ("head", -26, 0, 0), ("arm1", -62, 0, 0), ("arm-1", -62, 0, 0), ("elbow1", -50, 0, 0), ("elbow-1", -50, 0, 0)]),
    "clap": ("ines", 620, SIT + [("arm1", -52, 0, 0), ("arm-1", -52, 0, 0), ("elbow1", -62, 0, 0), ("elbow-1", -62, 0, 0)]),
    "stand": ("alex", 620, [("arm1", -8, 0, 0), ("arm-1", -8, 0, 0), ("elbow1", -30, 0, 0), ("elbow-1", -70, 0, 0), ("head", 4, -10, 0)]),
    "cheer": ("mia", 620, [("arm1", -158, 0, 0), ("arm-1", -150, 0, 0), ("elbow1", -18, 0, 0), ("elbow-1", -26, 0, 0), ("head", -8, 0, 0)]),
    "far_sit": ("leo", 170, SIT + [("lumbar", 10, 0, 0), ("arm1", -40, 0, 0), ("arm-1", -40, 0, 0), ("elbow1", -45, 0, 0), ("elbow-1", -45, 0, 0)]),
    "far_cheer": ("ines", 170, [("arm1", -155, 0, 0), ("arm-1", -155, 0, 0), ("elbow1", -20, 0, 0), ("elbow-1", -20, 0, 0)]),
}


def turn(rig, name: str, pitch: float, yaw: float, roll: float) -> None:
    """Turn a joint about the model's axes (Blender's x, z, y are the model's x, y, -z)."""
    bone = rig.pose.bones[name]
    at = bone.head.copy()
    spin = Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Rotation(math.radians(pitch), 4, "X") @ Matrix.Rotation(math.radians(roll), 4, "Y")
    bone.matrix = Matrix.Translation(at) @ spin @ Matrix.Translation(-at) @ bone.matrix
    bpy.context.view_layer.update()


def plug(out, hips, chest) -> None:
    """Fill the trunk: shirts are open at the hem, and a wrap falls in when the hips bend."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(out.data)
    along = chest - hips
    frame = along.to_track_quat("Z", "Y").to_matrix().to_4x4()
    size = Matrix.Diagonal((0.115, 0.08, along.length * 0.5 + 0.13, 1.0))
    bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=14, radius=1.0, matrix=Matrix.Translation((hips + chest) / 2) @ frame @ size)
    bm.to_mesh(out.data)
    bm.free()


def keep_largest(out) -> None:
    """Drop crumbs the wrap leaves beside the body (finger tips, hair ends)."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(out.data)
    left, groups = set(bm.verts), []
    while left:
        todo = [left.pop()]
        group = set(todo)
        while todo:
            for e in todo.pop().link_edges:
                for v in e.verts:
                    if v in left:
                        left.discard(v)
                        group.add(v)
                        todo.append(v)
        groups.append(group)
    groups.sort(key=len)
    bmesh.ops.delete(bm, geom=[v for g in groups if len(g) < 0.1 * len(groups[-1]) for v in g], context="VERTS")
    bm.to_mesh(out.data)
    bm.free()


def bake(folder: Path, name: str):
    who, budget, pose = POSES[name]
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(folder / (who + ".glb")))
    new = [o for o in bpy.data.objects if o not in before]
    rig = next(o for o in new if o.type == "ARMATURE")
    body = next(o for o in new if o.type == "MESH" and o.vertex_groups)
    rest_hip = (rig.matrix_world @ rig.data.bones["pelvis"].head_local).z
    if "--axes" in sys.argv:
        print(name, "nose side", [round(v, 3) for v in rig.data.bones["jaw"].head_local - rig.data.bones["head"].head_local], "hip", rest_hip)
    paint = body.data.color_attributes[0]
    per_corner = paint.domain == "CORNER"
    mesh = body.data
    part = mesh.color_attributes.new("part", "FLOAT_COLOR", "POINT")
    racket = set()
    for loop in mesh.loops:
        i = loop.vertex_index
        c = paint.data[loop.index if per_corner else i]
        kind = round(c.color[3] * 5)
        z = (body.matrix_world @ mesh.vertices[i].co).z
        if kind == 5:
            racket.add(i)
        what = {0: 2 if z > rest_hip + 0.06 else 3, 1: 0 if z > rest_hip - 0.1 else 5, 2: 1, 3: 4, 4: 1}.get(kind, 0)
        if kind == 0 and z < rest_hip * 0.4:
            what = 4
        lum = min(1.0, 0.75 + 0.5 * sum(c.color_srgb[:3]) / 3) if kind != 1 else 1.0
        part.data[i].color = (what / 8.0, round(lum * 8) / 8, 0.0, 1.0)
    for b, *angles in pose:
        turn(rig, b, *angles)
    flat = bpy.data.meshes.new_from_object(body.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    flat.transform(body.matrix_world)
    hips = rig.matrix_world @ rig.pose.bones["pelvis"].head
    chest = rig.matrix_world @ rig.pose.bones["chest"].head
    out = bpy.data.objects.new(name, flat)
    bpy.context.scene.collection.objects.link(out)
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.ops.object.select_all(action="DESELECT")
    out.select_set(True)
    bpy.context.view_layer.objects.active = out
    for i, v in enumerate(flat.vertices):
        v.select = i in racket
    for e in flat.edges:
        e.select = False
    for f in flat.polygons:
        f.select = False
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_mode(type="VERT")
    bpy.ops.object.mode_set(mode="OBJECT")
    for i, v in enumerate(flat.vertices):
        v.select = i in racket
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.delete(type="VERT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.object.mode_set(mode="OBJECT")
    # The athlete is many loose pieces; one closed skin round them simplifies far better.
    marks = KDTree(len(flat.polygons))
    codes = flat.color_attributes["part"].data
    parts = [tuple(codes[p.vertices[0]].color) for p in flat.polygons]
    for i, p in enumerate(flat.polygons):
        marks.insert(p.center, i)
    marks.balance()
    plug(out, hips, chest)
    skin = out.modifiers.new("skin", "REMESH")
    skin.mode = "VOXEL"
    skin.voxel_size = 0.034 if who in ("alex", "leo") and budget > 300 else 0.042  # finer falls through the gaps in the clothes
    skin.use_remove_disconnected = True
    skin.threshold = 0.05
    bpy.ops.object.modifier_apply(modifier=skin.name)
    if out.data.polygons:
        keep_largest(out)
    less = out.modifiers.new("less", "DECIMATE")
    less.ratio = budget / sum(len(p.vertices) - 2 for p in out.data.polygons)
    bpy.ops.object.modifier_apply(modifier=less.name)
    flat = out.data
    for a in [a.name for a in flat.color_attributes]:
        flat.color_attributes.remove(flat.color_attributes[a])
    while len(flat.uv_layers):
        flat.uv_layers.remove(flat.uv_layers[0])
    codes = flat.uv_layers.new(name="part")
    for p in flat.polygons:
        near = [parts[i] for _, i, _ in marks.find_n(p.center, 9)]
        mark = max(set(near), key=near.count)
        for loop in p.loop_indices:
            codes.data[loop].uv = (mark[0], 1.0 - mark[1])  # glTF counts v from the top
    sitting = any(p[0] == "hip1" for p in pose)
    low = min(v.co.z for v in flat.vertices)
    flat.transform(Matrix.Translation(Vector((-hips.x, -hips.y, -(hips.z - 0.11) if sitting else -low))))
    flat.materials.clear()
    for p in flat.polygons:
        p.use_smooth = True
    print("crowd", name, sum(len(p.vertices) - 2 for p in flat.polygons), "triangles")
    return out


def normal(vertices, face):
    a, b, c = (vertices[i] for i in face)
    u, v = [tuple(q - p for p, q in zip(a, point)) for point in (b, c)]
    return tuple(u[i - 2] * v[i - 1] - u[i - 1] * v[i - 2] for i in range(3))


def simplify(positions, normals, uv, indices, budget):
    """Collapse short edges on the welded skin while retaining the per-face paint UV."""
    lookup = {pos: i for i, pos in enumerate(positions)}
    faces = [tuple(lookup[positions[j]] for j in indices[i:i + 3])
             for i in range(0, len(indices), 3)]
    paint = [uv[indices[i]] for i in range(0, len(indices), 3)]
    top = max(p[1] for p in positions)
    positions, normals = list(positions), list(normals)
    while len(faces) > budget:
        neighbors = [set() for _ in positions]
        touching = [set() for _ in positions]
        for i, (a, b, c) in enumerate(faces):
            for x, y, z in ((a, b, c), (b, c, a), (c, a, b)):
                neighbors[x].update((y, z))
                touching[x].add(i)

        def cost(edge):
            a, b = edge
            p, q = positions[a], positions[b]
            height = (p[1] + q[1]) * 0.5
            # Reserve edges for the head and shoulders. Shoes and the under-seat
            # silhouette can take longer collapses before they are visible.
            weight = 12 if height > top - 0.24 else 4 if height > top - 0.43 else 1
            if height < -0.18:
                weight = 0.35
            kinds = {paint[i][0] for i in touching[a] | touching[b]}
            return math.dist(p, q) ** 2 * weight * (2 if len(kinds) > 1 else 1)

        edges = ((a, b) for a, links in enumerate(neighbors) for b in sorted(links) if a < b)
        for a, b in sorted(edges, key=cost):
            removed = touching[a] & touching[b]
            # Keep a closed manifold and respect face orientation.
            if len(removed) != 2 or len(neighbors[a] & neighbors[b]) != 2:
                continue
            changed = touching[a] ^ touching[b]
            midpoint = tuple((p + q) * 0.5 for p, q in zip(positions[a], positions[b]))
            replacements = {i: tuple(a if j == b else j for j in faces[i]) for i in changed}
            before = {i: normal(positions, faces[i]) for i in changed}
            old = positions[a]
            positions[a] = midpoint
            if any(sum(p * q for p, q in zip(before[i], normal(positions, face))) <= 0.0
                   for i, face in replacements.items()):
                positions[a] = old
                continue
            avg = tuple(p + q for p, q in zip(normals[a], normals[b]))
            length = math.hypot(*avg)
            if length > 0.0:
                normals[a] = tuple(v / length for v in avg)
            faces = [replacements.get(i, face) for i, face in enumerate(faces) if i not in removed]
            paint = [part for i, part in enumerate(paint) if i not in removed]
            break
        else:
            raise ValueError(f"could not simplify down to {budget} triangles")

    vertices = {}
    new_indices = []
    for face, part in zip(faces, paint):
        for i in face:
            key = (positions[i], normals[i], part)
            new_indices.append(vertices.setdefault(key, len(vertices)))
    pos, norm, uv = zip(*vertices)
    return pos, norm, uv, new_indices


def bake_bands(source: Path, target: Path) -> None:
    doc, blob = read_glb(source)
    glb = Subset(doc, blob)
    glb.out = {"asset": {"version": "2.0"}, "scene": 0, "nodes": [], "meshes": []}
    poses = {node["name"]: node["mesh"] for node in doc["nodes"]}
    budgets = {name: (name, 480) for name in ("sit_a", "sit_b", "lean", "clap")}
    budgets.update({"mid_sit": ("lean", 190), "far_sit": ("lean", 94)})
    for name in (*budgets, "stand", "cheer", "far_cheer"):
        original, cap = budgets.get(name, (name, None))
        prim = doc["meshes"][poses[original]]["primitives"][0]
        pos, norm, uv = [glb.rows(prim["attributes"][key])[0]
                         for key in ("POSITION", "NORMAL", "TEXCOORD_0")]
        indices = [row[0] for row in glb.rows(prim["indices"])[0]]
        if cap is not None:
            pos, norm, uv, indices = simplify(pos, norm, uv, indices, cap)
        attrs = {"POSITION": glb.add(pos, "f", 5126, "VEC3", 34962,
                                     min=[min(axis) for axis in zip(*pos)],
                                     max=[max(axis) for axis in zip(*pos)]),
                 "NORMAL": glb.add(norm, "f", 5126, "VEC3", 34962),
                 "TEXCOORD_0": glb.add(uv, "f", 5126, "VEC2", 34962)}
        index = glb.add([(i,) for i in indices], "H", 5123, "SCALAR", 34963)
        glb.out["nodes"].append({"name": name, "mesh": len(glb.out["meshes"])})
        glb.out["meshes"].append({"name": name, "primitives": [{"attributes": attrs, "indices": index}]})
        print("crowd", name, len(indices) // 3, "triangles")
    glb.out["scenes"] = [{"nodes": list(range(len(glb.out["nodes"])))}]
    glb.out["buffers"] = [{"byteLength": len(glb.bin)}]
    write_glb(target, glb.out, glb.bin)


def main() -> None:
    if sys.argv[1:2] == ["--from-bake"]:
        bake_bands(Path(sys.argv[2]), Path(sys.argv[3]))
        return
    global bpy, Matrix, Vector, KDTree
    import bpy
    from mathutils import Matrix, Vector
    from mathutils.kdtree import KDTree
    args = sys.argv[sys.argv.index("--") + 1:]
    folder, target = Path(args[0]), Path(args[1])
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    made = [bake(folder, n) for n in POSES]
    bpy.ops.object.select_all(action="DESELECT")
    for o in made:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(target.resolve()), export_format="GLB", use_selection=True, export_animations=False, export_materials="NONE", export_yup=True)
    bake_bands(target, target)
    print("wrote", target, target.stat().st_size)


if __name__ == "__main__":
    main()
