extends Reference
# One spatially projected authored light field per map, shared by GLES2/GLES3.
# RGB stores accumulated colored surface illumination. Alpha encodes receiving height.
# Generated only during map construction; no per-frame texture rebuild.
const SIZE=768
const RANK_CELL=52.0
var extent=650.0
var map_texture
var fixtures=[]
var fixture_bins={}
func build(data,world_extent,tree=null):
	fixtures=data.duplicate()
	# Immutable fixture index per constructed map. Store original indices,
	# not new fixtures; exact distance and reverse-index tie order match P44.
	fixture_bins.clear()
	for i in range(fixtures.size()):
		var p=fixtures[i][0]
		var key=Vector2(floor(p.x/RANK_CELL),floor(p.z/RANK_CELL))
		if not fixture_bins.has(key): fixture_bins[key]=[]
		fixture_bins[key].append(i)
	extent=world_extent
	var pixels=Image.new()
	pixels.create(SIZE,SIZE,false,Image.FORMAT_RGBA8)
	pixels.fill(Color(0,0,0,0))
	pixels.lock()
	var per_pixel=2.0*extent/SIZE
	var slice_ms=OS.get_ticks_msec()
	for row in fixtures:
		if tree and OS.get_ticks_msec()-slice_ms>=30:
			pixels.unlock()
			yield(tree,"idle_frame")
			pixels.lock()
			slice_ms=OS.get_ticks_msec()
		var aperture=row[0]
		var ground=row[1]
		var radius=float(row[2])
		var color=row[3]
		var strength=float(row[4])
		var center=(Vector2(ground.x,ground.z)+Vector2.ONE*extent)/per_pixel
		var reach=radius/per_pixel
		var nx=int(clamp(center.x-reach-1,0,SIZE-1))
		var ny=int(clamp(center.y-reach-1,0,SIZE-1))
		var ex=int(clamp(center.x+reach+1,0,SIZE-1))
		var ey=int(clamp(center.y+reach+1,0,SIZE-1))
		var height=clamp((ground.y+32.0)/128.0,0.0,1.0)
		for px in range(nx,ex+1):
			for py in range(ny,ey+1):
				var delta=(Vector2(px+.5,py+.5)-center)*per_pixel
				var q=delta.length()/radius
				if q>=1.0: continue
				var mask=(1.0-smoothstep(.13,1.0,q))*strength*.70
				var old=pixels.get_pixel(px,py)
				var h=height if mask>max(old.r,max(old.g,old.b)) else old.a
				pixels.set_pixel(px,py,Color(min(1.0,old.r+color.r*mask),min(1.0,old.g+color.g*mask),min(1.0,old.b+color.b*mask),h))
	pixels.unlock()
	map_texture=ImageTexture.new()
	map_texture.create_from_image(pixels,Texture.FLAG_FILTER)
	return map_texture
func apply(mat,enabled):
	mat.set_shader_param("world_light",map_texture)
	mat.set_shader_param("world_extent",extent)
	mat.set_shader_param("night_amount",enabled)

# The original sphere query accepts squared distance <= 52^2. At cell
# width 52, every accepted X/Z point is in these nine cells, independent
# of Y. A candidate with equal distance precedes earlier original indices,
# exactly as P44's strict-less-than insertion does.
func rank_near(eye):
	var ranked=[]
	var center=Vector2(floor(eye.x/RANK_CELL),floor(eye.z/RANK_CELL))
	for x in range(-1,2):
		for z in range(-1,2):
			for i in fixture_bins.get(center+Vector2(x,z),[]):
				var dist=fixtures[i][0].distance_squared_to(eye)
				if dist>52.0*52.0: continue
				var at=0
				while at<ranked.size() and (ranked[at][0]<dist or (ranked[at][0]==dist and ranked[at][1]>i)): at+=1
				if at>=6: continue
				ranked.insert(at,[dist,i])
				if ranked.size()>6: ranked.pop_back()
	return ranked
