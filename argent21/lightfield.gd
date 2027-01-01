extends Reference
# One spatially projected authored light field per map, shared by GLES2/GLES3.
# RGB stores accumulated colored surface illumination. Alpha encodes receiving height.
# Generated only during map construction; no per-frame texture rebuild.
const SIZE=768
var extent=650.0
var map_texture
var fixtures=[]
func build(data,world_extent,tree=null):
	fixtures=data.duplicate()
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
