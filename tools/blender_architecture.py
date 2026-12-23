"""Blender 5.3, factory startup, run from the repository root.
Coordinates on each panel run right and up. Depth is positive toward the camera.
The camera sees a 512 x 320 workbench at two texels per design unit.
"""
import bpy
from pathlib import Path
from math import sin, cos, radians, pi
import sys

out = Path(sys.argv[-1]).absolute()
out.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 16
scene.cycles.use_denoising = True
scene.render.resolution_x, scene.render.resolution_y = 1024, 640
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.render.image_settings.color_mode = 'RGBA'
scene.view_settings.view_transform = 'Standard'
scene.world = bpy.data.worlds.new('Fill')
scene.world.color = (.54, .52, .53)
bpy.ops.object.camera_add(location=(256, 160, 800))
scene.camera = bpy.context.object
scene.camera.data.type = 'ORTHO'
scene.camera.data.ortho_scale = 512
scene.camera.data.clip_end = 1800
for angle, power in [((31, -32, 0), 2.25), ((-15, 39, 0), .76)]:
    bpy.ops.object.light_add(type='SUN', rotation=tuple(map(radians, angle)))
    light = bpy.context.object
    light.data.energy = power
    light.data.angle = .28

font = bpy.data.fonts.load(str(Path("assets/fonts/Nunito.ttf").absolute()))
font.pack()
bpy.data.texts.new('Nunito - OFL.txt').write(Path('assets/fonts/OFL.txt').read_text(encoding='utf8'))
palette = {}
fir, pine, mint = '123d41', '087466', '16ad88'
gold, honey, maple, oak, cocoa = 'ffbe46', 'ee8d33', 'c8652b', '873c23', '462324'
ivory, cream, rust, red = 'fff5d6', 'ffda99', 'aa2e28', 'f64533'
shadow, blue, sky, lime = '163449', '398fa9', '92e4ed', '9ad732'
groups = {}


def group(name, x, y, height):
    global root
    root = bpy.data.objects.new(name, None)
    scene.collection.objects.link(root)
    root.location = (x, 320-y-height, 0)
    groups[name] = root


def finish(ob, color):
    if color not in palette:
        mat = bpy.data.materials.new(color)
        params = mat.node_tree.nodes.get('Principled BSDF').inputs
        params['Base Color'].default_value = tuple((v/255)**2.2 for v in bytes.fromhex(color)) + (1,)
        params['Roughness'].default_value = .33
        params['Specular IOR Level'].default_value = .22
        palette[color] = mat
    ob.data.materials.append(palette[color])
    ob.parent = root
    return ob


def box(x, y, z, w, h, d, color, bevel=1, turn=0):
    mesh = bpy.data.meshes.new('Millwork')
    mesh.from_pydata([(i*w/2,j*h/2,k*d/2) for k in [-1,1] for j in [-1,1] for i in [-1,1]],[],
                      [(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)])
    ob = bpy.data.objects.new('Panel', mesh)
    scene.collection.objects.link(ob)
    ob.location = x, y, z
    ob.rotation_euler.z = radians(turn)
    if bevel:
        mod = ob.modifiers.new('Soft corners','BEVEL')
        mod.width = min(bevel,.49*min(w,h,d))
        mod.segments = 4
        ob.modifiers.new('Normals','WEIGHTED_NORMAL')
    return finish(ob, color)


def oval(x,y,z,w,h,d,color,turn=0):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, location=(x,y,z))
    ob = bpy.context.object
    ob.scale = w/2,h/2,d/2
    ob.rotation_euler.z = radians(turn)
    for p in ob.data.polygons:
        p.use_smooth = True
    return finish(ob,color)


def mark(word,x,y,z,width,height,color):
    curve = bpy.data.curves.new(word, 'FONT')
    curve.font, curve.body = font, word
    curve.align_x = curve.align_y = 'CENTER'
    curve.size = 26
    curve.extrude, curve.bevel_depth = 1,.93
    curve.space_character = 1.1
    ob = bpy.data.objects.new(word,curve)
    scene.collection.objects.link(ob)
    ob.location = x,y,z
    bpy.context.view_layer.update()
    ob.scale = (width/ob.dimensions.x, height/ob.dimensions.y, 1)
    finish(ob,color)


def cart(x,y,z):
    for a in [-1,1]:
        oval(x+a*7,y-10,z,6,6,4,gold)
        box(x+a*11,y+2,z,3,15,3,gold,1,-13*a)
        box(x+a*4,y+2,z,2,13,3,gold)
    for v,w in [(-4,21),(3,23),(9,29)]:
        box(x,y+v,z,w,3,3,gold)
    box(x-14,y+10,z,3,11,3,gold,1,23)
    oval(x+1,y+14,z-1,13,13,7,red)
    oval(x+6,y+21,z,10,5,4,lime,28)


def panes(x,y,w,h):
    box(x,y,1,w,h,3,shadow,1.4)
    box(x,y,2.5,w-5,h-5,2,blue)
    box(x,y-2,3.6,w-7,h-10,1,'68cee3')
    for dx,size in [(-4,6),(3,2)]:
        box(x+dx,y-1,4.25,size,(h-9)*1.04,.3,sky,.12,-21)


def sconce(x,y):
    box(x,y,3,10,23,5,fir,2)
    oval(x,y,7,10,15,8,'ffea83')
    for dy in [-8,8]:
        box(x,y+dy,7,12,4,10,honey,1.6)
    oval(x,y+11,6,5,5,4,cocoa)


def skirting():
    box(80,13,3,160,26,5,oak)
    for i in range(16):
        box(5+10*i,14,6,9.7,19,2,maple if i%3 else 'bc5928')
    for y,h,c in [(3,6,fir),(23,4,honey),(26,3,gold)]:
        box(80,y,7,160,h,4,c)


def cap():
    for y,h,c in [(89,9,pine),(94,5,fir),(97,5,honey),(99,2,cream)]:
        box(80,y,4,160,h,7,c)
    for x in (4,156):
        box(x,46,5,8,92,7,fir,1.6)
        box(x,46,9,3,88,2,pine)
        for y in [7,82]:
            box(x,y,8,8,5,6,gold)


group("Conservatory",4,4,100)
box(80,50,-2,160,100,4,fir)
for x in [28,80,132]:
    panes(x,54,51,71)
    box(x,63,6,50,4,4,fir)
    box(x,64,8,50,1,1,cream)
skirting()
cap()

group("Cafe wall",172,4,100)
box(80,50,-1,160,100,3,cream)
for i in range(8):
    box(10+20*i,55,1,19.7,63,1,'ffe2ac' if i%2 else 'ffe8bf',.4)
skirting()
cap()
box(77.5,66,2,101,28,4,oak,2)
for x in [53.5,100.5]:
    panes(x,66,46,23)
box(77,53,6,104,5,6,honey,2)
box(77,55,8,103,2,3,cream)
sconce(17,57)
sconce(139,57)

group("Goods entrance",340,4,100)
box(80,50,-2,160,100,4,'ffe5ae')
skirting()
cap()
box(80,41,9,109,82,7,fir,3)
for i in range(9):
    box(80,5+i*8,13,96,7.7,4,'7392a0',1.7)
    box(80,7+i*8,15,95,1,1,'acc9ca')
box(80,6,16,96,10,4,shadow)
box(80,80,14,112,12,8,pine,3)
for x in [31,129]:
    box(x,34,16,7,62,5,honey)
    for h in range(10,66,10):
        box(x,h,19,7,5,2,cocoa,1,-23)
    sconce(16 if x==31 else 144,55)

group("Scallop awning",4,112,40)
for i in range(10):
    x = 8+i*16
    color = red if i%2==0 else ivory
    oval(x,10,9,16,18,5,rust if i%2==0 else honey)
    oval(x,11,11,16,17,5,color)
    box(x,14,10,16,9,6,color,1.2)
    box(x,27,6,16.1,24,8,color,1.6).rotation_euler.x = -.36
    box(x,17,13,16,3,3,'ff7955' if i%2==0 else 'fffbe7')
box(80,38,3,160,3,5,oak)

group("Marquee",172,112,64)
box(102,29,1,196,48,14,fir,6)
box(102,31,5,194,47,12,gold,5)
box(102,31,8,189,42,10,pine,5)
box(102,31,12,185,39,8,'0d6055',4)
oval(29,31,13,58,59,10,fir)
oval(29,32,16,55,57,9,gold)
oval(29,32,18,50,52,8,pine)
cart(29,29,24)
for word,x,w,c in [('MARKET',96,71,ivory),('RUSH',163,49,gold)]:
    mark(word,x,28,17,w,23,fir)
    mark(word,x,31,19,w,23,c)
for x in [61,191]:
    for y in [15,47]:
        oval(x,y,17,3,3,2,cream)

group("Sliding pair",4,162,70)
for x,side in [(37.5,1),(112.5,-1)]:
    panes(x,35,75,70)
    box(x,6,6,74,9,4,pine)
    box(x,24,6,74,5,3,ivory)
    box(x,25,8,74,3,2,mint)
    box(x+side*29,33,8,4,21,5,gold,2)
    for d in [-1,1]:
        box(x-side*4,38+d*3,7,10,3,3,ivory,1,side*d*40)

group("Window garden",162,185,30)
box(80,7,8,150,14,12,oak,3)
box(80,8,13,146,9,6,maple,2)
box(80,12,16,148,3,3,honey)
for i in range(17):
    x = 9+i*8.8
    for a in [-1,1]:
        oval(x+3*a,17+2*sin(i*2),10,10,17,7,lime if (i+a)%3 else '229a48',-a*42)
    if i%2:
        for j in range(5):
            oval(x+3*cos(j*1.257),19+3*sin(j*1.257),15,5,5,4,ivory if i%3 else 'ff4773')
        oval(x,19,17,4,4,4,gold)

group("Threshold",4,243,70)
box(80,35,0,158,68,8,fir,4)
box(80,35,3,153,63,6,gold,3)
box(80,35,5,149,59,4,pine,2)
for i in range(26):
    box(10+5.6*i,35,7,1,54,1,'128676',.3)
cart(80,31,12)
for x in (26,134):
    for d in [-1,1]:
        box(x+d*5,36,9,16,5,3,ivory,1,-d*32)

group("Aisle tablet",174,242,70)
box(80,35,0,156,43,12,oak,5)
box(80,36,4,154,42,10,gold,5)
box(80,36,7,148,36,9,pine,4)
for x in [11,149]:
    oval(x,36,12,5,5,3,cream)

group("Orchard frieze",344,244,70)
box(78,35,0,152,60,8,oak,4)
box(78,36,4,150,57,7,honey,3)
box(78,36,7,144,52,6,ivory,3)
box(78,36,10,138,46,3,'53babc')
oval(50,38,12,32,32,3,gold)
for x in (38,112):
    oval(x,23,13,57,17,5,'4aab63',3)
    oval(x+4,19,14,53,12,5,pine)
for i,(x,y,c) in enumerate([(32,26,'ffb527'),(74,33,red),(113,31,'ff8a1f')]):
    oval(x-5,y,17,25,29,9,c,25)
    oval(x+5,y,17,25,29,9,c,-25)
    oval(x-7,y+5,21,5,8,3,'ffdc83',-28)
    oval(x+6,y+16,18,18,8,5,'549b24',33)
    oval(x-4,y+16,18,13,6,5,lime,-22)

group("Receiving cart",382,112,122)
# Local axes on the cart are width, depth and height. Orthographic projection.
root.location = (444, 320-112-122+15, 0)
root.rotation_mode = 'ZXY'
root.rotation_euler = (radians(-64),0,radians(18))
for x in [-44,44]:
    for y in [-18,18]:
        oval(x,y,5,12,10,11,shadow)
        box(x,y,11,9,9,10,gold)
        box(x,y,33,7,7,47,pine,2)
        box(x,y,45,8,8,5,gold,2)
for z in (14,55):
    box(0,0,z,104,46,9,fir,3)
    box(0,0,z+3,103,45,7,honey,2)
    for j in range(4):
        box(0,-16.5+11*j,z+7,100,10.6,2,cream if j%2 else 'ffc071')
    box(0,-23,z+1,98,3,6,maple,1)
box(0,19,36,91,4,30,oak)
for i in range(9):
    box(-40+i*10,16,36,9.5,3,29,maple)
for side in [-1,1]:
    for h in [31,40]:
        box(side*45,0,h,4,34,4,mint)
    for z in [20,46]:
        oval(side*44,-22,z,4,4,4,gold)

group("Inlaid border",164,220,16)
box(80,8,0,160,16,2,'dba778',.3)
for y in (2,14):
    box(80,y,2,160,2,1,ivory,.25)
box(80,8,2,160,8,1,'eec790',.25)
for x in (20,60,100,140):
    box(x,8,3,8,8,1,ivory,.4,45)
    box(x,8,4,5,5,1,'6faba2',.3,45)

group("Copper lantern",328,181,54)
box(18,30,1,5,40,5,cocoa)
box(18,43,2,13,6,7,gold)
oval(18,22,5,19,28,11,ivory)
oval(18,21,9,12,19,6,'ffcc53')
for x in (9,27):
    box(x,22,8,3,22,4,oak)
for y in (9,35):
    box(18,y,8,26,6,9,fir,2)
    box(18,y+2,13,24,2,2,gold)
oval(18,5,7,7,7,6,honey)

scene.render.filepath = str(out / 'architecture.png')
bpy.ops.wm.save_as_mainfile(filepath=str(out / 'MarketRush-Kit.blend'))
bpy.ops.render.render(write_still=True)

# A second, editable scene for checking the initial store's massing. Keep
# meshes linked to the original modules. No part of this view ships as a backdrop.
from mathutils import Vector

parts = {k: list(g.children) for k,g in groups.items()}
kit = scene
kit.name = "01 | Game atlas"
scene = bpy.data.scenes.new("02 | First shop")
scene.world = kit.world
bpy.context.window.scene = scene


def install(name, pos, width, angle=0, height=1):
    parent = bpy.data.objects.new(name, None)
    scene.collection.objects.link(parent)
    parent.location = pos
    parent.rotation_euler = (pi/2, 0, radians(angle))
    parent.scale = width, height, .5
    for part in parts[name]:
        linked = part.copy()
        scene.collection.objects.link(linked)
        linked.parent = parent
    return parent


group("Floor",0,0,0)
root.location = (0,0,0)
box(378,468,-10,756,936,20,oak,5)
for row in range(13):
    for col in range(12):
        box(31.5+63*col,36+72*row,0,62.9,71.9,3,cream if (row+col)%2 else 'ffdfb5',.7)
for i in range(4):
    install("Goods entrance" if i==0 else "Cafe wall", (189*i,936,0),189/160)
    install("Cafe wall",(756,936-234*i,0),234/160,-90)
    install("Conservatory",(0,936-234*i,0),234/160,-90)
for i,(a,b) in enumerate(zip([0,109,265,429,593],[109,265,429,593,756])):
    if i==1:
        install("Sliding pair",(a,0,0),(b-a)/150,0,1.1)
        install("Marquee",(a-19,-8,85),194/202)
    else:
        install("Conservatory",(a,0,0),(b-a)/160)
        if i>1:
            install("Window garden",(a+6,-8,13),(b-a-12)/160)
    install("Scallop awning",(a,-25,58),(b-a)/160).rotation_euler.x = radians(53)
install("Threshold",(112,4,2),150/160).rotation_euler.x = 0
for y in (206,442):
    cart_unit = install("Receiving cart",(123,936-y+32,2),1)
    cart_unit.rotation_euler.x = 0
    cart_unit.scale.z = 1

# Layout studies only. The interactive stock, checkout and landscaping use
# the existing detailed game art at these stations. No filled rack is exported.
def study(name, x, y):
    group("Study | "+name,0,0,0)
    root.location = x,936-y,2


for index,(x,y) in enumerate([(522,206),(490,442)]):
    study(["Bakery","Dairy"][index],x,y)
    frame = oak if index==0 else shadow
    edge = honey if index==0 else blue
    box(0,32,9,148,68,18,frame,4)
    box(0,61,83,148,10,146,frame,5)
    box(0,54,83,132,6,135,oak if not index else blue,2)
    for side in [-1,1]:
        box(69*side,32,80,12,68,146,edge,4)
        box(69*side,-2,80,5,3,139,cream,1)
    for tier in range(3):
        z = 21+tier*43
        box(0,27,z,138,59,7,edge,3)
        box(0,-2,z+2,133,3,4,cream)
        for n in range(4):
            cx = -46+31*n
            if index==0:
                oval(cx,22,z+14,27,41,21,honey)
                for j in [-1,0,1]:
                    oval(cx,22+j*8,z+24-abs(j),17,3,3,cream,18)
            else:
                box(cx,22,z+19,21,23,32,ivory,3)
                box(cx,22,z+32,22,24,8,blue,2)
                oval(cx,10,z+17,13,4,14,'2895d9')
    box(0,30,154,151,71,14,edge,6)
    oval(0,-5,153,61,9,33,frame)
    if index==0:
        oval(0,-11,153,30,6,14,cream,18)
    else:
        for angle in (0,60,-60):
            box(0,-11,153,28,3,3,ivory).rotation_euler.y = radians(angle)

study("Register",475,714)
box(0,32,35,157,62,67,oak,6)
box(0,32,12,161,65,15,fir,4)
box(0,32,69,169,72,11,cream,5)
box(-20,32,76,119,63,7,shadow,3)
box(20,28,91,10,10,29,fir,3)
box(20,28,109,53,10,34,fir,4)
box(20,22,109,46,3,26,blue,2)
box(-5,-3,41,45,8,31,pine,4)
for x in (-128,-71):
    oval(x,1,6,24,24,12,gold)
    box(x,1,32,5,5,56,gold,2)
    oval(x,1,61,14,14,14,gold)
box(-99,1,49,55,5,6,red,2)
study("Curb",0,936)
box(378,-89,-15,986,177,18,shadow,4)
box(378,-39,-4,974,78,10,cream,2)
for x in (45,711):
    box(x,-43,21,59,56,42,oak,6)
    box(x,-43,41,63,60,10,honey,4)
    box(x,-43,75,14,14,69,maple,3)
    for j in range(7):
        a = j*pi/3
        oval(x+27*cos(a),-43+23*sin(a),116+7*(j%2),67,69,67,
             ['379349','5ab43a','82c93d'][j%3])
    oval(x,-43,146,74,74,66,lime)
for y in (-96,-125,-154):
    box(187,y,-5,104,16,2,ivory)
for x in (95,281):
    box(x,-52,18,12,12,40,fir,3)
    box(x,-52,31,13,13,8,gold)
for obj in kit.objects:
    if obj.type=='LIGHT':
        scene.collection.objects.link(obj)
bpy.ops.object.camera_add(location=(-590,-1320,1700))
scene.camera = bpy.context.object
scene.camera.rotation_euler = (Vector((378,468,30))-scene.camera.location).to_track_quat('-Z','Y').to_euler()
scene.camera.data.type = 'ORTHO'
scene.camera.data.ortho_scale = 1310
scene.camera.data.clip_end = 5000
scene.render.engine = 'CYCLES'
scene.cycles.samples = 5
scene.cycles.use_denoising = True
scene.render.resolution_x = scene.render.resolution_y = 960
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = 'Standard'
scene.render.filepath = str(out / 'shop-model.png')
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.clip_end = 10000
        area.spaces.active.region_3d.view_perspective = 'CAMERA'
        area.spaces.active.shading.color_type = 'MATERIAL'
for material in palette.values():
    material.diffuse_color = material.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value
scene.world = kit.world.copy()
scene.world.color = (.30,.46,.50)
bpy.ops.wm.save_as_mainfile(filepath=str(out / 'MarketRush-Architecture.blend'))
bpy.ops.render.render(write_still=True)
