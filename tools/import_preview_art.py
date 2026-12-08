"""Extract supplied artwork. Usage: python tools/import_preview_art.py V1_FOLDER V2_PNG
Requires Pillow, NumPy and OpenCV for this build tool only. Run from the project root.
"""
from pathlib import Path
import hashlib
import json
import shutil
import sys

import cv2
import numpy as np
from PIL import Image, ImageDraw

pack, source = map(Path, sys.argv[1:3])
dest = Path("assets/premium")
provenance = []
def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def save(img, path, origin):
    path = dest / path
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, optimize=True)
    provenance.append({"path": path.as_posix(), "size": list(img.size), "source": origin, "sha256": digest(path)})

manifest = json.loads((pack/"asset_manifest.json").read_text(encoding="utf-8-sig"))
assets = {}
groups = {"floor_tiles":"floors","architecture":"walls","shelving":"shelves","refrigeration":"refrigerators",
          "checkout":"checkout","logistics":"delivery","food_counters":"shelves"}
for row in manifest["assets"]:
    file = pack/row["path"]
    assert digest(file) == row["sha256"]
    image = Image.open(file)
    assert image.mode == "RGBA" and list(image.getchannel("A").getbbox()) == row["alpha_bounds_px"]
    assets[row["id"]] = image
    save(image, f"{groups.get(row['category'],'decorations')}/{row['id']}.png", "v1/"+row["id"])

data = np.array(Image.open(source))
assert data.shape == (1024,1536,4)
alpha = data[:,:,3]
_, labels, stats, _ = cv2.connectedComponentsWithStats((alpha >= 130).astype("uint8"))
# Shelf facings represent single units. Trays and boxes have separate roles at receiving.
# Top-left seeds refer to the original illustration. Captions below the small sprites are excluded.
spots = {
 "bread":[(21,65),(175,24),(366,62),(430,41),(248,49)],
 "milk":[(601,42),(537,40),(807,58),(893,40),(669,40)],
 "eggs":[(1007,43),(1103,56),(1346,60),(1427,42),(1215,37)],
 "fruit":[(22,179),(205,182),(426,193),(510,175),(296,180)],
 "vegetables":[(638,191),(731,181),(1198,192),(1312,178),(941,186)],
 "chocolate":[(105,321),(182,322),(401,336),(472,313),(265,322)],
 "water":[(590,316),(649,295),(832,335),(909,314),(721,320)],
 "juice":[(1006,316),(1073,316),(1348,335),(1428,309),(1211,320)],
 "coffee":[(19,453),(104,462),(362,484),(428,463),(236,472)],
 "frozen":[(674,475),(200,918),(850,483),(919,462),(748,469)],
 "electronics":[(1012,476),(1098,480),(1368,483),(1441,462),(1233,470)]}
for name, marks in spots.items():
    for role,(x,y) in zip(["shelf","carry","icons","crates","trays"],marks):
        candidates = [i for i,(xx,yy,w,h,a) in enumerate(stats) if i and a>700 and abs(xx-x)+abs(yy-y)<3]
        assert len(candidates)==1, (name,role)
        i = candidates[0]
        x,y,w,h,_ = map(int,stats[i])
        roi = np.s_[y-3:y+h+3,x-3:x+w+3]
        cut = data[roi].copy()
        mask = cv2.dilate((labels[roi]==i).astype("uint8"),cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(5,5)))
        cut[:,:,3] = np.clip((cut[:,:,3].astype(float)-8)*255/240,0,255).round().astype("uint8")*mask
        cut[cut[:,:,3]==0,:3]=0
        result = Image.fromarray(cut)
        result = result.crop(result.getchannel("A").getbbox())
        padded = Image.new("RGBA",(result.width+6,result.height+6))
        padded.paste(result,(3,3))
        save(padded,f"products/{role}/{name}.png", f"v2/{x},{y},{w},{h}")

# Unwrap the supplied tile top into ground coordinates, excluding its vertical skirt.
for name in ["cream","wood","stone","hazard"]:
    tile = np.array(assets["tile_"+name])
    corners = np.float32([[7,56],[88,6],[169,56],[88,106]])
    square = np.float32([[0,0],[127,0],[127,127],[0,127]])
    mapped = cv2.warpPerspective(tile,cv2.getPerspectiveTransform(corners,square),(128,128))
    save(Image.fromarray(mapped[:,:,:3]),f"floors/surface_{name}.png","v1/tile_"+name+" (rectified face)")

# Lift the bakery's arched wood sign onto the empty three-board unit.
rack = Image.new("RGBA",(164,243))
rack.alpha_composite(assets["shelf_empty"], (0,39))
bakery = assets["shelf_bakery"]
mask = Image.new("L", bakery.size)
ImageDraw.Draw(mask).polygon([(35,44),(39,27),(47,17),(64,9),(81,5),(99,5),(112,9),(125,18),(129,31),(126,40),(41,70)], fill=255)
badge = Image.new("RGBA",bakery.size)
badge.paste(bakery,(0,0),mask)
rack.alpha_composite(badge,(4,0))
save(rack,"shelves/bakery_empty.png","v1/shelf_empty + shelf_bakery crest")

# Transplant the fridge's own shaded metal into the glazed compartment.
# Preserve its three metal shelf lips using clean shelf-edge samples from the source.
cold = np.array(assets["fridge_dairy"])
def transplant(src, dst):
    quad=np.float32(src); target=np.float32(dst)
    patch=cv2.warpPerspective(np.array(assets["fridge_dairy"]),cv2.getPerspectiveTransform(quad,target), (cold.shape[1],cold.shape[0]))
    mask=np.zeros(cold.shape[:2],np.uint8)
    cv2.fillConvexPoly(mask,np.int32(target),255,cv2.LINE_AA)
    f=mask[:,:,None].astype(float)/255
    cold[:]=np.rint(cold*(1-f)+patch*f).astype(np.uint8)
transplant([(97,70),(119,56),(119,159),(97,178)],[(18,58),(82,75),(82,188),(18,170)])
for dy in [0,39,77]:
    transplant([(20,170),(80,186),(80,188),(20,173)],[(18,91+dy),(82,108+dy),(82,111+dy),(18,94+dy)])
save(Image.fromarray(cold).transpose(Image.Transpose.FLIP_LEFT_RIGHT),"refrigerators/dairy_empty.png","v1/fridge_dairy (clean inset, mirrored)")
record = {"v2_sha256":digest(source),"files":provenance}
Path("docs/premium_sources.json").write_text(json.dumps(record,indent=2)+"\n",encoding="utf-8")
