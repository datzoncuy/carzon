extends MultiMeshInstance
# Single shared tyre-mark draw, no per-frame node churn.
const CAP=72
var cursor=0
var previous=null
var last=Vector3.ZERO
func reset():
	cursor=0
	previous=null
	if multimesh: multimesh.visible_instance_count=0

func sample(v):
	if v.slide<.13 or abs(v.drift)<.056 or v.impact>0 or v.speed<5:
		previous=null
		return
	if previous!=null and v.pos.distance_squared_to(last)<.42: return
	if not multimesh:
		var strip=QuadMesh.new()
		strip.size=Vector2.ONE
		var mat=SpatialMaterial.new()
		mat.flags_unshaded=true
		mat.params_cull_mode=SpatialMaterial.CULL_DISABLED
		mat.flags_transparent=true
		mat.albedo_color=Color(.025,.03,.038,.49)
		strip.material=mat
		var pool=MultiMesh.new()
		pool.transform_format=MultiMesh.TRANSFORM_3D
		pool.mesh=strip
		pool.instance_count=CAP
		pool.visible_instance_count=0
		multimesh=pool
		cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_OFF
	var front=v.forward()
	var now=[]
	for i in range(2):
		var p=v.pos-front*1.34+front.cross(Vector3.UP)*(.86 if i else -.86)
		p.y=v.Road.floor_at(p)+.036
		now.append(p)
		if previous==null: continue
		var span=p-previous[i]
		if span.length_squared()>9: continue
		var width=span.cross(Vector3.UP).normalized()*.175
		multimesh.set_instance_transform(cursor,Transform(Basis(width,span,Vector3.UP),(p+previous[i])*.5))
		cursor=(cursor+1)%CAP
		multimesh.visible_instance_count=min(CAP,multimesh.visible_instance_count+1)
	previous=now
	last=v.pos
