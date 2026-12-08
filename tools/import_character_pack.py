"""Validate the supplied v3 archive and rebuild six Godot character resources."""
import argparse
import hashlib
import io
import json
from pathlib import Path
from zipfile import ZipFile

from PIL import Image, ImageChops, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
ROLES = ("player", "cashier", "stocker", "warehouse", "manager", "robot")
# Keep distinct camera angles separate. Walking forward has no source cycle.
COMMON = {
    "idle_front": ("idle_front", (0, 1)),
    "walk_left": ("walk_left", (0, 1)),
    "walk_back": ("walk_back", (0, 1)),
    "walk_back_right": ("walk_right", (0,)),
    "walk_right": ("walk_right", (1,)),
}
WORK = {
    "player": ("work_front", (0, 1)),
    "manager": ("carry_front", (0, 1)),  # clipboard, no cartons
    "robot": ("work_front", (0,)),  # handheld scanner
}


def validate(archive, catalog):
    listed = set()
    count = 0
    assert set(catalog["characters"]) == set(ROLES)
    for role, data in catalog["characters"].items():
        for clip, meta in data["clips"].items():
            listed.add(meta["sheet"])
            with Image.open(io.BytesIO(archive.read(meta["sheet"]))) as sheet:
                assert sheet.size == (256 * len(meta["frames"]), 256)
                assert sheet.mode == "RGBA" and meta["fps"] > 0
                for i, path in enumerate(meta["frames"]):
                    listed.add(path)
                    with Image.open(io.BytesIO(archive.read(path))) as frame:
                        assert frame.mode == "RGBA" and frame.size == (256, 256), path
                        alpha = frame.getchannel("A")
                        assert alpha.getextrema() == (0, 255) and alpha.getbbox(), path
                        tile = sheet.crop((256*i, 0, 256*i+256, 256))
                        # Ignore RGB in fully transparent pixels and compare visible art.
                        assert frame.convert("RGBa").tobytes() == tile.convert("RGBa").tobytes(), path
                        count += 1
    assert listed == {p for p in archive.namelist() if p.endswith(".png")}
    return count


def build(archive, catalog, role):
    clips = dict(COMMON)
    if role in WORK:
        clips["work_front"] = WORK[role]
    atlas = Image.new("RGBA", (4*256, ((sum(len(v[1]) for v in clips.values())+3)//4)*256))
    sub = []
    animations = []
    cell = 0
    for clip, (source, indices) in clips.items():
        spec = catalog["characters"][role]["clips"][source]
        frames = []
        for i in indices:
            tile = Image.open(io.BytesIO(archive.read(spec["frames"][i]))).convert("RGBA")
            # Remove isolated pale fringes from the upscaled source cutouts.
            alpha = tile.getchannel("A").filter(ImageFilter.MedianFilter(3))
            tile.putalpha(ImageChops.darker(alpha, alpha.filter(ImageFilter.MinFilter(3))))
            x, y = cell % 4 * 256, cell // 4 * 256
            atlas.paste(tile, (x, y))
            sub.append(f'[sub_resource type="AtlasTexture" id="F{cell}"]\natlas = ExtResource("art")\nregion = Rect2({x}, {y}, 256, 256)\nfilter_clip = true')
            frames.append(f'{{"duration": 1.0, "texture": SubResource("F{cell}")}}')
            cell += 1
        animations.append('{"frames": [' + ', '.join(frames) + f'], "loop": true, "name": &"{clip}", "speed": {spec["fps"]}.0}}')
    folder = ROOT / "assets/premium/characters"
    folder.mkdir(exist_ok=True)
    atlas.save(folder / (role+".png"), optimize=True)
    blocks = [
        f'[gd_resource type="Resource" script_class="MarketCharacterLook" load_steps={cell+4} format=3]',
        '[ext_resource type="Script" path="res://scripts/gameplay/character_look.gd" id="look"]',
        f'[ext_resource type="Texture2D" path="res://assets/premium/characters/{role}.png" id="art"]',
        *sub,
        '[sub_resource type="SpriteFrames" id="bank"]\nanimations = [' + ',\n'.join(animations) + ']',
        '[resource]\nscript = ExtResource("look")\nframes = SubResource("bank")',
    ]
    (ROOT / "resources/characters" / (role+".tres")).write_text("\n\n".join(blocks)+"\n", encoding="utf8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("archive", type=Path)
    args = parser.parse_args()
    with ZipFile(args.archive) as archive:
        assert archive.testzip() is None
        catalog = json.loads(archive.read("asset_manifest.json"))
        assert catalog["frame_size"] == [256, 256] and catalog["foot_pivot"] == [0.5, 0.94] and catalog["reference_height"] == 224
        print("Validated frames:", validate(archive, catalog))
        for role in ROLES:
            build(archive, catalog, role)
    print("ZIP SHA-256:", hashlib.sha256(args.archive.read_bytes()).hexdigest())
