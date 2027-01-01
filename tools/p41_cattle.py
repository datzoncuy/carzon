"""Original compact cattle model. Run blender -b -t 2 -P tools/p41_cattle.py."""
import bpy, math, pathlib
from mathutils import Vector
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
out=pathlib.Path.cwd()/'argent21/art/p41'
out.mkdir(exist_ok=True,parents=True)
def mat(name,col):
 m=bpy.data.materials.new(name);m.diffuse_color=(*col,1);m.use_nodes=True
 bs=m.node_tree.nodes.get('Principled BSDF'); bs.inputs['Base Color'].default_value=(*col,1);bs.inputs['Roughness'].default_value=.84
 return m
brown=mat('Chestnut',(.31,.13,.052)); dark=mat('Hooves and horns',(.075,.054,.038)); white=mat('Cream marking',(.75,.67,.50)); nose=mat('Muzzle',(.23,.15,.115)); eye=mat('Eyes',(.013,.01,.008))
def root(name,pos):
 o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.location=pos;return o
def mesh(name,pos,scale,material,parent=None,rot=(0,0,0),sub=2):
 bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub,radius=1,location=(0,0,0))
 o=bpy.context.object;o.name=name;o.scale=scale;o.rotation_euler=rot;o.data.materials.append(material)
 if parent: o.parent=parent
 o.location=pos
 for f in o.data.polygons:f.use_smooth=True
 return o
def bone(name,a,b,r1,r2,m,parent):
 v=Vector(b)-Vector(a)
 bpy.ops.mesh.primitive_cone_add(vertices=8,radius1=r1,radius2=r2,depth=v.length,location=(0,0,0))
 o=bpy.context.object;o.name=name;o.parent=parent;o.location=(Vector(a)+Vector(b))/2;o.rotation_euler=v.to_track_quat('Z','Y').to_euler();o.data.materials.append(m)
 return o
# Blender Z up, longitudinal +Y; Godot glTF forwards -Z.
cow=root('Cow',(0,0,0))
mesh('Rib cage',(0,0,1.01),(.39,.88,.41),brown,cow)
mesh('Rump',(0,-.60,1.08),(.37,.37,.34),brown,cow)
mesh('Shoulders',(0,.57,1.10),(.34,.38,.39),brown,cow)
mesh('Belly',(0,-.06,.78),(.33,.63,.20),white,cow,sub=1)
mesh('Udder',(0,-.43,.67),(.17,.21,.11),nose,cow,sub=1)
for i,(x,y) in enumerate([(-.245,.55),(.245,.55),(-.25,-.57),(.25,-.57)]):
 leg=root('Leg%d'%i,(0,0,0));leg.parent=cow;leg.location=(x,y,.82)
 knee=(0,-.07 if y<0 else .025,-.38)
 bone('Upper',(0,0,0),knee,.115,.065,brown,leg)
 bone('Lower',knee,(0,.04,-.74),.058,.043,white,leg)
 mesh('Cloven hoof',(0,.065,-.77),(.083,.115,.065),dark,leg,sub=1)
head=root('HeadPivot',(0,0,0));head.parent=cow;head.location=(0,.69,1.18)
mesh('Neck',(0,.17,.06),(.235,.33,.31),brown,head,rot=(-.45,0,0))
mesh('Poll',(0,.42,.12),(.215,.27,.25),brown,head)
mesh('White blaze',(0,.59,.19),(.09,.115,.15),white,head,sub=1)
mesh('Muzzle',(0,.65,-.045),(.19,.18,.13),nose,head)
for sign in [-1,1]:
 mesh('Eye',(sign*.184,.46,.15),(.039,.045,.04),eye,head,sub=1)
 mesh('Ear',(sign*.24,.34,.21),(.15,.075,.052),brown,head,rot=(0,sign*.24,sign*.34),sub=1)
 bone('Horn',(sign*.13,.32,.30),(sign*.25,.32,.42),.055,.012,white,head)
 mesh('Nostril',(sign*.10,.793,-.05),(.038,.027,.022),dark,head,sub=1)
tail=root('TailPivot',(0,0,0));tail.parent=cow;tail.location=(0,-.84,1.16)
bone('Tail',(0,0,0),(0,-.06,-.5),.032,.019,brown,tail)
mesh('Tail brush',(0,-.06,-.52),(.062,.06,.12),dark,tail,sub=1)
# Consolidate into seven independently animated, single-material batches.
# Vertex colours retain each anatomical detail without thirty draw calls.
palette=mat('Cattle vertex palette',(1,1,1))
nodes=palette.node_tree.nodes
vc=nodes.new('ShaderNodeVertexColor');vc.layer_name='CattleColor'
palette.node_tree.links.new(vc.outputs['Color'],nodes.get('Principled BSDF').inputs['Base Color'])
for parent in [cow,head,tail]+[bpy.data.objects['Leg%d'%i] for i in range(4)]:
 parts=[o for o in parent.children if o.type=='MESH']
 for o in parts:
  col=o.data.materials[0].diffuse_color
  attr=o.data.color_attributes.new(name='CattleColor',type='FLOAT_COLOR',domain='CORNER')
  for datum in attr.data: datum.color=col
  o.data.materials.clear();o.data.materials.append(palette)
 bpy.ops.object.select_all(action='DESELECT')
 for o in parts:o.select_set(True)
 bpy.context.view_layer.objects.active=parts[0]
 bpy.ops.object.join()
 parts[0].name=parent.name+'Mesh'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(pathlib.Path.cwd()/'cow-p41.blend'))
bpy.ops.export_scene.gltf(filepath=str(out/'cow.glb'),export_format='GLB',export_apply=True)
