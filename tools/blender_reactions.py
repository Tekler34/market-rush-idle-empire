"""Blender 5.3 --background --factory-startup --python tools/blender_reactions.py -- OUTPUT_DIRECTORY"""
import bpy
import math
import sys
from pathlib import Path
from mathutils import Vector

out = Path(sys.argv[-1])
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 12
scene.cycles.use_denoising = True
scene.render.resolution_x, scene.render.resolution_y = 640, 256
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.render.image_settings.color_mode = 'RGBA'
scene.view_settings.view_transform = 'Standard'
scene.world = bpy.data.worlds.new("Softbox")
scene.world.color = (.46, .48, .59)
bpy.ops.object.camera_add(location=(0, 0, 17))
scene.camera = bpy.context.object
scene.camera.data.type = 'ORTHO'
scene.camera.data.ortho_scale = 12
for pos, power, size in [((-5, 6, 8), 890, 5), ((6, 4, 4), 425, 4), ((0, -3, 5), 185, 5)]:
    bpy.ops.object.light_add(type='AREA', location=pos)
    light = bpy.context.object
    light.data.energy = power
    light.data.size = size
    light.rotation_euler = (-Vector(pos)).to_track_quat('-Z', 'Y').to_euler()

ink, rose, pearl, gold = '351634', 'fa2958', 'fffde5', 'ffb409'
materials = {}


def finish(obj, color):
    if color not in materials:
        mat = bpy.data.materials.new(color)
        mat.use_nodes = True
        params = mat.node_tree.nodes.get('Principled BSDF').inputs
        params['Base Color'].default_value = tuple((v/255)**2.2 for v in bytes.fromhex(color)) + (1,)
        params['Roughness'].default_value = .32
        params['Specular IOR Level'].default_value = .18
        materials[color] = mat
    obj.data.materials.append(materials[color])
    obj.parent = root
    return obj


def bead(x, y, z, w, h, d, color, tilt=0):
    bpy.ops.mesh.primitive_uv_sphere_add(location=(x, y, z))
    obj = bpy.context.object
    obj.scale = (w, h, d)
    obj.rotation_euler.z = tilt
    bpy.ops.object.shade_smooth()
    return finish(obj, color)


def pipe(points, z, color, radius, loop=False):
    curve = bpy.data.curves.new('Piping', 'CURVE')
    curve.dimensions = '3D'
    curve.bevel_depth = radius
    curve.bevel_resolution = 4
    path = curve.splines.new('POLY')
    path.points.add(len(points)-1)
    for p, (x, y) in zip(path.points, points):
        p.co = (x, y, z, 1)
    path.use_cyclic_u = loop
    obj = bpy.data.objects.new('Piping', curve)
    scene.collection.objects.link(obj)
    finish(obj, color)
    if not loop:
        for x, y in (points[0], points[-1]):
            bead(x, y, z, radius, radius, radius, color)


def spark(x, y, z, r, color):
    for angle in (0, math.pi/2):
        bead(x, y, z, r*.32, r, .06, color, angle)


def heart(x, y, z):
    for sign in (-1, 1):
        bead(x+.085*sign, y, z, .14, .234, .09, rose, -.65*sign)


def arc(x, y, width, depth):
    return [(x+i*width/10, y+depth*(i/10)**2) for i in range(-10, 11)]


names = ['regular', 'impatient', 'bargain', 'vip', 'millionaire',
         'influencer', 'bulk', 'mischief', 'confused', 'golden']
for i, name in enumerate(names):
    root = bpy.data.objects.new(name, None)
    scene.collection.objects.link(root)
    root.location = ((i % 5 - 2)*2.4, 1.2 - (i//5)*2.4, 0)
    root.rotation_euler.z = math.radians([5, -8, 6, -6, 4, -9, 0, 10, -11, 3][i])
    bead(0, -.055, 0, .974, .968, .46, 'a34821')
    bead(0, 0, .056, .939, .936, .53, 'ffc02d' if i != 9 else 'ffad03')
    for side in (-1, 1):
        x = .35*side
        bead(.595*side, -.165, .499, .176, .096, .045, 'ff6743')
        if i == 5:
            heart(x, .135, .63)
        elif i == 4:
            bead(x, .15, .6, .32, .265, .096, ink)
            pipe([(x-.09, .07), (x+.04, .25)], .7, '68ccff', .035)
        elif i == 9:
            bead(x, .14, .58, .258, .258, .06, ink)
            spark(x, .14, .67, .222, 'fffce3')
        elif i in [0, 6] or (i in [2, 7] and side == 1):
            pipe(arc(x, .21, .157, -.119), .59, ink, .069)
        elif i == 1:
            pipe([(x+.097*side, .32), (x-.098*side, .18), (x+.097*side, .05)], .59, ink, .064)
        else:
            bead(x, .154, .59, .113, .184 if i != 8 or side == 1 else .108, .06, ink)
            bead(x-.033, .21, .65, .044, .044, .018, pearl)
    if i == 4:
        pipe([(-.2, .18), (.2, .18)], .6, ink, .055)
    if i in [0, 2, 3, 4]:
        pipe(arc(0, -.347, .24, .109), .567, ink, .055)
    elif i == 8:
        bead(0, -.33, .58, .115, .146, .051, ink)
        pipe([(-.45, .429), (-.257, .53)], .55, ink, .05)
    else:
        bead(0, -.32, .548, .388, .264, .074, ink)
        bead(0, -.435, .606, .196, .088 if i != 7 else .246, .049, rose)
        if i in [1, 6, 9]:
            bead(0, -.193, .618, .296, .08, .04, pearl)
    if i == 3:
        for x in [-.28, 0, .28]:
            bead(x, .8, .55, .158, .29 if x==0 else .206, .09, 'ff9719', -x*1.55)
        pipe([(-.34, .64), (.34, .64)], .66, pearl, .055)
        bead(0, .8, .69, .1, .127, .04, 'b043ec')
    elif i == 2:
        bead(.688, .64, .53, .335, .335, .125, '16b48c')
        pipe([(.535, .636), (.636, .52), (.862, .763)], .68, pearl, .05)
    elif i == 6:
        bead(0, -.74, .64, .12, .12, .1, 'fd7249')
        for side in [-1, 1]:
            bead(side*.21, -.74, .52, .154, .204, .082, '318eef', -.3*side)
    elif i in [0, 5]:
        heart(-.634, .68, .4)
    elif i == 8:
        bead(.74, .52, .48, .125, .254, .106, '3eadff', .23)
    elif i in [4, 7, 9]:
        spark(.682, .631, .48, .267, pearl)

scene.render.filepath = str(out / 'expressions.png')
bpy.ops.wm.save_as_mainfile(filepath=str(out / 'MarketRush.blend'))
bpy.ops.render.render(write_still=True)
