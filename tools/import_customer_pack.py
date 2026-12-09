"""Validate the owner-supplied v4 ZIP and generate mobile Godot resources."""
import argparse
import hashlib
import io
import json
from pathlib import Path
from zipfile import ZipFile

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DIRECTIONS = "front front_left left back_left back back_right right front_right".split()
ROSTER = dict(regular="regular", impatient="impatient", bargain_hunter="bargain",
              vip="vip", millionaire="millionaire", influencer="influencer",
              bulk_shopper="bulk", mischievous="mischief", confused="confused", golden="golden")


def decode(archive, path):
    image = Image.open(io.BytesIO(archive.read(path)))
    image.load()
    assert image.mode == "RGBA" and image.getchannel("A").getextrema() == (0, 255), path
    return image


def convert(archive, customer, used):
    role = ROSTER[customer["id"]]
    source = decode(archive, customer["sheet"])
    used.add(customer["sheet"])
    assert source.size == (2048, 1280)
    atlas = Image.new("RGBA", (1024, 512))
    blocks = ['[gd_resource type="Resource" script_class="MarketCharacterLook" load_steps=36 format=3]',
              '[ext_resource type="Script" path="res://scripts/gameplay/character_look.gd" id="look"]',
              f'[ext_resource type="Texture2D" path="res://assets/premium/customers/{role}.webp" id="art"]']
    clips = []
    for x, direction in enumerate(DIRECTIONS):
        idle, walk = ("idle_"+direction, "walk_"+direction)
        paths = customer["clips"][idle] + customer["clips"][walk]
        assert len(customer["clips"][idle]) == 1 and len(paths) == 5
        seen = {}
        cells = []
        for y, path in enumerate(paths):
            used.add(path)
            frame = decode(archive, path)
            assert frame.size == (256, 256)
            assert source.crop((256*x,256*y,256*x+256,256*y+256)).tobytes() == frame.tobytes(), path
            key = hashlib.sha256(frame.tobytes()).digest()
            if key not in seen:
                row = len(seen)
                assert row < 4
                alpha = frame.getchannel("A")
                bounds = alpha.getbbox()
                assert 0 < bounds[0] < bounds[2] < 256 and 0 < bounds[1] < bounds[3] < 256, path
                # Align solid shoe pixels, ignoring the faint baked contact shadow.
                feet = alpha.point(lambda a: 255 if a > 80 else 0).getbbox()[3]
                tile = Image.new("RGBA", frame.size)
                tile.paste(frame, (0, 240-feet))
                atlas.paste(tile.resize((128,128), Image.Resampling.LANCZOS), (128*x,128*row))
                name = f"F{x}_{row}"
                seen[key] = name
                blocks.append(f'[sub_resource type="AtlasTexture" id="{name}"]\natlas = ExtResource("art")\nregion = Rect2({128*x}, {128*row}, 128, 128)\nfilter_clip = true')
            cells.append(seen[key])
        assert len(seen) == 4 and cells[2] == cells[4], (role,direction)
        for name, slots, fps in [(idle,cells[:1],1), (walk,cells[1:],8)]:
            frames = ', '.join('{"duration": 1.0, "texture": SubResource("'+slot+'")}' for slot in slots)
            clips.append('{"frames": ['+frames+'], "loop": true, "name": &"'+name+'", "speed": '+str(fps)+'.0}')
    blocks += ['[sub_resource type="SpriteFrames" id="bank"]\nanimations = ['+',\n'.join(clips)+']',
               '[resource]\nscript = ExtResource("look")\nframes = SubResource("bank")\neight_directions = true\ntexture_density = 0.5']
    return role, atlas, '\n\n'.join(blocks)+'\n'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("archive", type=Path)
    args = parser.parse_args()
    with ZipFile(args.archive) as archive:
        assert archive.testzip() is None
        manifest = json.loads(archive.read("asset_manifest.json"))
        assert manifest["frame_size"] == [256,256] and manifest["reference_height"] == 224
        assert manifest["foot_pivot"] == [0.5,0.94] and manifest["directions"] == DIRECTIONS
        assert sorted(c["id"] for c in manifest["characters"]) == sorted(ROSTER)
        used = set()
        outputs = [convert(archive, c, used) for c in manifest["characters"]]
        assert used == {p for p in archive.namelist() if p.endswith(".png")}
    art = ROOT / "assets/premium/customers"
    data = ROOT / "resources/characters/customers"
    art.mkdir(parents=True, exist_ok=True)
    data.mkdir(parents=True, exist_ok=True)
    for role, atlas, resource in outputs:
        atlas.save(art / (role+".webp"), lossless=True, method=4)
        (data / (role+".tres")).write_text(resource, encoding="utf8")
    print(len(used), "validated PNGs;", len(outputs), "customer atlases")


if __name__ == "__main__":
    main()
