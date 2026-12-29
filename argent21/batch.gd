extends Reference
# Static geometry with UVs and per-vertex baked colour. One draw per material per sector.
var st = SurfaceTool.new()
var count = 0

func _init():
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func vertex(p,uv,c,n=Vector3.UP):
	st.add_normal(n)
	st.add_color(c)
	st.add_uv(uv)
	st.add_vertex(p)
	count += 1

func quad(a,b,c,d,tint,uv0=Vector2.ZERO,uv1=Vector2.ONE):
	var n=(b-a).cross(d-a).normalized()
	if n.length_squared()<.5: n=Vector3.UP
	vertex(a,uv0,tint,n)
	vertex(b,Vector2(uv1.x,uv0.y),tint,n)
	vertex(c,uv1,tint,n)
	vertex(a,uv0,tint,n)
	vertex(c,uv1,tint,n)
	vertex(d,Vector2(uv0.x,uv1.y),tint,n)

func panel(a,b,c,d,tint):
	var n=(b-a).cross(d-a).normalized()
	if n.length_squared()<0.5: n=(b-a).cross(c-a).normalized()
	if n.length_squared()<0.5: return
	vertex(a,Vector2.ZERO,tint,n)
	vertex(b,Vector2.RIGHT,tint,n)
	vertex(c,Vector2.ONE,tint,n)
	if c==d or a==d: return
	vertex(a,Vector2.ZERO,tint,n)
	vertex(c,Vector2.ONE,tint,n)
	vertex(d,Vector2.DOWN,tint,n)

func box(mid,half,c):
	var x=Vector3.RIGHT*half.x
	var y=Vector3.UP*half.y
	var z=Vector3.BACK*half.z
	for a in [-1,1]:
		var p=mid+z*a
		panel(p-x-y,p+x-y,p+x+y,p-x+y,c.darkened(0.1))
		p=mid+x*a
		panel(p-z-y,p+z-y,p+z+y,p-z+y,c.darkened(0.23))
		p=mid+y*a
		panel(p-z-x,p-z+x,p+z+x,p+z-x,c)

func emit(parent,material):
	if not count:
		return null
	var node=MeshInstance.new()
	st.set_material(material)
	# Share coincident attribute tuples within this material, preserving UV seams.
	st.index()
	node.mesh=st.commit()
	node.cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	st=null
	return node

static func flat(tex=null,cut=false):
	var mat=SpatialMaterial.new()
	mat.flags_unshaded=true
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.params_cull_mode=SpatialMaterial.CULL_DISABLED
	if tex:
		mat.albedo_texture=tex
	if cut:
		mat.params_use_alpha_scissor=true
		mat.params_alpha_scissor_threshold=0.49
	return mat
