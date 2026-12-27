#!/usr/bin/env python3
"""Convert Time Stranger GLBs into the World of Digimon client format.

Reads self-contained dsts-extractor 0.9.0 models. See docs/CONVERT_TS.md.
All intermediate data stays in memory. There is no MPQ or server step.
"""

import argparse
import base64
import io
import json
import math
import os
import re
from collections import Counter
from datetime import datetime
import struct
import sys
from pathlib import Path
from types import SimpleNamespace

try:
    import numpy as np
    from PIL import Image, ImageDraw
except ImportError as exc:
    raise SystemExit(f"{exc}. Install dependencies with python -m pip install numpy Pillow") from exc

REPO = Path(__file__).resolve().parents[1]
SOURCE = Path(r"D:\Games\TimeStranger-Extract")

# Prefer another take of the same action, then related actions in order.
ALTERNATES = {
    "bn01": ("br01", "bv01", "bd01"),
    "br01": ("bn01", "ba01", "bv01"),
    "ba01": ("bs01", "bv01", "bd01", "bn01"),
    "bd01": ("bd02", "ba01", "bn01"),
    "bd02": ("bd01", "bn01"),
    "bs01": ("ba01", "bv01", "bn01"),
    "bv01": ("bs01", "ba01", "bn01"),
}


def animation_map(doc, prefix, log):
    clips = {}
    for a in doc.get("animations", []):
        if not a.get("samplers") or not a.get("channels"):
            continue
        name = a.get("name", "").lower()
        if name.startswith("chr") and not name.startswith(prefix):
            continue
        suffix = re.search(r"([a-z]{2}\d{2})$", name.removeprefix(prefix))
        if suffix:
            clips[suffix[1]] = a
    selected = {}
    for want, alternatives in ALTERNATES.items():
        candidates = [want, *alternatives]

        def rank(key):
            for i, candidate in enumerate(candidates):
                if candidate[:2] == key[:2]:
                    return i, abs(int(key[2:]) - int(candidate[2:])), key
            return len(candidates), 0, key

        pick = min(clips, key=rank, default=None)
        if pick != want:
            log(f"fallback {want} -> {pick or 'bind pose'}")
        selected[want] = clips.get(pick)
    return selected


class Source:
    """Read a self-contained dsts-extractor GLB, including interleaved accessors."""

    def __init__(self, path, log):
        data = path.read_bytes()
        if len(data) < 28 or struct.unpack_from("<4sII", data) != (b"glTF", 2, len(data)):
            raise ValueError("Expected a GLB 2.0 file")
        length, kind = struct.unpack_from("<I4s", data, 12)
        if kind != b"JSON" or length + 28 > len(data):
            raise ValueError("Missing GLB JSON chunk")
        self.doc = json.loads(data[20 : 20 + length])
        size, kind = struct.unpack_from("<I4s", data, 20 + length)
        if kind != b"BIN\0" or size + length + 28 > len(data):
            raise ValueError("Missing embedded binary data")
        self.bin = memoryview(data)[28 + length : 28 + length + size]
        d = self.doc
        prefixes = Counter(
            m[0]
            for group in ("animations", "meshes", "images", "materials", "nodes")
            for item in d.get(group, [])
            if (m := re.search(r"chr\d+", item.get("name", "").lower()))
        )
        if not prefixes or not d.get("skins"):
            raise ValueError("Expected a skinned chr rig in the GLB")
        self.prefix = prefixes.most_common(1)[0][0]
        self.images = {x.get("name", "").lower(): i for i, x in enumerate(d["images"])}
        self.clips = animation_map(d, self.prefix, log)
        self.log = log

    def view(self, index):
        v = self.doc["bufferViews"][index]
        start = v.get("byteOffset", 0)
        if v.get("buffer", 0) != 0 or start < 0 or start + v["byteLength"] > len(self.bin):
            raise ValueError("Bad embedded buffer reference")
        return self.bin[start : start + v["byteLength"]]

    def read(self, i):
        a = self.doc["accessors"][i]
        v = self.doc["bufferViews"][a["bufferView"]]
        dt = np.dtype({5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}[a["componentType"]])
        nc = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a["type"]]
        x = np.ndarray(
            (a["count"], nc),
            dt,
            buffer=self.view(a["bufferView"]),
            offset=a.get("byteOffset", 0),
            strides=(v.get("byteStride", nc * dt.itemsize), dt.itemsize),
        )
        return x.astype(float) / np.iinfo(dt).max if a.get("normalized") else x.copy()

    def image(self, i):
        return Image.open(io.BytesIO(self.view(self.doc["images"][i]["bufferView"])))


# Animation arrays have shape [key, joint, 10]. The ten channels are local
# translation XYZ, quaternion XYZW and scale XYZ, in glTF axes until M2 packing.
def norm(a):
    return a / np.linalg.norm(a, axis=-1, keepdims=True)


def mats(x):
    t, q, s = x[..., :3], norm(x[..., 3:7]), x[..., 7:]
    a, b, c, d = np.moveaxis(q, -1, 0)
    m = np.zeros(q.shape + (4,))
    m[..., 3, 3] = 1
    m[..., :3, 3] = t
    m[..., :3, :3] = (
        np.stack(
            [
                1 - 2 * (b * b + c * c),
                2 * (a * b - c * d),
                2 * (a * c + b * d),
                2 * (a * b + c * d),
                1 - 2 * (a * a + c * c),
                2 * (b * c - a * d),
                2 * (a * c - b * d),
                2 * (b * c + a * d),
                1 - 2 * (a * a + b * b),
            ],
            -1,
        ).reshape(t.shape + (3,))
        * s[..., None, :]
    )
    return m


def blend(a, b, f):
    a, b = np.broadcast_arrays(a, b)
    b = b.copy()
    b[..., 3:7] *= np.where((a[..., 3:7] * b[..., 3:7]).sum(-1, keepdims=True) < 0, -1, 1)
    x = a + (b - a) * f
    x[..., 3:7] = norm(x[..., 3:7])
    return x


def between(a, b, n):
    f = np.linspace(0, 1, n + 1)[1:, None, None]
    return blend(a, b, f * f * (3 - 2 * f))


class Blob:
    def __init__(self, header_size):
        self.data = bytearray(header_size)

    def alloc(self, raw, align=4):
        while len(self.data) % align:
            self.data.append(0)
        off = len(self.data)
        self.data.extend(raw)
        return off

    def patch(self, off, raw):
        self.data[off : off + len(raw)] = raw


def arr(count, off):
    return struct.pack("<II", count, off)


def mat_quat(m):
    t = np.trace(m)
    if t > 0:
        s = math.sqrt(t + 1) * 2
        q = np.array([(m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, s / 4])
    elif m[0, 0] > m[1, 1] and m[0, 0] > m[2, 2]:
        s = math.sqrt(1 + m[0, 0] - m[1, 1] - m[2, 2]) * 2
        q = np.array([s / 4, (m[0, 1] + m[1, 0]) / s, (m[0, 2] + m[2, 0]) / s, (m[2, 1] - m[1, 2]) / s])
    elif m[1, 1] > m[2, 2]:
        s = math.sqrt(1 + m[1, 1] - m[0, 0] - m[2, 2]) * 2
        q = np.array([(m[0, 1] + m[1, 0]) / s, s / 4, (m[1, 2] + m[2, 1]) / s, (m[0, 2] - m[2, 0]) / s])
    else:
        s = math.sqrt(1 + m[2, 2] - m[0, 0] - m[1, 1]) * 2
        q = np.array([(m[0, 2] + m[2, 0]) / s, (m[1, 2] + m[2, 1]) / s, s / 4, (m[1, 0] - m[0, 1]) / s])
    return q / np.linalg.norm(q)


def fk(a, pa):
    m = a.copy()
    for k, p in enumerate(pa):
        if p >= 0:
            m[..., k, :, :] = m[..., p, :, :] @ m[..., k, :, :]
    return m


def continuous(q):
    z = np.where((q[1:] * q[:-1]).sum(-1) < 0, -1.0, 1.0)
    q[1:] *= np.cumprod(z, axis=0)[..., None]
    return q


def anim(d, rest, a, read, joint_index):
    """Sample GLB keys at 30 Hz, keeping adjacent quaternions in one hemisphere."""
    if a is None:
        return np.tile(rest, (2, 1, 1))
    duration = max(
        (d["accessors"][s["input"]].get("max") or read(s["input"])[-1])[0] for s in a["samplers"]
    )
    ts = np.linspace(0, duration, max(2, round(duration * 30) + 1))
    x = np.tile(rest, (len(ts), 1, 1))
    for c in a["channels"]:
        target = c["target"]
        k = joint_index.get(target.get("node"))
        if k is None or target["path"] == "weights":
            continue
        s = a["samplers"][c["sampler"]]
        t = read(s["input"]).ravel()
        z = read(s["output"]).astype(float)
        path = target["path"]
        sl = {"scale": slice(7, 10), "translation": slice(0, 3), "rotation": slice(3, 7)}[path]
        if s.get("interpolation") == "CUBICSPLINE":
            z = z[1::3]  # sample the key values without tangent records
        if path == "rotation":
            z = continuous(norm(z))
        if s.get("interpolation") == "STEP" and len(t) > 1:
            y = z[np.maximum(0, np.searchsorted(t, ts, side="right") - 1)]
        else:
            y = np.stack([np.interp(ts, t, v) for v in z.T], -1)
        x[:, k, sl] = norm(y) if path == "rotation" else y
    return x


def decompose_axes(linear):
    """Project model-space local transforms onto M2 rotation and positive scale."""
    scale = np.linalg.norm(linear, axis=2)
    if not np.isfinite(scale).all() or scale.min() <= 0:
        raise ValueError("Non-finite or degenerate joint transform")
    rotation = linear / scale[:, :, None, :]
    # Preserve the ordinary TRS path exactly. Nonuniform stretch in rotated
    # bind axes introduces shear, so normalized columns alone may not be a rotation.
    shear = np.abs(np.linalg.det(rotation) - 1) >= 0.0001
    if shear.any():
        a = linear[shear]
        u, _, vt = np.linalg.svd(a, full_matrices=False)
        u[np.linalg.det(u @ vt) < 0, :, -1] *= -1
        q = u @ vt
        rotation[shear] = q
        # The diagonal of Q.T @ A minimizes residual error for fixed Q.
        scale[shear] = np.maximum((q * a).sum(axis=1), 1e-8)
    return rotation, scale


def rig(n, source):
    """Strip unused joints, retain ancestors and distribute exactly 255 weight units."""
    read = source.read
    d = source.doc
    # JOINTS_0 is local to the skin referenced by the mesh node. Merge by
    # GLB node ID so facial subrigs stay attached to their body ancestors.
    joints = []
    joint_index = {}
    palettes = []
    inverse = []
    for sk in d["skins"]:
        matrices = read(sk["inverseBindMatrices"]).astype(float).reshape(-1, 4, 4).transpose(0, 2, 1)
        palette = []
        for node, matrix in zip(sk["joints"], matrices, strict=True):
            if node not in joint_index:
                joint_index[node] = len(joints)
                joints.append(node)
                inverse.append(matrix)
            elif not np.allclose(inverse[joint_index[node]], matrix):
                raise ValueError(f"Conflicting inverse bind matrices for node {node}")
            palette.append(joint_index[node])
        palettes.append(np.asarray(palette))
    ib = np.array(inverse)
    nb = len(joints)
    nodes = [d["nodes"][k] for k in joints]
    pa = np.full(nb, -1)
    for i, node in enumerate(nodes):
        for child in node.get("children", []):
            if child in joint_index:
                pa[joint_index[child]] = i
    rest = np.array(
        [
            a.get("translation", [0] * 3) + a.get("rotation", [0, 0, 0, 1]) + a.get("scale", [1] * 3)
            for a in nodes
        ]
    )
    mesh_skins = {}
    for node in d["nodes"]:
        if "mesh" in node and "skin" in node:
            mesh_skins.setdefault(node["mesh"], set()).add(node["skin"])

    def parts():
        for mi, m in enumerate(d["meshes"]):
            for skin in sorted(mesh_skins.get(mi, {0})):
                for p in m["primitives"]:
                    mat = d["materials"][p["material"]] if "material" in p else {}
                    label = m.get("name", "").lower()
                    tags = label + " " + mat.get("name", "").lower()
                    if "outline" in tags or ("eye_lash_" in tags and "open" not in tags):
                        continue
                    a = p["attributes"]
                    if p.get("mode", 4) != 4 or "JOINTS_0" not in a:
                        continue
                    idx = (
                        read(p["indices"])
                        if "indices" in p
                        else np.arange(d["accessors"][a["POSITION"]]["count"])
                    )
                    if not idx.size:
                        continue
                    keep, tri = np.unique(idx.reshape(-1, 3), return_inverse=True)

                    def v(k):
                        return read(a[k])[keep]

                    slots = mat.get("extras", {}).get("dsts", {}).get("texture_slots", {})
                    image = source.images.get((slots.get("DiffuseColor") or "").lower())
                    base = mat.get("pbrMetallicRoughness", {}).get("baseColorTexture")
                    if image is None and base:
                        image = d["textures"][base["index"]]["source"]
                    if "TEXCOORD_0" in a:
                        uv = v("TEXCOORD_0")
                        if image is None:
                            image = source.images.get(source.prefix + "a01", 0)
                    else:
                        # Untextured vertex-color details get a solid atlas swatch.
                        color = mat.get("pbrMetallicRoughness", {}).get(
                            "baseColorFactor", [1, 1, 1, 1]
                        )[:3]
                        if "COLOR_0" in a:
                            color = v("COLOR_0")[:, :3].mean(0) * color
                        image = tuple(np.rint(np.clip(color, 0, 1) * 255).astype(int).tolist())
                        uv = np.full((len(keep), 2), 0.5)
                        source.log(f"{label}: no UVs, using solid RGB {image}")
                    pos = v("POSITION")
                    normal = v("NORMAL")
                    # Some exports contain zero normals. Rebuild only those from
                    # incident triangles before normalization, including degenerate faces.
                    missing = ~normal.any(axis=1)
                    if missing.any():
                        faces = tri.reshape(-1, 3)
                        x, y, z = pos[faces].transpose(1, 0, 2)
                        repaired = np.zeros_like(normal)
                        np.add.at(repaired, faces, np.cross(y - x, z - x)[:, None, :])
                        normal[missing] = repaired[missing]
                        normal[~normal.any(axis=1)] = (0, 1, 0)
                    local = v("JOINTS_0")
                    weights = v("WEIGHTS_0")
                    local[weights == 0] = 0
                    yield SimpleNamespace(
                        image=image,
                        highlight=label in ("eye_l", "eye_r"),
                        overlay=source.images.get((slots.get("OverlayColorSampler3") or "").lower()),
                        pos=pos,
                        nor=normal,
                        j=palettes[skin][local],
                        w=weights,
                        uv=uv,
                        uv2=v("TEXCOORD_2") if "TEXCOORD_2" in a else None,
                        tri=tri.reshape(-1, 3),
                    )

    parts = list(parts())
    if not parts:
        raise ValueError("No skinned triangle meshes")
    start = 0
    for p in parts:
        p.tri += start
        start += len(p.pos)

    def cat(k):
        return np.concatenate([getattr(p, k) for p in parts])

    j = cat("j")
    w = cat("w").astype(float)
    w[w.sum(1) == 0, 0] = 1
    w /= w.sum(1, keepdims=True)
    z = np.argsort(-w, axis=1)
    j = np.take_along_axis(j, z, 1)
    w = np.take_along_axis(w, z, 1)
    w8 = np.floor(w * 255).astype(int)
    order = np.argsort(w8 - w * 255, axis=1)
    for k in range(4):
        m = np.where(w8.sum(1) < 255)[0]
        w8[m, order[m, k]] += 1
    assert (w8.sum(1) == 255).all()
    j[w8 == 0] = 0
    # Use joint order when it is already topological, even if node IDs differ.
    used = {}

    def include(k):
        if k < 0 or k in used:
            return
        include(pa[k])
        used[k] = None

    for k in np.unique(j):
        include(int(k))
    keep = np.array(sorted(used) if (pa < np.arange(nb)).all() else list(used))
    if len(keep) > 256:
        raise ValueError("More than 256 active M2 bones")
    remap = np.full(nb, -1)
    remap[keep] = np.arange(len(keep))
    par = np.where(pa[keep] < 0, -1, remap[pa[keep]])
    children = par >= 0
    ib = ib[keep]
    bind = np.linalg.inv(ib)
    piv = bind[:, :3, 3]
    offset = piv.copy()
    offset[children] -= piv[par[children]]
    change_axes = np.max(np.abs(bind[:, :3, :3] - np.eye(3))) > 1e-6

    def clip(k):
        x = anim(d, rest, source.clips[k], read, joint_index)[:, keep]
        if change_axes:
            # Transform each local space from glTF rest axes to the model-aligned M2 joint basis
            rot = bind[:, :3, :3]
            x[:, :, 7:] = np.maximum(x[:, :, 7:], 1e-8)
            r = mats(x)[:, :, :3, :3]
            r[:, children] = rot[par[children]] @ r[:, children]
            r = r @ ib[:, :3, :3]
            x[:, children, :3] = (rot[par[children]] @ x[:, children, :3, None])[..., 0]
            rotm, x[:, :, 7:] = decompose_axes(r)
            x[:, :, 3:7] = np.array([mat_quat(z) for z in rotm.reshape(-1, 3, 3)]).reshape(
                len(x), len(keep), 4
            )
        continuous(x[:, :, 3:7])
        return x

    pos = cat("pos").astype(float)
    j = remap[j].astype("u1")
    w8 = w8.astype("u1")
    r = SimpleNamespace(
        n=n,
        d=d,
        parts=parts,
        pos=pos,
        nor=norm(cat("nor")),
        idx=cat("tri"),
        j=j,
        w=w8,
        par=par,
        piv=piv,
        offset=offset,
        clip=clip,
        keep=keep,
        labels=[nodes[k].get("name", f"joint{k}") for k in keep],
        native={k for k, a in source.clips.items() if a and a["name"].lower().endswith(k)},
    )
    return r


def skinmat(m, pos, j, w):
    arr = np.empty((len(m), len(pos), 3), float)
    xyz = np.column_stack([pos, np.ones(len(pos))])
    for t, mt in enumerate(m):
        a = arr[t]
        a.fill(0)
        for col in range(4):
            i = np.where(w[:, col] > 0)[0]
            a[i] += np.einsum("ijk,ik->ij", mt[j[i, col], :3], xyz[i]) * (w[i, col, None] / 255.0)
    return arr


def eye_background(tex, parts):
    """Resample diffuse UVs into the open-eye UV2 tile under translucent overlays."""
    pixels = np.asarray(tex)
    tile = np.full((256, 512, 3), 255, dtype=np.uint8)
    for part in parts:
        for tri in part.tri - part.tri.min():
            dst = part.uv2[tri].astype(float) * 1024
            axes = (dst[1:] - dst[0]).T
            if abs(np.linalg.det(axes)) < 1e-8:
                continue
            left, top = np.maximum(0, np.floor(dst.min(0)).astype(int))
            right, bottom = np.minimum((512, 256), np.ceil(dst.max(0)).astype(int))
            if left >= right or top >= bottom:
                continue
            y, x = np.mgrid[top:bottom, left:right]
            coords = np.stack((x, y), axis=-1) + 0.5
            ab = (coords - dst[0]) @ np.linalg.inv(axes).T
            inside = (ab >= -1e-6).all(axis=-1) & (ab.sum(axis=-1) <= 1.000001)
            src = part.uv[tri]
            uv = src[0] + ab[inside] @ (src[1:] - src[0])
            u, v = np.clip((uv * tex.size).astype(int), 0, np.array(tex.size) - 1).T
            tile[y[inside], x[inside]] = pixels[v, u]
    return Image.fromarray(tile).convert("RGBA")


def surface(r, source):
    """Pack material diffuse maps and bake compatible open-eye overlays."""

    def img(index):
        if isinstance(index, tuple):
            return Image.new("RGB", (4, 4), index)
        return source.image(index)

    ids = source.images
    diffuse = ids.get(source.prefix + "a01", r.parts[0].image)
    tex = img(diffuse).convert("RGB")
    eye_parts = [p for p in r.parts if p.uv2 is not None and p.overlay is not None]
    glint_id = ids.get(source.prefix + "e01h")
    iris_id = ids.get(source.prefix + "p01")
    eyes = img(eye_parts[0].overlay).convert("RGBA") if eye_parts else None
    bake = (
        eyes is not None
        and eyes.size == (1024, 1024)
        and glint_id is not None
        and all(p.image == diffuse or p.highlight for p in r.parts)
        and tex.width == tex.height
        and tex.width >= 512
    )
    if bake:
        if iris_id is not None:
            iris = img(iris_id).convert("RGBA")
            eyes = Image.alpha_composite(
                iris.resize(eyes.size) if iris.size != eyes.size else iris, eyes
            )
        glint = img(glint_id).convert("RGBA")
        high = Image.new("RGBA", (1024, 1024))
        for left, center in [(True, 128), (False, 384)]:
            if iris_id is not None:
                tile = glint.crop((37 if left else 135, 40, 132 if left else 230, 164))
                high.paste(tile.resize((105, 136)), (center - 55, 74))
            else:
                high.paste(glint.resize((124, 124)), (center - 68, 69))
        eyes = Image.alpha_composite(eyes, high).crop((0, 0, 512, 256))
        # pack the open-eye tiles into unused texels
        size = tex.width
        occ = Image.new("L", (size, size))
        dr = ImageDraw.Draw(occ)
        for p in r.parts:
            if p.highlight or (p.uv2 is not None and p.overlay is not None):
                continue
            for face in (p.uv * size).astype(int)[p.tri - p.tri.min()]:
                dr.polygon(face.ravel().tolist(), fill=1)
        a = np.asarray(occ).astype(int).cumsum(0).cumsum(1)
        for ww in (512, 384, 320, 256, 192, 160, 128):
            hh = ww // 2
            w = ww + 12
            h = hh + 12
            if w >= size:
                continue
            ar = a[h:, w:] - a[:-h, w:] - a[h:, :-w] + a[:-h, :-w]
            if ar.min() == 0:
                y, x = np.unravel_index(ar.argmin(), ar.shape)
                y += 7
                x += 7
                tile = eyes.convert("RGB").resize((ww, hh), Image.Resampling.LANCZOS)
                break
        else:
            # A dense body atlas needs a separate region. Keep the original
            # diffuse at native resolution and remap only its UVs into the upper left.
            tile = Image.alpha_composite(eye_background(tex, eye_parts), eyes).convert("RGB")
            ww, hh = tile.size
            x, y = 8, size + 8
            size *= 2
            atlas = Image.new("RGB", (size, size))
            atlas.paste(tex, (0, 0))
            tex = atlas
            for p in r.parts:
                p.uv = p.uv * 0.5
            source.log(f"Reserved {ww}x{hh} open-eye tile in {size}x{size} atlas")
        tex.paste(tile, (int(x), int(y)))
        for p in eye_parts:
            p.uv = (p.uv2 * 2 * ww + [x, y]) / size
        r.idx = np.concatenate([p.tri for p in r.parts if not p.highlight])
    else:
        tiles = list(dict.fromkeys(p.image for p in r.parts))
        if len(tiles) == 1:
            if tiles[0] != diffuse:
                tex = img(tiles[0]).convert("RGB")
        else:
            grid = 1 << (math.ceil(math.sqrt(len(tiles))) - 1).bit_length()
            side = min(4096, grid * (1 << (max(tex.size) - 1).bit_length()))
            cell = side // grid
            tex = Image.new("RGB", (side, side))
            for i, idx in enumerate(tiles):
                tex.paste(
                    img(idx).convert("RGB").resize((cell, cell)), (i % grid * cell, i // grid * cell)
                )
            for p in r.parts:
                i = tiles.index(p.image)
                uv = np.where((p.uv < 0) | (p.uv > 1), p.uv % 1, p.uv)
                p.uv = (uv + [i % grid, i // grid]) / grid
    if tex.width != tex.height or tex.width & (tex.width - 1):
        side = min(4096, 1 << (max(tex.size) - 1).bit_length())
        tex = tex.resize((side, side))
    r.tex = np.ascontiguousarray(np.asarray(tex))
    r.uv = np.concatenate([p.uv for p in r.parts]).astype(float)


def prepare_mesh(r, source):
    surface(r, source)
    keep, ix = np.unique(r.idx, return_inverse=True)
    if len(keep) > 65535:
        raise ValueError("More than 65535 vertices in one SKIN")
    r.idx = ix.reshape(-1, 3)
    for key in ["pos", "nor", "uv", "j", "w"]:
        setattr(r, key, getattr(r, key)[keep])

    def skin(x):
        m = fk(mats(x), r.par)
        m[:, :, :3, 3] -= (m[:, :, :3, :3] @ r.piv[:, :, None])[..., 0]
        return skinmat(m, r.pos, r.j, r.w)

    r.skin = skin


def moves(r):
    """Adapt locomotion, special attacks, recovery and ground contact to WoW."""
    # Discover animated attachments by joint name, independent of file stem,
    # prefix, joint ordering and mesh count. Unrecognized rigs use full clips.
    bones = {name.lower(): i for i, name in enumerate(r.labels)}

    def joints(*names):
        return [bones[k] for k in names if k in bones]

    root = bones.get("j_root")
    center = bones.get("j_center")
    wrists = joints("j_te_l", "j_te_r")
    heels = joints("j_kakato_l", "j_kakato_r")
    legs = joints("j_momo_l", "j_hiza_l", "j_kakato_l", "j_momo_r", "j_hiza_r", "j_kakato_r")
    vines = [joints(*(f"j_{side}stuta{i:02}" for i in range(1, 6))) for side in "lr"]
    retractable = (
        len(wrists) == 2
        and all(len(chain) == 5 for chain in vines)
        and len(heels) == 2
        and np.isin(r.j[:, 0], heels).any()
    )
    cannon = [i for k, i in bones.items() if k.startswith("j_canon")]
    winged = center is not None and "j_rhane01" in bones and "j_lhane01" in bones
    cloak = center is not None and "j_cloak01_l" in bones and "j_cloak01_r" in bones
    glide = winged or cloak
    toes = joints("j_tuma_l", "j_tuma_r")
    grounded = retractable or len(toes) == 2

    def clip(k):
        a = r.clip(k)
        if retractable:
            for chain in vines:
                h = a[:, chain[0], 7] < 0.001
                a[np.ix_(h, chain, np.arange(7, 10))] = 1
                a[h, chain[0], 7:] = 0.0001
        a[:, :, 7:] = np.maximum(0.0001, a[:, :, 7:])
        return a

    stand = clip("bn01")
    idle = stand[0]

    def intro(a, n=5):
        return np.concatenate([idle[None], between(idle, a[0], n), a[1:]])

    def end(a, n=8):
        return np.concatenate([a, between(a[-1], idle, n)])

    run = clip("br01")
    z = run[:-1]
    z = blend(z, blend(np.roll(z, 1, 0), np.roll(z, -1, 0), 0.5), 0.4 if grounded else 0.18)
    run = np.concatenate([z, z[:1]])
    walk = blend(idle, run, 0.56 if glide else 0.61)
    if glide:
        phase = np.linspace(0, 2 * math.pi, len(walk))
        walk[:, center, 1] += 0.028 * np.sin(phase)
    if winged:
        run[:, center, 1] += 0.16
    hit = clip("bd01")
    attack = intro(clip("ba01"))
    death = intro(clip("bd02"), 3)
    special = clip("bs01")
    # Use authored gesture windows only when the attachment and source
    # timeline agree. A substitute clip always takes the general split.
    native = "bs01" in r.native
    extend = native and retractable and len(special) == 56
    victory = clip("bv01")
    if extend:
        # Paired vines: cap vine stretch and retract to idle after the 333 ms peak.
        x = special[26:41].copy()
        for chain in vines:
            b = chain[0]
            x[1:, chain, 7] = np.minimum(x[1:, chain, 7], 1.12)
            x[1:, b, 7:] *= np.array(
                [0.1, 0.24, 0.38, 0.48, 0.56, 0.63, 0.73, 0.81, 0.88, 0.97, 0.87, 0.73, 0.54, 0.28]
            )[:, None]
        rest = x[-1].copy()
        rest[[chain[0] for chain in vines], 7:] = 0.0001
        ready = np.concatenate([special[:27], np.repeat(special[26:27], 13, axis=0)])
        fire = end(np.concatenate([x, between(x[-1], rest, 5)]), 10)
        # A head-back upper-body gesture doubles as the legacy 113.
        roar = clip("ba01")[:17]
        held = joints("j_root", "j_center") + legs
        roar[:, held] = idle[held]
        roar = end(intro(roar, 4), 11)
    elif native and len(toes) == len(wrists) == 2 and len(special) == 71:
        # Grounded guard, then spread both hands.
        ready = special[:39]
        fire = end(special[38:61], 12)
        roar = end(victory, 9)
    elif native and winged and cannon and root is not None and len(special) == 56:
        # Keep both children of J_root (body and cannon) together as the camera dive is flattened.
        x = special.copy()
        for i, f in enumerate(x):
            rise = max(0.0, f[center, 1] - idle[center, 1])
            a = np.interp(i, [0, 15, 21, 34, 36, 40, 46, 55], [0, 0, -0.48, -0.64, -0.64, -0.37, 0, 0])
            rot = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
            f[root, 3:7] = mat_quat(rot)
            f[root, :3] = f[center, :3] - rot @ f[center, :3]
            f[root, 1] -= 0.92 * rise
        ready = x[:31]
        fire = end(x[30:44], 18)
        # Collapse the weapon before blending the hands back to the sides.
        fire[14:, cannon, 7:] = between(fire[13], idle, 18)[:, cannon, 7:]
        roar = end(victory[::2], 10)
    elif native and cloak and "j_ivy01_l" in bones and len(special) == 84:
        # A trailing whip ends in a thrust.
        ready = special[:62]
        fire = end(special[61:81], 13)
        roar = end(victory[:46], 12)
    else:
        # Share the release pose so 51 -> 53 has no discontinuity.
        split = max(1, round((len(special) - 1) * 0.60))
        ready = special[: split + 1]
        fire = end(special[split:])
        roar = end(victory)
    clips = []

    def add(i, label, a, dur=None, speed=0):
        a = a.copy()
        length = dur or int(round((len(a) - 1) * 1000 / 30))
        if i in (0, 4, 5):
            a[-1] = a[0]
        continuous(a[:, :, 3:7])
        v = r.skin(a)
        floor = v[:, :, 1].min(1)
        if retractable and i != 1:
            # Ground the feet and adjust the long hands/vines at the wrists.
            floor = v[:, np.isin(r.j[:, 0], heels), 1].min(1)
            if i == 5:
                floor = np.minimum(0, floor)
            gl = fk(mats(a), r.par)
            for b, chain in zip(wrists, vines):
                w = (r.w * np.isin(r.j, [b, *chain])).sum(1) / 255.0
                mask = w > 0.01
                if not mask.any():
                    continue
                dy = np.maximum(0, ((floor[:, None] - v[:, mask, 1]) / w[mask]).max(1))
                a[:, b, :3] += gl[:, r.par[b], 1, :3] * dy[:, None]
        elif i not in (0, 4, 51, 53) or winged or (cloak and i == 4):
            floor = np.minimum(0, floor)
        a[:, r.par < 0, 1] -= floor[:, None]
        tm = np.rint(np.linspace(0, length, len(a))).astype(int)
        for _ in range(4):
            mid = blend(a[:-1], a[1:], 0.5)
            y = r.skin(mid)[:, :, 1].min(1)
            ix = np.where((y < -0.002) & (np.diff(tm) >= 2))[0]
            if not len(ix):
                break
            for b in np.flatnonzero(r.par < 0):
                mid[ix, b, 1] -= y[ix]
            tm = np.insert(tm, ix + 1, (tm[ix] + tm[ix + 1]) // 2)
            a = np.insert(a, ix + 1, mid[ix], axis=0)
        if i == 1:
            a = np.concatenate([a, a[-1:]])
            tm = np.append(tm, length + 500)
        assert np.isfinite(a).all() and a[:, :, 7:].min() > 0
        clips.append((i, label, tm, a, speed))

    add(0, "Stand", stand)
    add(1, "Death", death)
    add(4, "Walk", walk, 960 if extend else 1100 if grounded else 1350, 2.5)
    add(5, "Run", run, 480 if extend else 625 if grounded else 800, 7.0)
    add(9, "CombatWound", end(hit, 4))
    add(16, "AttackUnarmed", end(attack, 6))
    add(51, "ReadySpellDirected", ready, 1300 if extend else None)
    add(53, "SpellCastDirected", fire, 967 if extend else None)
    add(74, "EmoteRoar", roar, 1133 if extend else None)
    if extend:
        add(113, "HeadBack_113", roar, 1133)
    return clips


def build(r, cs, files):
    """Pack MD20 v264 and one SKIN file. Convert +Z forward to WoW +X."""
    ax = [2, 0, 1]
    B = len(r.par)
    offset = r.offset
    dg = SimpleNamespace(
        pos=r.pos[:, ax],
        nor=r.nor[:, ax],
        uv=r.uv,
        weights=r.w,
        joints=r.j,
        idx=r.idx.ravel(),
        parents=r.par,
        pivots=r.piv[:, ax],
    )

    NB = B
    name = r.n
    SEQS = []
    bone_tracks = [[] for _ in range(B)]
    for sid, n, tm, x, speed in cs:
        t = (x[:, :, :3] - offset)[:, :, ax]
        q = x[:, :, [5, 3, 4, 6]]
        sc = x[:, :, [9, 7, 8]]
        v = r.skin(x)[:, :, ax]
        if sid == 0:
            collision = (v[0].min(0), v[0].max(0))
        SEQS.append(
            dict(
                id=sid,
                duration=int(tm[-1]),
                movespeed=speed,
                low=v.min((0, 1)) - 0.025,
                high=v.max((0, 1)) + 0.025,
            )
        )
        for b in range(B):
            bone_tracks[b].append((tm.tolist(), list(t[:, b]), list(q[:, b]), list(sc[:, b])))
    NS = len(SEQS)

    blob = Blob(0x130)
    name_bytes = (name + "\0").encode()
    name_off = blob.alloc(name_bytes)
    texname = f"Creature\\Digimon\\{name}\\{name}.blp\0".encode()
    texname_off = blob.alloc(texname)

    def write_track(per_seq_values, packer):
        time_arrays, val_arrays = [], []
        for times, vals in per_seq_values:
            if len(times) > 1 and all(np.array_equal(x, vals[0]) for x in vals[1:]):
                times, vals = [0], vals[:1]
            toff = blob.alloc(struct.pack("<%dI" % len(times), *times)) if times else 0
            voff = blob.alloc(b"".join(packer(v) for v in vals)) if vals else 0
            time_arrays.append(arr(len(times), toff))
            val_arrays.append(arr(len(vals), voff))
        t_outer = blob.alloc(b"".join(time_arrays))
        v_outer = blob.alloc(b"".join(val_arrays))
        return struct.pack("<HH", 1, 0xFFFF) + arr(NS, t_outer) + arr(NS, v_outer)

    def pack_vec3(v):
        return struct.pack("<fff", *v)

    def pack_compquat(q):
        return struct.pack("<HHHH", *[max(0, min(65535, int(round((c + 1) / 2 * 65535)))) for c in q])

    def pack_fixed16(v):
        return struct.pack("<H", v)

    bone_raw = []
    for b in range(NB):
        tr = write_track([(bone_tracks[b][s][0], bone_tracks[b][s][1]) for s in range(NS)], pack_vec3)
        ro = write_track(
            [(bone_tracks[b][s][0], bone_tracks[b][s][2]) for s in range(NS)], pack_compquat
        )
        sc = write_track([(f[0], f[3]) for f in bone_tracks[b]], pack_vec3)
        bone_raw.append(
            struct.pack("<iIhHI", -1, 0x200, dg.parents[b], 0, 0)
            + tr
            + ro
            + sc
            + struct.pack("<fff", *dg.pivots[b])
        )
    assert len(bone_raw[0]) == 88
    bones_off = blob.alloc(b"".join(bone_raw))

    bmin, bmax = np.min([s["low"] for s in SEQS], 0), np.max([s["high"] for s in SEQS], 0)
    center = (bmin + bmax) / 2
    radius = float(np.linalg.norm(bmax - center))
    seq_raw = b""
    for seq in SEQS:
        seq_raw += struct.pack(
            "<HHIfIhHII", seq["id"], 0, seq["duration"], seq["movespeed"], 0x20 | 0x80, 32767, 0, 0, 0
        )
        seq_raw += struct.pack("<I", 150)
        seq_raw += struct.pack("<ffffff", *seq["low"], *seq["high"])
        seq_raw += struct.pack("<f", radius)
        seq_raw += struct.pack("<hH", -1, 0)
    assert len(seq_raw) == 64 * NS
    seq_off = blob.alloc(seq_raw)

    lookup = [-1] * 64
    for i, seq in enumerate(SEQS):
        j = seq["id"] % 64
        stride = 1
        while lookup[j] != -1:
            j = (j + stride * stride) % 64
            stride += 1
        lookup[j] = i
    seq_lookup_off = blob.alloc(struct.pack("<64h", *lookup))
    key_bone_off = blob.alloc(struct.pack("<27h", 0, *([-1] * 26)))

    vert_raw = b""
    for i in range(len(dg.pos)):
        u, v = dg.uv[i]
        vert_raw += struct.pack("<fff", *dg.pos[i])
        vert_raw += bytes(dg.weights[i]) + bytes(dg.joints[i])
        vert_raw += struct.pack("<fff", *dg.nor[i])
        vert_raw += struct.pack("<ffff", u, v, u, v)
    assert len(vert_raw) == 48 * len(dg.pos)
    verts_off = blob.alloc(vert_raw)

    tex_off = blob.alloc(
        struct.pack("<II", 0, int(r.uv[:, 0].min() < 0)) + arr(len(texname), texname_off)
    )
    mat_off = blob.alloc(struct.pack("<HH", 0, 0))  # culled, opaque
    bone_combo_off = blob.alloc(struct.pack("<%dH" % NB, *range(NB)))
    tex_combo_off = blob.alloc(struct.pack("<H", 0))
    tex_map_off = blob.alloc(struct.pack("<h", 0))
    weight_track = write_track([([0], [0x7FFF]) for _ in range(NS)], pack_fixed16)
    weights_off = blob.alloc(weight_track)
    weight_combo_off = blob.alloc(struct.pack("<H", 0))
    static_uv = blob.alloc(struct.pack("<H", 0xFFFF))  # static UV lookup for batch 0

    h = bytearray(0x130)
    struct.pack_into("<4sI", h, 0, b"MD20", 264)
    struct.pack_into("<II", h, 0x08, len(name_bytes), name_off)
    struct.pack_into("<I", h, 0x10, 0)
    struct.pack_into("<II", h, 0x1C, NS, seq_off)
    struct.pack_into("<II", h, 0x24, 64, seq_lookup_off)
    struct.pack_into("<II", h, 0x2C, NB, bones_off)
    struct.pack_into("<II", h, 0x34, 27, key_bone_off)
    struct.pack_into("<II", h, 0x3C, len(dg.pos), verts_off)
    struct.pack_into("<I", h, 0x44, 1)  # skin profiles
    struct.pack_into("<II", h, 0x50, 1, tex_off)
    struct.pack_into("<II", h, 0x58, 1, weights_off)
    struct.pack_into("<II", h, 0x60, 0, 0)  # texture transforms: none
    struct.pack_into("<II", h, 0x70, 1, mat_off)
    struct.pack_into("<II", h, 0x78, NB, bone_combo_off)
    struct.pack_into("<II", h, 0x80, 1, tex_combo_off)
    struct.pack_into("<II", h, 0x88, 1, tex_map_off)
    struct.pack_into("<II", h, 0x90, 1, weight_combo_off)
    struct.pack_into("<II", h, 0x98, 1, static_uv)  # no transform
    struct.pack_into("<ffffff", h, 0xA0, *bmin, *bmax)
    struct.pack_into("<f", h, 0xB8, radius)
    struct.pack_into("<ffffff", h, 0xBC, *collision[0], *collision[1])
    struct.pack_into("<f", h, 0xD4, np.linalg.norm(collision[1] - collision[0]) / 2)
    blob.patch(0, bytes(h))
    files[name + ".m2"] = bytes(blob.data)
    print(f"  {name}.m2 {len(blob.data)} bytes")

    # .skin
    skin = Blob(4 + 5 * 8 + 4)
    verts_list = list(range(len(dg.pos)))
    sv_off = skin.alloc(struct.pack("<%dH" % len(verts_list), *verts_list))
    si_off = skin.alloc(struct.pack("<%dH" % len(dg.idx), *dg.idx))
    sb_off = skin.alloc(b"".join(bytes(dg.joints[i]) for i in range(len(dg.pos))))
    # SKIN stores indexStart's high bits in the section's level field.
    sections = []
    batches = []
    for start in range(0, len(dg.idx), 65535):
        count = min(65535, len(dg.idx) - start)
        sub = struct.pack(
            "<10H",
            0,
            start >> 16,
            0,
            len(dg.pos),
            start & 65535,
            count,
            NB,
            0,
            int((r.w > 0).sum(1).max()),
            0,
        )
        sub += struct.pack("<fff", *dg.pos.mean(0))
        sub += struct.pack("<fff", *center) + struct.pack("<f", radius)
        batches.append(
            struct.pack("<BbHHHHHHHHHHH", 16, 0, 0, len(sections), 0, 0xFFFF, 0, 0, 1, 0, 0, 0, 0)
        )
        sections.append(sub)
    sub_off = skin.alloc(b"".join(sections))
    batch_off = skin.alloc(b"".join(batches))
    sh = bytearray(4 + 5 * 8 + 4)
    struct.pack_into("<4s", sh, 0, b"SKIN")
    struct.pack_into("<II", sh, 4, len(verts_list), sv_off)
    struct.pack_into("<II", sh, 12, len(dg.idx), si_off)
    struct.pack_into("<II", sh, 20, len(dg.pos), sb_off)
    struct.pack_into("<II", sh, 28, len(sections), sub_off)
    struct.pack_into("<II", sh, 36, len(batches), batch_off)
    struct.pack_into("<I", sh, 44, 256)
    skin.patch(0, bytes(sh))
    files[name + "00.skin"] = bytes(skin.data)
    print(f"  {name}00.skin {len(skin.data)} bytes")


def gltf(r, cs, files):
    B = len(r.par)
    pa = r.par
    names = r.labels
    piv = r.piv
    pos, nor, uv, j, w, tri = r.pos, r.nor, r.uv, r.j, r.w.astype(float) / 255, r.idx
    png = io.BytesIO()
    Image.fromarray(r.tex).save(png, format="PNG")
    blob = bytearray()
    views = []
    acc = []

    def block(b):
        blob.extend(bytes(-len(blob) % 4))
        views.append(dict(buffer=0, byteOffset=len(blob), byteLength=len(b)))
        blob.extend(b)
        return len(views) - 1

    def store(x, typ, dt="f4", limits=False):
        x = np.array(x, dtype=dt)
        rec = dict(
            bufferView=block(x.tobytes()),
            componentType={"f4": 5126, "u1": 5121, "u2": 5123}[dt],
            count=len(x),
            type=typ,
        )
        if limits:
            rec.update(
                min=x.reshape(len(x), -1).min(0).tolist(), max=x.reshape(len(x), -1).max(0).tolist()
            )
        acc.append(rec)
        return len(acc) - 1

    nodes = []
    for b, n in enumerate(names):
        a = cs[0][3][0, b]
        node = dict(
            name=str(n), translation=a[:3].tolist(), rotation=a[3:7].tolist(), scale=a[7:].tolist()
        )
        if (pa == b).any():
            node["children"] = np.where(pa == b)[0].tolist()
        nodes.append(node)
    nodes.append(dict(mesh=0, skin=0, name=r.n))
    roots = np.flatnonzero(pa < 0).tolist()
    ib = np.tile(np.eye(4), (B, 1, 1))
    ib[:, 3, :3] = -piv
    sk = dict(
        name=r.n + "Rig", joints=list(range(B)), skeleton=0, inverseBindMatrices=store(ib, "MAT4")
    )
    if len(roots) > 1:
        del sk["skeleton"]
    attrs = dict(
        POSITION=store(pos, "VEC3", limits=True),
        NORMAL=store(nor, "VEC3"),
        TEXCOORD_0=store(uv, "VEC2"),
        JOINTS_0=store(j, "VEC4", "u1"),
        WEIGHTS_0=store(w, "VEC4"),
    )
    prim = dict(attributes=attrs, indices=store(tri.ravel(), "SCALAR", "u2"), material=0)
    img = dict(name=r.n, mimeType="image/png", bufferView=block(png.getvalue()))
    mat = dict(
        name=r.n,
        doubleSided=False,
        pbrMetallicRoughness=dict(baseColorTexture=dict(index=0), metallicFactor=0, roughnessFactor=1),
    )
    anim = []
    for sid, n, ms, x, spd in cs:
        ti = store(ms / 1000, "SCALAR", limits=True)
        sa = []
        ch = []
        for b in range(B):
            for key, z in [
                ("translation", x[:, b, :3]),
                ("rotation", x[:, b, 3:7]),
                ("scale", x[:, b, 7:]),
            ]:
                ch.append(dict(sampler=len(sa), target=dict(node=b, path=key)))
                sa.append(
                    dict(input=ti, output=store(z, "VEC" + str(z.shape[1])), interpolation="LINEAR")
                )
        anim.append(dict(name=n, samplers=sa, channels=ch, extras=dict(sequenceId=sid, moveSpeed=spd)))
    doc = dict(
        asset=dict(version="2.0", generator="World of Digimon | Time Stranger model-space bake"),
        scene=0,
        scenes=[dict(nodes=roots + [B])],
        nodes=nodes,
        skins=[sk],
        meshes=[dict(name=r.n, primitives=[prim])],
        images=[img],
        textures=[dict(source=0)],
        materials=[mat],
        animations=anim,
        buffers=[
            dict(
                byteLength=len(blob),
                uri="data:application/octet-stream;base64," + base64.b64encode(blob).decode(),
            )
        ],
        bufferViews=views,
        accessors=acc,
    )
    files[r.n + ".gltf"] = json.dumps(doc, separators=(",", ":")).encode("utf-8")


def blp(r, files):
    """Encode opaque BC1 mip levels behind a 1172-byte BLP2 header."""
    im = Image.fromarray(r.tex)
    w, h = im.size
    if w != h or w & (w - 1):
        raise ValueError("Expected a square power-of-two body texture")
    data = bytearray(1172)
    struct.pack_into("<4sI4BII", data, 0, b"BLP2", 1, 2, 0, 0, 1, w, h)
    for i in range(w.bit_length()):
        s = io.BytesIO()
        enc = im if im.width >= 4 else im.resize((4, 4), Image.Resampling.NEAREST)
        enc.save(s, format="DDS", pixel_format="DXT1")
        raw = s.getvalue()[128:]
        assert len(raw) == max(1, im.width // 4) ** 2 * 8
        struct.pack_into("<I", data, 20 + i * 4, len(data))
        struct.pack_into("<I", data, 84 + i * 4, len(raw))
        data.extend(raw)
        if im.width > 1:
            im = im.resize((im.width // 2, im.width // 2), Image.Resampling.BOX)
    files[r.n + ".blp"] = bytes(data)


def convert(path, name, folder, log):
    source = Source(path, log)
    print(f"{path} ({source.prefix}) -> {folder}", flush=True)
    r = rig(name, source)
    prepare_mesh(r, source)
    cs = moves(r)
    files = {}
    build(r, cs, files)
    gltf(r, cs, files)
    blp(r, files)
    folder.mkdir(exist_ok=True, parents=True)
    for filename, data in files.items():
        (folder / filename).write_bytes(data)
    return f"{source.prefix}, {len(r.pos):,} vertices, {len(r.idx):,} triangles, {len(r.par)} bones, {len(cs)} actions"


def discover(source, onerror):
    for root, dirs, files in os.walk(source, onerror=onerror):
        dirs.sort(key=str.casefold)
        for name in sorted(files, key=str.casefold):
            if name.lower().endswith(".glb"):
                yield Path(root) / name


def run(args, stream):
    counts = Counter()
    output = args.output.resolve()

    def report(line):
        print(line, flush=True)
        if stream:
            print(line, file=stream, flush=True)

    def scan_error(exc):
        counts["FAIL"] += 1
        report(f"FAIL scan {exc}")

    def selections():
        if args.mass:
            yield from ((p, p.stem) for p in discover(args.source, scan_error))
        else:
            for item in args.models:
                p = Path(item)
                if p.suffix.lower() == ".glb":
                    yield p, p.stem
                else:
                    yield args.source / (item.lower() + ".glb"), item

    if args.mass:
        report(f"\n{datetime.now().isoformat(timespec='seconds')} {args.source} -> {output}")
    for path, stem in selections():
        name = stem[:1].upper() + stem[1:]
        try:
            if not stem or stem.endswith((".", " ")) or re.search(r'[<>:"/\\|?*\x00-\x1f]', stem):
                raise ValueError("Invalid species name")
            folder = output / stem.lower()
            if args.mass and folder.exists():
                report(f"SKIP {name} ({path}) - {folder} exists")
                counts["SKIP"] += 1
                continue
            if folder.is_symlink() or folder.resolve().parent != output:
                raise ValueError(f"Output folder redirects outside the selected directory: {folder}")
            if not path.is_file():
                raise FileNotFoundError(f"GLB not found: {path}")
            existing = False
            for ext in (".m2", "00.skin", ".blp", ".gltf"):
                target = folder / (name + ext)
                if target.is_symlink() or (target.exists() and not target.is_file()):
                    raise ValueError(f"Expected a regular file: {target}")
                existing |= target.exists()
            if existing and not args.overwrite:
                if not sys.stdin.isatty():
                    raise ValueError("Use --overwrite or choose a different --output directory")
                if input(f"Replace generated files in {folder}? [y/N] ").strip().lower() not in (
                    "y",
                    "yes",
                ):
                    report(f"SKIP {name} - declined")
                    counts["SKIP"] += 1
                    continue
            stats = convert(path, name, folder, lambda msg: report(f"WARN {name} {msg}"))
        except Exception as exc:
            # Isolate parser, image decoder and encoder errors per GLB.
            report(f"FAIL {name} ({path}) - {type(exc).__name__}: {exc}")
            counts["FAIL"] += 1
        else:
            report(f"SUCCESS {name} ({path}) - {stats}")
            counts["SUCCESS"] += 1
    report(f"Converted {counts['SUCCESS']}, skipped {counts['SKIP']}, failed {counts['FAIL']}.")
    return int(counts["FAIL"] > 0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "models", nargs="*", metavar="NAME_OR_GLB", help="Species names or paths to GLBs"
    )
    parser.add_argument(
        "--mass",
        "--all",
        action="store_true",
        help="Convert missing species recursively and append to mass-convert.log",
    )
    parser.add_argument(
        "--source", type=Path, default=SOURCE, help="Directory for species names and --mass"
    )
    parser.add_argument(
        "--output", type=Path, default=REPO / "client", help="Parent directory for the species folders"
    )
    parser.add_argument(
        "--overwrite",
        action="store_true",
        help="Replace generated files for explicitly selected models",
    )
    args = parser.parse_args()
    if not __debug__:
        parser.error("Run Python without -O so the converter's format checks stay enabled")
    if not args.mass and not args.models:
        choice = (
            input("Species name, GLB path, or all for mass mode (Enter to cancel): ").strip().strip('"')
        )
        if not choice:
            return 0
        if choice.lower() == "all":
            args.mass = True
        else:
            args.models = [choice]
    if args.mass:
        if args.models or args.overwrite:
            parser.error(
                "Mass mode skips existing folders. Use explicit names or GLB paths for --overwrite."
            )
        with (REPO / "mass-convert.log").open("a", encoding="utf-8") as stream:
            return run(args, stream)
    return run(args, None)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (KeyboardInterrupt, EOFError):
        sys.exit("Conversion cancelled.")
