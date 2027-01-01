extends Reference
# Original seven-batch Blender cattle, with slow deterministic grazing.
# Only the small local ground stencil is retained after terrain generation.
const R=preload("res://vale_route.tres")
const CENTRES=[Vector3(-331,0,-146),Vector3(-330,0,-161),Vector3(-334,0,-173),Vector3(-339,0,-183),Vector3(-350,0,-199)]
var animals=[]
var grid={}
var accumulated=0.0
var last_time=0
var base_phase=0.0

func build(land):
	var scene=load("res://art/p41/cow.glb")
	if not scene is PackedScene:
		push_error("P41 cattle asset could not be imported")
		return
	for i in range(CENTRES.size()):
		var point=CENTRES[i]
		if abs(R.lateral(point))<16 or land.village.reserved(point,16) or land.garden.near_water(point): continue
		var ix=int(floor(point.x/16))
		var iz=int(floor(point.z/16))
		for x in range(ix-2,ix+3):
			for z in range(iz-2,iz+3):
				var key=x*256+z
				grid[key]=land.heights[key]
		var node=scene.instance()
		node.name="PastureCow%02d"%i
		land.add_child(node)
		var head=node.find_node("HeadPivot",true,false)
		var tail=node.find_node("TailPivot",true,false)
		var legs=[]
		for k in range(4): legs.append(node.find_node("Leg%d"%k,true,false))
		node.scale=Vector3.ONE*(.91+.045*i)
		node.translation=Vector3(point.x,land.surface(point)+.025,point.z)
		node.rotation.y=i*1.73
		animals.append([node,point,head,tail,legs,i])
	last_time=OS.get_ticks_msec()

func height(p):
	var x=int(floor(p.x/16))
	var z=int(floor(p.z/16))
	var u=p.x/16-x
	var v=p.z/16-z
	var key=x*256+z
	if u>v: return grid[key]*(1-u)+grid[key+256]*(u-v)+grid[key+257]*v
	return grid[key]*(1-v)+grid[key+1]*(v-u)+grid[key+257]*u

func tick(eye,tier):
	var now=OS.get_ticks_msec()
	var delta=clamp((now-last_time)*.001,0,.25)
	last_time=now
	base_phase+=delta
	accumulated+=delta
	if accumulated<.085: return
	accumulated=0
	for a in animals:
		var node=a[0]
		var dist=eye.distance_squared_to(node.translation)
		node.visible=dist<pow(138+tier*33,2)
		if not node.visible or dist>14400: continue
		var phase=fposmod(base_phase+a[5]*3.9,24.0)
		var heading=a[5]*1.73
		var turn=0.0
		var distance=0.0
		var walk=0.0
		if phase<4:
			distance=2.2*smoothstep(0,4,phase)
			walk=sin(PI*phase/4)
		elif phase<10: distance=2.2
		elif phase<12:
			distance=2.2
			turn=PI*smoothstep(10,12,phase)
		elif phase<16:
			distance=2.2*(1-smoothstep(12,16,phase))
			turn=PI
			walk=sin(PI*(phase-12)/4)
		elif phase<22: turn=PI
		else: turn=PI+PI*smoothstep(22,24,phase)
		var drift=Vector3(-sin(heading),0,-cos(heading))*distance
		var p=a[1]+drift
		p.y=height(p)+.025
		node.translation=p
		node.rotation.y=heading+turn
		if a[2]: a[2].rotation.x=lerp(-.60,.05,walk)+.075*sin(base_phase*2+a[5])
		if a[3]: a[3].rotation.z=.31*sin(base_phase*2.4+a[5])
		for j in range(4):
			if a[4][j]: a[4][j].rotation.x=walk*.19*sin(base_phase*6+j*PI)
