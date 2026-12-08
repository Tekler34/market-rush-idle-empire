"""Bake a four-contact gait for the normalized, painted character cutouts."""
from pathlib import Path
import math
from PIL import Image

ART = Path(__file__).resolve().parents[1] / "assets/art"
CELL = 128


def source_point(x, y, phase):
    # Inverse mesh. Anchor the torso, shift shoulders against the pelvis and
    # lift one boot at a time. Coordinates are relative to the shared foot baseline.
    leg = max(0, min(1, (y-66)/50))
    side = math.tanh((x-64)/7)
    swing = math.sin(phase) * side
    shoulder = math.exp(-((y-68)/18)**2)
    return (x - leg * side * math.sin(phase)*2.1 - shoulder*math.sin(phase)*0.8,
            y + leg * max(0,swing)*4.6)


def stride(sprite, phase):
    mesh = []
    for y in range(0,128,8):
        for x in range(0,128,8):
            points = [(x,y),(x,y+8),(x+8,y+8),(x+8,y)]
            mesh.append(((x,y,x+8,y+8),tuple(v for pt in points for v in source_point(*pt,phase))))
    return sprite.transform((CELL,CELL),Image.Transform.MESH,mesh,Image.Resampling.BICUBIC)


if __name__ == "__main__":
    page = Image.new("RGBA",(16*CELL,7*CELL))
    index = 0
    for group, count in [("people",16),("outfits",8),("poses",4)]:
        sheet = Image.open(ART/(group+".webp")).convert("RGBA")
        for i in range(count):
            x,y = i%4*224,i//4*224
            sprite = sheet.crop((x,y,x+224,y+224)).resize((CELL,CELL),Image.Resampling.LANCZOS)
            for frame in range(4):
                tile = index*4+frame
                page.alpha_composite(stride(sprite,frame*math.pi/2),(tile%16*CELL,tile//16*CELL))
            index += 1
    page.save(ART/"stride.webp",quality=93,method=6)
