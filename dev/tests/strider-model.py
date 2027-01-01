"""Feed the actual Strider mesh and piece hierarchy to the light Lua pose check."""
import json
from pathlib import Path
import struct
import subprocess

root = Path(__file__).resolve().parents[2]
if not (root / "objects3d/strider.s3o").exists():
    root = Path(__file__).resolve().parents[1] / "games/Journeywar.sdd"
model = (root / "objects3d/strider.s3o").read_bytes()
lua = ["local pieces = {}"]


def vector(values):
    return "{" + ",".join(str(v) for v in values) + "}"


def read_piece(address, parent=None):
    info = struct.unpack_from("<10i3f", model, address)
    start, count, children, size, vertices = info[:5]
    name = model[start:model.index(b"\0", start)].decode("ascii")
    positions = (struct.unpack_from("<3f", model, vertices + i * 32) for i in range(size))
    tip = min(positions, key=lambda p: p[1], default=(0, 0, 0))
    lua.append("pieces[%s]={parent=%s,offset=%s,tip=%s}" % (
        json.dumps(name), json.dumps(parent) if parent else "nil",
        vector(info[-3:]), vector(tip)))
    for child in struct.unpack_from("<%dI" % count, model, children):
        read_piece(child, name)


read_piece(struct.unpack_from("<I", model, 36)[0])
lua.append(Path(__file__).with_name("strider-pose.lua").read_text())
subprocess.run(["lua5.2", "-"], cwd=root, input="\n".join(lua), text=True, check=True)
