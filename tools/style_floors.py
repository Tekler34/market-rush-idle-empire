"""Print themed tile inlays over the five original painted floor plates."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parents[1] / "assets/art"
INKS = {
    "garden": ("#366658", "#d3e6a7", (74, 124, 85, 95)),
    "luxury": ("#78401e", "#ffeac4", (167, 114, 45, 122)),
    "neon": ("#173648", "#9cb7c1", (117, 226, 206, 160)),
}


def finish(image, name):
    dark, light, ink = INKS[name]
    base = image.convert("RGB")
    toning = ImageOps.colorize(ImageOps.grayscale(base), dark, light)
    result = Image.blend(base, toning, 0.72 if name == "neon" else 0.36)
    overlay = Image.new("RGBA", base.size)
    d = ImageDraw.Draw(overlay)
    for y in range(152, 651, 66):
        for x in range(39 if (y-152)//66%2 else 72, 654, 99):
            if name == "garden":
                d.polygon([(x-5,y+2),(x-4,y-5),(x+4,y-5),(x+2,y)],fill=ink)
                d.line((x-5,y+2,x+4,y-5),fill=(225,235,188,105),width=1)
            elif name == "luxury":
                d.polygon([(x,y-5),(x+4,y),(x,y+5),(x-4,y)],outline=ink,width=2)
                d.point((x,y),fill=ink)
            else:
                d.line([(x-7,y-4),(x-2,y+1),(x+7,y+1)],fill=ink,width=2)
                d.line([(x+4,y+4),(x+8,y+4)],fill=(244,154,188,175),width=2)
    return Image.alpha_composite(result.convert("RGBA"),overlay).convert("RGB")


if __name__ == "__main__":
    for name in INKS:
        folder = ROOT / "interiors" / name
        folder.mkdir(parents=True, exist_ok=True)
        for i in range(5):
            finish(Image.open(ROOT / f"floor_{i}.webp"),name).save(folder / f"floor_{i}.webp",quality=88)
