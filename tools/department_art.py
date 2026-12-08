"""Prepare clean display decks from the supplied v1 textures. Run at the project root."""
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path("assets/premium")

def read(path):
    return np.asarray(Image.open(ROOT / path).convert("RGBA")).copy()

def face(canvas, source, uv, points):
    transform = cv2.getPerspectiveTransform(np.float32(uv), np.float32(points))
    patch = cv2.warpPerspective(source, transform, (canvas.shape[1], canvas.shape[0]))
    mask = np.zeros(canvas.shape[:2], np.uint8)
    cv2.fillConvexPoly(mask, np.int32(points), 255, cv2.LINE_AA)
    weight = mask[:,:,None].astype(float)/255
    canvas[:] = np.rint(canvas*(1-weight)+patch*weight).astype(np.uint8)

def save(data, path):
    data[data[:,:,3]==0,:3] = 0
    Image.fromarray(data).save(ROOT/path, optimize=True)

case = read("shelves/counter_produce.png")
# Keep the oak cabinet and metal frame below the front tray. Build an empty
# sloping deck out of the boards on the original shelving unit.
mask = np.zeros(case.shape[:2],np.uint8)
cv2.fillPoly(mask,[np.int32([(3,83),(43,47),(212,86),(216,88),(216,144),(179,185),(7,154)])],255,cv2.LINE_AA)
case[:,:,3] = np.minimum(case[:,:,3],mask)
wood = read("shelves/shelf_empty.png")
face(case,wood,[(23,48),(108,12),(143,30),(56,71)],[(8,84),(43,49),(211,87),(177,122)])
# Divider strips use the source's wood front lip.
for t in [0.33,0.66]:
    x,y = round(8+169*t),round(84+38*t)
    face(case,wood,[(55,76),(129,46),(129,49),(55,79)],[(x,y),(x+34,y-34),(x+37,y-34),(x+3,y+1)])
save(case,"shelves/produce_empty.png")

freezer = read("refrigerators/freezer_chest_blue.png")
liner = read("refrigerators/fridge_dairy.png")
face(freezer,liner,[(95,72),(118,58),(118,147),(95,165)],[(22,57),(58,19),(98,30),(67,69)])
face(freezer,liner,[(95,72),(118,58),(118,147),(95,165)],[(73,70),(103,32),(146,43),(114,82)])
save(freezer,"refrigerators/freezer_empty.png")
facade=Image.open(ROOT/"decorations/storefront_market_rush.png")
lamp = facade.crop((16,109,43,151)).convert("RGBA")
mask = Image.new("L",(108,168))
points = [(3,9),(8,6),(10,3),(12,1),(16,1),(19,4),(21,7),(25,9),(23,12),(22,30),(20,37),(15,40),(8,38),(6,34),(4,14)]
ImageDraw.Draw(mask).polygon([(x*4,y*4) for x,y in points], fill=255)
lamp.putalpha(mask.resize(lamp.size,Image.Resampling.LANCZOS))
save(np.asarray(lamp).copy(),"decorations/porch_light.png")
