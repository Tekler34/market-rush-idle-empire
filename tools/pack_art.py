"""Normalize transparent source sheets into padded Godot atlas regions (Pillow)."""
from pathlib import Path
import argparse
from PIL import Image, ImageOps, ImageDraw, ImageFilter

SETS = {
    "poses": ("front back side rear pickup fill scan celebrate",2,224),
    "decor": ("herbs citrus festival marquee desk trolley baskets bin lamps switch receipt flowerstall",3,224),
    "people": ("keeper cashier stocker warehouse manager regular impatient bargain vip millionaire influencer bulk mischief confused golden robot", 4, 224),
    "goods": ("bread milk eggs fruit vegetables chocolate water juice coffee frozen electronics basket", 3, 128),
    "fixtures": ("bakery dairy produce freezer shelf register crates_mixed crates_milk crates_bread cart chicken citrus", 3, 224),
    "outfits": ("classic baker garden courier berry midnight golden director", 2, 224),
    "badges": ("sales units revenue profit employees upgrades expansions products happy vip rare events auto chicken golden offline", 4, 144),
}

def cell_bounds(image, cols, rows):
    # Choose the least occupied scanline near each grid boundary.
    mask = image.getchannel("A").point(lambda a: 255 if a > 112 else 0)
    def seams(horizontal, count):
        length = mask.height if horizontal else mask.width
        scores = mask.resize((1,length) if horizontal else (length,1), Image.Resampling.BOX)
        values = list(scores.getdata())
        cuts = [0]
        for index in range(1,count):
            mid = round(length * index / count)
            radius = max(2,round(length/count*0.09))
            cuts.append(min(range(mid-radius, mid+radius+1),key=lambda x:(values[x],abs(mid-x))))
        return cuts+[length]
    return seams(False,cols), seams(True,rows)

def pack(sheet, group, output):
    names, rows, size = SETS[group]
    image = Image.open(sheet).convert("RGBA")
    if image.getchannel("A").getextrema()[0] != 0:
        raise ValueError("A transparent source sheet is required")
    xs, ys = cell_bounds(image,4,rows)
    atlas = Image.new("RGBA",(4*size,rows*size))
    folder = output/group
    folder.mkdir(parents=True,exist_ok=True)
    for i,name in enumerate(names.split()):
        col,row = i%4,i//4
        item = image.crop((xs[col],ys[row],xs[col+1],ys[row+1]))
        # Remove fragments of an adjacent silhouette, retaining a soft alpha edge.
        mask = item.getchannel("A").resize((72,72)).point(lambda a:255 if a>64 else 0)
        seed = min(((x,y) for y in range(72) for x in range(72) if mask.getpixel((x,y))==255),
                   key=lambda p:(p[0]-36)**2+(p[1]-36)**2)
        ImageDraw.floodfill(mask,seed,128)
        mask = mask.point(lambda a:255 if a==128 else 0).filter(ImageFilter.MaxFilter(5)).resize(item.size)
        from PIL import ImageChops
        item.putalpha(ImageChops.multiply(item.getchannel("A"),mask))
        item = item.crop(item.getbbox())
        item.thumbnail((size-12,size-12),Image.Resampling.LANCZOS)
        left = (size-item.width)//2
        top = size-6-item.height if group in ("people","outfits","poses") else (size-item.height)//2
        atlas.alpha_composite(item,(col*size+left,row*size+top))
        resource = ('[gd_resource type="AtlasTexture" load_steps=2 format=3]\n'
                    '[ext_resource type="Texture2D" path="res://assets/art/%s.webp" id="1"]\n'
                    '[resource]\natlas = ExtResource("1")\nregion = Rect2(%d, %d, %d, %d)\nfilter_clip = true\n')
        (folder/(name+".tres")).write_text(resource % (group,col*size,row*size,size,size),encoding="utf-8")
    atlas.save(output/(group+".webp"),quality=94,method=6)

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("group",choices=SETS)
    parser.add_argument("sheet",type=Path)
    args = parser.parse_args()
    pack(args.sheet,args.group,Path(__file__).resolve().parents[1]/"assets/art")
