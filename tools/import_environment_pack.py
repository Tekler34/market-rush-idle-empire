"""Build the environment atlas from the owner's v6 concept and the approved truck master.
Usage: python tools/import_environment_pack.py path/to/v6.zip path/to/truck.png
"""
import io
import json
import re
import random
import sys
import zipfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageOps

DEST = Path(__file__).resolve().parents[1] / "assets/premium/environment"
DEST.mkdir(parents=True, exist_ok=True)
archive = zipfile.ZipFile(sys.argv[1])
concept = Image.open(io.BytesIO(archive.read("reference/concept.png"))).convert("RGB")
for item in json.loads(archive.read("asset_manifest.json"))["assets"]:
    source = Image.open(io.BytesIO(archive.read(item["path"])))
    source.load()
    assert source.mode == "RGBA" and list(source.size) == item["size"]
    assert source.getchannel("A").getextrema() == (0, 255)

pieces = {}
def rectify(name, corners, size):
    # Pillow QUAD expects TL, BL, BR, TR.
    a,b,c,d = corners
    pieces[name] = concept.transform(size, Image.Transform.QUAD, (*a,*d,*c,*b), Image.Resampling.BICUBIC).convert("RGBA")

rectify("letterboard",[(293,650),(699,785),(695,844),(293,711)],(407,68))
rectify("canvas",[(709,843),(924,916),(902,951),(688,880)],(230,58))
rectify("plaster",[(552,98),(600,113),(599,126),(553,109)],(82,22))
rectify("shutter",[(1010,68),(1037,51),(1037,137),(1010,155)],(60,124))
rectify("clerestory",[(555,116),(640,143),(639,167),(555,141)],(108,36))
rectify("timber",[(431,315),(537,347),(536,363),(431,331)],(110,21))
rectify("stone",[(945,1048),(963,1053),(962,1090),(944,1085)],(20,44))

def isolate(name, origin, points):
    x,y = origin
    pts = [(x+a,y+b) for a,b in points]
    mask = Image.new("L",concept.size)
    ImageDraw.Draw(mask).polygon(pts,fill=255)
    out = concept.convert("RGBA")
    out.putalpha(mask.filter(ImageFilter.GaussianBlur(0.52)))
    pieces[name] = out.crop(out.getbbox())

isolate("blue_car",(58,950),[(10,94),(14,78),(23,66),(37,43),(51,29),(66,18),(83,17),(94,11),(111,12),(138,19),(149,24),(155,33),(157,45),(156,58),(150,74),(144,80),(137,80),(106,113),(99,130),(92,139),(80,141),(68,136),(30,126),(14,117),(8,109)])
isolate("yellow_car",(357,1043),[(11,94),(16,79),(26,65),(42,42),(55,26),(69,17),(80,13),(95,9),(113,11),(133,16),(145,24),(149,36),(148,55),(143,69),(137,78),(130,80),(106,110),(99,129),(91,137),(79,139),(34,128),(13,119),(9,110)])
if len(sys.argv)>2:
    truck = Image.open(sys.argv[2]).convert("RGBA")
    truck = truck.crop(truck.getchannel("A").point(lambda a: 255 if a > 38 else 0).getbbox())
    truck.thumbnail((280,220),Image.Resampling.LANCZOS)
else:
    rect = re.search(r"Rect2\((\d+), (\d+), (\d+), (\d+)\)", (DEST/"delivery_truck.tres").read_text())
    x,y,w,h = map(int,rect.groups())
    truck = Image.open(DEST/"district.png").crop((x,y,x+w,y+h))
pieces["delivery_truck"] = truck

def periodic_sample(box, size):
    sample = concept.crop(box).resize((size//2,size//2),Image.Resampling.BICUBIC)
    row = Image.new("RGB",(size,size//2))
    row.paste(sample,(0,0))
    row.paste(ImageOps.mirror(sample),(size//2,0))
    out = Image.new("RGB",(size,size))
    out.paste(row,(0,0))
    out.paste(ImageOps.flip(row),(0,size//2))
    return out

road = periodic_sample((246,1140,275,1169),96)
road = ImageOps.colorize(ImageOps.grayscale(road), "#343b42", "#929597")
road.save(DEST/"asphalt.png")
walk = periodic_sample((872,1128,885,1141),128)
d = ImageDraw.Draw(walk)
for y in range(0,128,32):
    d.line((0,y,127,y),fill="#9d9185",width=2)
    d.line((0,y+2,127,y+2),fill="#dfd4bd")
    for x in range((y//32%2)*32,128,64):
        d.line((x,y,x,y+31),fill="#a59a89",width=2)
        d.line((x+2,y+2,x+2,y+31),fill="#e0d3bf")
walk.save(DEST/"pavers.png")
rng=random.Random(619)
grass=Image.new("RGB",(128,128),"#81a651")
d=ImageDraw.Draw(grass)
for _ in range(4300):
    x,y=rng.randrange(128),rng.randrange(128)
    d.line((x,y,x+1,y-2),fill=rng.choice(["#87a952","#86ad55","#749c49","#91b25c","#7ca14b"]),width=1)
grass.save(DEST/"lawn.png")

# Build orthographic elevations. The engine projects these independent bays onto
# actual wall edges. Glass transmits the running scene through its alpha channel.
def elevation(window):
    w,h=160,108
    out=Image.new("RGBA",(w,h))
    d=ImageDraw.Draw(out)
    def band(y,height,color):
        d.rectangle((0,y,w-1,y+height-1),fill=color)
    for y in range(h):
        light=(1-y/h)*13
        band(y,1,(int(228+light),int(205+light),int(171+light),255))
    if window:
        for y in range(14,88):
            for x in range(6,w-5):
                glint=(x+y//2)%108
                if glint<7 or 12<glint<15: c=(207,246,248,107)
                else: c=(68+y//3,158+y//4,176+y//4,74)
                out.putpixel((x,y),c)
        for x in [3,77,154]:
            d.rectangle((x,11,x+5,89),fill="#3f5559")
            d.line((x+1,12,x+1,88),fill="#dbd9b9",width=1)
        band(87,4,"#586466")
        band(91,2,"#f5e9ce")
        for y in range(72,86):
            for x in range(9,154):
                if 75<x<84: continue
                out.putpixel((x,y),(105,167,171,78))
        band(44,2,(209,234,225,195))
    else:
        win=pieces["clerestory"].resize((95,26),Image.Resampling.LANCZOS)
        out.alpha_composite(win,(32,19))
        d.line((0,66,159,66),fill="#d9bf99",width=1)
    band(0,3,"#f1e7d0")
    band(3,7,"#336b4d")
    band(10,3,"#234b3c")
    band(94,3,"#e7d7bc")
    band(97,8,"#a88c75")
    band(105,3,"#725e55")
    for x,c in enumerate(["#7d7069","#a39488","#f2e2c8","#fff0d8","#d6c2a9","#b29d88"]):
        d.line((x,12,x,105),fill=c)
    return out
pieces["gallery"]=elevation(True)
pieces["interior_wall"]=elevation(False)
# Atlas regions have gutters. Godot CanvasItem culls the instances independently.
atlas = Image.new("RGBA",(512,512))
x=y=row=2
for name,im in pieces.items():
    w,h=im.size
    if x+w+2>atlas.width:
        x,y,row=2,y+row+4,0
    if y+h+2>atlas.height:
        bigger=Image.new("RGBA",(512,1024))
        bigger.paste(atlas)
        atlas=bigger
    atlas.paste(im,(x,y))
    (DEST/(name+".tres")).write_text(
        '[gd_resource type="AtlasTexture" load_steps=2 format=3]\n'
        '[ext_resource type="Texture2D" path="res://assets/premium/environment/district.png" id="1"]\n'
        f'[resource]\natlas = ExtResource("1")\nregion = Rect2({x}, {y}, {w}, {h})\nfilter_clip = true\n',encoding="utf8")
    x+=w+4
    row=max(row,h)
atlas.crop((0,0,512,y+row+2)).save(DEST/"district.png",optimize=True)
