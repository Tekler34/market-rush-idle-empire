"""Author and bake the nine Market Rush fittings with Blender 5.3.
blender -b --factory-startup --python-exit-code 1 -P tools/blender_fittings.py -- OUTPUT
All models use local Z up and -Y toward shoppers. Export only the transparent
lossless bakes to Godot. The .blend retains the mesh parts and modifiers.
"""
from pathlib import Path
from math import radians, ceil
import sys
import bpy
from mathutils import Vector

out = Path(sys.argv[-1]).absolute()
out.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 18
scene.cycles.use_denoising = True
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.render.image_settings.color_mode = 'RGBA'
scene.view_settings.view_transform = 'Standard'
scene.world = bpy.data.worlds.new('Shop ambient')
scene.world.color = (.55, .54, .61)
bpy.ops.object.camera_add(location=(0, 0, 1000))
camera = scene.camera = bpy.context.object
camera.data.type = 'ORTHO'
camera.data.clip_end = 3000
for angle, power in [((35, -33, 0), 2.35), ((-16, 43, 0), .85), ((71, 59, 0), .7)]:
    bpy.ops.object.light_add(type='SUN', rotation=tuple(map(radians, angle)))
    bpy.context.object.data.energy = power
    bpy.context.object.data.angle = .34

palette, models, notes = {}, [], []
ink, navy, steel, pearl, white = '152339', '204665', '7396ab', 'bad6de', 'f5fff8'
brass, lemon, butter, amber = 'f29526', 'ffcc46', 'fff0ad', 'e56920'
cocoa, oak, cherry, maple, honey = '52232a', '88351d', 'b64820', 'ee8c3a', 'ffbb62'
jade, mint, lime, sea = '047863', '39f1c2', '92d128', '094047'
blue, aqua, ice, lapis = '0460b8', '10b8e0', '8aefff', '153c82'
red, ruby = 'ed3928', '952032'


def start(name, tilt=63, turn=24):
    global root
    root = bpy.data.objects.new(name, None)
    scene.collection.objects.link(root)
    models.append(root)
    root.rotation_mode = 'ZXY'
    root.rotation_euler = radians(-tilt), 0, radians(turn)


def finish(ob, tone, tilt):
    if tone not in palette:
        paint = bpy.data.materials.new(tone)
        rgba = tuple((c/255)**2.2 for c in bytes.fromhex(tone)) + (1,)
        paint.diffuse_color = rgba
        shader = paint.node_tree.nodes['Principled BSDF'].inputs
        shader['Base Color'].default_value = rgba
        shader['Roughness'].default_value = .31
        shader['Specular IOR Level'].default_value = .23
        if tone in (steel, brass, pearl):
            shader['Metallic'].default_value = .35
        if tone in (mint, ice, butter):
            shader['Emission Color'].default_value = rgba
            shader['Emission Strength'].default_value = .46
        palette[tone] = paint
    ob.data.materials.append(palette[tone])
    ob.parent = root
    ob.rotation_euler.y = radians(tilt)
    return ob


def box(x, y, z, w, d, h, tone, bevel=2, tilt=0):
    mesh = bpy.data.meshes.new('Millwork')
    mesh.from_pydata([(i*w/2,j*d/2,k*h/2) for k in (-1,1) for j in (-1,1) for i in (-1,1)], [],
                     [(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)])
    ob = bpy.data.objects.new('Panel', mesh)
    scene.collection.objects.link(ob)
    ob.location = x,y,z
    mod = ob.modifiers.new('Roundover','BEVEL')
    mod.width = min(bevel,.49*min(w,d,h))
    mod.segments = 5
    ob.modifiers.new('Normals','WEIGHTED_NORMAL')
    return finish(ob,tone,tilt)


def bead(x, y, z, w, d, h, tone, tilt=0):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=20, location=(x,y,z))
    ob = bpy.context.object
    ob.scale = w/2,d/2,h/2
    for p in ob.data.polygons:
        p.use_smooth = True
    return finish(ob,tone,tilt)


def crest(y, z, kind):
    bead(0,y,z,77,17,51,brass)
    bead(0,y-3,z,71,18,46,lemon)
    bead(0,y-6,z,65,17,40,cocoa)
    if kind in ('bakery','vitrine'):
        for side in (-1,1):
            for j in range(3):
                bead(6*side,y-15,z-10+7*j,7,5,13,lemon,54*side)
        bead(0,y-15,z+11,7,6,13,butter)
    elif kind == 'gondola':
        bead(0,y-15,z,21,9,30,honey,31)
        bead(0,y-19,z,3,3,25,cocoa,31)
    else:
        for i in (-1,0,1):
            box(i*13,y-16,z,9,6,21,butter if i else amber,3)


def tower(kind):
    start(kind)
    chilled = kind == 'cooler'
    wood = kind in ('bakery','vitrine','gondola')
    deluxe = kind == 'vitrine'
    base, edge, tray, trim, shade = {
        'bakery': (oak,cherry,honey,lemon,cocoa),
        'vitrine': (cocoa,oak,honey,brass,oak),
        'gondola': (sea,jade,maple,honey,cocoa),
        'cooler': (lapis,blue,pearl,ice,navy),
        'endcap': ('492354','883b8e','ffbc67','ffdc75','4d233c')
    }[kind]
    pitch = 53 if chilled else 46
    top = pitch*3+32
    box(0,1,8,208,77,16,ink,7)
    box(0,0,21,221,84,25,base,6)
    box(0,0,29,222,85,5,trim)
    box(0,35,top/2+10,212,12,top-8,shade,5)
    for j in range(11):
        box(j*18-90,28,top/2+12,17,4,top-24,steel if chilled else base,1)
    for s in (-1,1):
        box(s*105,0,top/2+10,13,83,top-9,edge,6)
        box(s*105,-42,top/2+15,10,5,top-18,pearl if chilled else tray,2)
        box(s*105,-44,top/2+16,4,4,top-23,trim,2)
        if chilled:
            box(s*97,-32,top/2+16,3,4,top-30,ice)
            box(s*112,0,top/2+17,5,70,top-29,lapis)
            for i in range(6):
                box(s*115,0,42+i*6,3,48,3,ink)
            box(s*115,0,top-29,4,44,7,aqua)
            box(s*115,0,top-20,4,44,4,ice)
        elif wood:
            for j in range(4):
                box(s*112,j*19-28,top/2+10,4,18,top-19,base if j%2 else edge)
            for z in (30,top-6):
                box(s*114,0,z,5,79,6,brass)
    for level in range(3):
        z = 34+level*pitch
        box(0,-5,z,200,73,9,tray,3)
        box(0,-42,z-2,201,7,11,edge,3)
        box(0,-46,z+1,198,3,4,trim,1)
        for x in (-64,0,64):
            box(x,-46,z-3,18,3,6,white,1)
            box(x-6,-48,z-3,4,2,5,red,1)
    box(0,0,top+9,230,94,29,edge,10)
    box(0,0,top+21,221,83,8,base,4)
    box(0,-47,top,217,6,5,trim)
    if chilled:
        box(0,-47,top+10,205,5,14,base,2)
        for s in (-1,1):
            for j in range(3):
                box(s*(56+13*j),-50,top+10,7,3,12,aqua,1,19)
        for i in range(5):
            box(0,7*i-13,top+25,122,4,2,navy,1)
    else:
        for j in range(11):
            tone = edge if j%2 else (butter if kind=='bakery' else trim)
            box(j*20-100,0,top+22,20,88,10,tone,4)
            box(j*20-100,-45,top+14,20,10,19,tone,5)
        crest(-43,top+32,kind)
        for i in (-1,0,1):
            bead(i*65,-44,top-4,15,12,11,butter)
        if deluxe:
            for s in (-1,1):
                box(s*96,-47,top/2+12,5,6,top-23,pearl)
                bead(s*96,-47,top-7,15,15,15,lemon)
    return [(-97,-37,39+2*pitch),(97,-37,39+2*pitch),(-97,-37,39+pitch),
            (-96,-44,top-4),(96,-44,top-4),(-96,-44,35),(96,-44,35),(0,-50,top+10)]

def island(kind):
    start(kind,57,23)
    base, trim, deck, lining = {
        'produce': (oak,jade,honey,oak),
        'electronics': (ink,mint,steel,navy),
        'freezer': (lapis,ice,pearl,blue)
    }[kind]
    box(0,0,9,207,116,18,ink,6)
    box(0,0,34,219,127,46,base,8)
    box(0,0,22,222,130,6,trim)
    for i in range(7):
        box(i*30-90,-64,39,28,4,24,cherry if kind=='produce' else lining,2)
    for i in range(3):
        y, z = 43-43*i, 99-20*i
        box(0,y,(z+44)/2,220,44,z-44,base,4)
        box(0,y,z-3,227,45,15,deck,5)
        box(0,y,z+4,206,38,4,lining)
        box(0,y-21,z+3,219,5,7,trim)
        for s in (-1,1):
            box(s*107,y,z+7,10,43,13,deck,4)
            box(s*107,y,z+13,6,39,4,trim)
            box(s*112,y,37,4,34,9,trim)
        if kind=='produce':
            for j in range(9):
                box(j*23-92,y,z+6,22,33,3,'9d5121')
    box(0,61,120,225,14,49,base,6)
    box(0,59,142,226,16,7,trim,3)
    if kind=='produce':
        for i in range(11):
            box(i*19-95,53,131,19,8,19,white if i%2 else jade,4)
        bead(0,47,134,53,12,36,jade)
        for s in (-1,1):
            bead(s*7,40,135,12,6,21,lime,45*s)
    elif kind=='electronics':
        box(0,54,131,206,4,15,ink)
        for s in (-1,1):
            for j in range(4):
                box(s*(28+12*j),51,131,6,4,11,mint,1,s*25)
    else:
        for s in (-1,1):
            for angle in (0,60,120):
                box(s*74,51,131,23,4,4,white,1,angle)
        box(0,51,131,50,6,13,ink)
        for j in range(3):
            box(12*j-12,47,131,8,4,7,ice)
    return [(-99,26,106),(99,26,106),(-99,-17,86),
            (-98,50,110),(98,50,110),(-98,-65,62),(98,-65,62)]


def checkout():
    start('checkout',55,28)
    box(0,0,9,266,87,18,ink,7)
    box(0,0,43,273,91,67,ruby,13)
    box(0,0,48,277,94,57,red,12)
    box(0,0,23,278,95,6,brass)
    box(0,0,68,279,97,9,white,4)
    for s in (-1,1):
        box(s*81,-47,45,80,5,30,ruby,2)
        for j in range(5):
            box(s*81,-50,34+j*5,61,3,2,ink,1)
        box(s*117,-51,45,4,3,20,lemon)
        box(s*139,0,44,4,61,30,ruby)
        for j in range(4):
            box(s*141,0,36+j*6,3,53,3,ink)
    box(0,0,78,290,106,16,ink,7)
    box(0,0,84,292,108,12,pearl,5)
    box(-68,0,90,144,92,6,steel,3)
    box(-68,0,93,140,85,5,'242d3e')
    for s in (-1,1):
        box(-69,s*39,96,123,2,1,steel,0.4)
        for x in (-131,-6):
            bead(x,s*46,100,5,5,3,steel)
    for x in (-134,-3):
        box(x,0,96,5,84,4,steel)
    for s in (-1,1):
        box(-68,s*46,94,143,7,9,white,3)
        box(-68,s*46,99,129,4,3,red,1)
    box(32,-7,91,56,63,7,navy,3)
    box(32,-7,95,46,51,4,ink)
    box(32,-7,97,9,48,2,red)
    box(32,-7,99,3,47,2,butter)
    box(34,34,96,54,28,10,ink,4)
    box(34,35,117,11,13,42,steel)
    box(34,33,149,72,17,53,ink,7)
    box(34,24,149,62,4,42,sea,2)
    for j in range(3):
        box(14,20,158-8*j,12+3*j,4,3,white)
    box(48,21,149,20,4,26,jade)
    box(44,18,146,4,3,11,mint,1,-40)
    box(51,18,149,4,3,17,mint,1,34)
    box(76,27,108,23,26,38,ink,4).rotation_euler.x = radians(-21)
    box(76,13,114,17,5,11,aqua).rotation_euler.x = radians(-21)
    for i in range(3):
        box(69+7*i,12,106,5,5,4,(red,white,mint)[i])
    box(105,-10,93,69,74,7,steel)
    for i in range(6):
        box(78+10*i,-10,97,6,64,4,pearl)
    for s in (-1,1):
        box(105,-10+37*s,98,74,6,14,ruby)
    box(141,-9,98,6,80,14,red)
    return [(-119,-5,96),(-16,-5,96),(32,-7,98),(106,-10,98),(34,23,149)]


def bake(width, marks):
    bpy.context.view_layer.update()
    pts = [ob.matrix_world @ Vector(corner) for ob in root.children for corner in ob.bound_box]
    low = Vector((min(p.x for p in pts),min(p.y for p in pts)))
    high = Vector((max(p.x for p in pts),max(p.y for p in pts)))
    scale = (width-4)/(high.x-low.x)
    height = ceil((high.y-low.y)*scale)+4
    mid = (low+high)/2
    camera.location = mid.x, mid.y, 1000
    scene.render.resolution_x,scene.render.resolution_y = width,height
    camera.data.ortho_scale = max(width,height)/scale
    scene.render.filepath = str(out / (root.name+'.png'))
    bpy.ops.render.render(write_still=True)
    projected = []
    for p in marks:
        loc = root.matrix_world @ Vector(p)
        projected.append(Vector(((loc.x-mid.x)*scale+width/2,(mid.y-loc.y)*scale+height/2)))
    notes.append(f'{root.name} {width}x{height} ' + ' '.join(f'{p.x:.1f},{p.y:.1f}' for p in projected))
    if root.name != 'checkout':
        a,b,c = projected[:3]
        deck = [a.x/width,a.y/height,b.x/width,b.y/height,(c.y-a.y)/height,(c.x-a.x)/width]
        notes.append('    "'+root.name+'": ['+', '.join(f'{v:.5f}' for v in deck)+'],')
    for ob in root.children:
        ob.hide_render = True


for name,width in [('bakery',267),('cooler',269),('vitrine',276),('gondola',276),('endcap',276)]:
    bake(width,tower(name))
for name,width in [('produce',276),('electronics',276),('freezer',276)]:
    bake(width,island(name))
bake(300,checkout())
(out / 'anchors.txt').write_text('\n'.join(notes)+'\n',encoding='utf8')
for i,model in enumerate(models):
    for ob in model.children:
        ob.hide_render = False
    model.location = ((i%3-1)*340,(1-i//3)*315-83,0)
camera.location = 0,0,1000
camera.data.ortho_scale = 1080
scene.render.resolution_x = scene.render.resolution_y = 1200
scene.render.filepath = '//fittings.png'
for area in bpy.context.screen.areas:
    if area.type == 'VIEW_3D':
        area.spaces.active.region_3d.view_perspective = 'CAMERA'
        area.spaces.active.shading.color_type = 'MATERIAL'
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(out / 'Fittings.blend'),compress=True)
