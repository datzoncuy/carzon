extends Reference
# Separate inspection-only layer. The gameplay's analytic route envelope remains unchanged.
const LAYER=1<<19
var root
var entries=[]
var active={}
var map_id=0
var skipped=0
var eye_last=Vector3(1e6,1e6,1e6)
func index_scene(world,valley,city):
	clear()
	map_id=int(city)
	root=Spatial.new()
	root.name="InspectionCollision"
	world.add_child(root)
	# Traversal order from authored generator is stored as a batch locator, not a per-prop ID.
	if map_id==2:
		walk(valley.vale,"vale",valley)
	elif map_id==1:
		walk(valley.port.bay,"port-workshop",valley)
		for i in range(valley.port.sectors.size()):
			walk(valley.port.sectors[i][1],"port-sector-%02d"%i,valley)
	else:
		for i in range(valley.get_child_count()):
			var n=valley.get_child(i)
			if n in [valley.sky,valley.water_node,valley.precipitation,valley.port,valley.beacon,valley.vale]: continue
			walk(n,"lake-batch-%03d"%i,valley)
func walk(n,locator,v):
	if n is MeshInstance and n.mesh and n.mesh.get_surface_count()>0:
		var mat=n.mesh.surface_get_material(0)
		# Transparent cards, foliage billboards, road paint, glow-only and decals are not solid.
		if (map_id==2 and mat==v.lake) or mat in [v.shade,v.needles,v.fir,v.bulbs] or (v.city and mat in [v.port.lit,v.port.greenery,v.port.beam_mat,v.port.shade_mat]):
			skipped+=1
		else:
			entries.append({"node":n,"locator":locator,"bounds":n.global_transform.xform(n.get_aabb())})
	for i in range(n.get_child_count()): walk(n.get_child(i),locator+"/"+str(i),v)
func update(eye,force=false):
	if not root or (not force and eye.distance_squared_to(eye_last)<64): return
	eye_last=eye
	var near=AABB(eye-Vector3(100,75,100),Vector3(200,150,200))
	for i in range(entries.size()):
		var e=entries[i]
		var n=e.node
		var needed=is_instance_valid(n) and n.is_visible_in_tree() and e.bounds.intersects(near)
		if needed and not active.has(i):
			var shape=n.mesh.create_trimesh_shape()
			if not shape: continue
			var body=StaticBody.new()
			body.collision_layer=LAYER
			body.collision_mask=0
			body.set_meta("inspection_index",i)
			var c=CollisionShape.new()
			c.shape=shape
			body.add_child(c)
			root.add_child(body)
			body.global_transform=n.global_transform
			active[i]=body
		elif not needed and active.has(i):
			active[i].free()
			active.erase(i)
func clear():
	if is_instance_valid(root): root.free()
	root=null
	entries.clear()
	active.clear()
	skipped=0
	eye_last=Vector3(1e6,1e6,1e6)
func identify(hit):
	if hit.empty() or not is_instance_valid(hit.get("collider",null)) or not hit.collider.has_meta("inspection_index"): return {}
	var e=entries[int(hit.collider.get_meta("inspection_index"))]
	var n=e.node
	var surfaces=[]
	for i in range(n.mesh.get_surface_count()):
		var mat=n.get_surface_material(i)
		if not mat: mat=n.mesh.surface_get_material(i)
		var item={"type":mat.get_class() if mat else null,"resource":mat.resource_path if mat and mat.resource_path!="" else null,"texture":null,"shader":null}
		if mat is SpatialMaterial and mat.albedo_texture: item.texture=mat.albedo_texture.resource_path
		if mat is ShaderMaterial and mat.shader: item.shader=mat.shader.resource_path
		surfaces.append(item)
	return {"object_id":e.locator,"name":str(n.name),"node_path":str(n.get_path()),"scene_path":n.filename if n.filename!="" else null,"category":"procedural_mesh_batch","generator_id":["valley","harbor","vale"][map_id],"instance_identifier":null,"identity_limitation":"batched source geometry; hit_position disambiguates the location","world_position":vec(n.global_transform.origin),"rotation":vec(n.rotation_degrees),"scale":vec(n.scale),"hit_position":vec(hit.position),"mesh_type":n.mesh.get_class(),"mesh_surfaces":n.mesh.get_surface_count(),"materials":surfaces,"lod":null,"collision":"inspection-trimesh; visual batch, not individual prop"}
static func vec(v): return [v.x,v.y,v.z]
