extends Spatial
const R=preload("res://road.gd")
const B=preload("res://batch.gd")
const UP=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const RED=Color("db3832")
const WHITE=Color("f9f2dd")
const STEEL=Color("25394a")
const BRASS=Color("d99b54")
const START=4.18
const END=5.53
var base=Vector3.ZERO
var origin=Vector3.ZERO
var aim=Vector3.ZERO
var target=-1
var shaft
var fine
var flame=B.flat()
var plinth=B.flat(preload("res://art/granite.png"))
var walls=B.flat()
var active=false
var time=0.0
var lantern
var spot
var accent=0.0
var cooldown=0.0
var armed=true
var tracking_age=0.0
var tracking=false
var last_tick=-1
var lockout=false
var bearing=1.2
var elevation=-.13
var reach=108.0
var pass_events=0
var fog_amount=0.0
var rotor=Spatial.new()


static func leader(r):
	if r.port or r.invalid or r.times[r.leader()]>0: return -1
	var i=r.leader()
	return i if wrapf(r.current[i],0,TAU)>=START and wrapf(r.current[i],0,TAU)<=END else -1

static func shift(old,desired,delta):
	return old.linear_interpolate(desired,1.0-exp(-min(.08,delta)*10.0))

func light(hour):
	active=hour>=2
	shaft.visible=active
	if spot: spot.visible=active
	flame.albedo_color=Color("ffe293") if active else Color("6d8089")
	flame.flags_unshaded=true
	walls.albedo_color=[Color("ffedd6"),Color.white,Color("ffd0ae"),Color("849ab9")][hour]
	plinth.albedo_color=[Color("ffd9b7"),Color.white,Color("e5aa82"),Color("536782")][hour]
	target=-1
	armed=true
	accent=0.0
	cooldown=0.0
	pass_events=0
	tracking_age=0
	tracking=false
	lockout=false
	last_tick=-1

func set_weather(fog):
	fog_amount=fog
	if shaft: shaft.mesh.surface_get_material(0).set_shader_param("mist_amount",fog)
func update_beam(dt,first_racer_present,goal=null):
	if not active: return
	var delta=min(.10,max(.0,dt))
	time+=delta
	accent=max(.0,accent-delta)
	cooldown=max(.0,cooldown-delta)
	if not first_racer_present:
		if cooldown<=0.0: armed=true
	elif armed and cooldown<=0.0:
		# One cue per passage. Changing rank retargets the same pass.
		armed=false
		accent=1.8
		cooldown=6.0
		pass_events+=1
	tracking=goal!=null and first_racer_present
	if tracking:
		var offset=goal-origin
		var gap=wrapf(atan2(offset.x,offset.z)-bearing,-PI,PI)
		bearing+=clamp(gap*(1-exp(-14.0*delta)),-3.9*delta,3.9*delta)
		var pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
		elevation=move_toward(elevation,pitch,delta*1.72)
		reach=move_toward(reach,offset.length(),delta*115)
	else:
		bearing+=delta*.39
		elevation=move_toward(elevation,-.13-.075*sin(time*.17),delta*.59)
		reach=move_toward(reach,108,delta*56)
	aim=origin+Vector3(sin(bearing)*cos(elevation),sin(elevation),cos(bearing)*cos(elevation))*reach
	shaft.look_at(aim,UP)
	var length_m=origin.distance_to(aim)
	shaft.scale=Vector3(2.2,2.2,length_m)
	rotor.look_at(Vector3(aim.x,origin.y,aim.z),UP)
	shaft.mesh.surface_get_material(0).set_shader_param("accent",accent/1.8)
	if spot:
		spot.look_at(aim,UP)
		spot.light_energy=.52+.45*accent/1.8
func follow(r,_a,_b,dt,driving):
	if not active: return
	if r.ticks<last_tick:
		armed=true
		cooldown=0
		lockout=false
		tracking_age=0
	last_tick=r.ticks
	var candidate=leader(r) if driving and not r.free_drive else -1
	if candidate<0:
		lockout=false
		tracking_age=0
	elif r.grid[candidate].speed<-.35 or (candidate==0 and (r.wrong_way or r.recovery>0)):
		lockout=true
	if tracking_age>18: lockout=true
	target=candidate if not lockout and (tracking or (armed and cooldown<=0)) else -1
	var goal=null
	if target>=0:
		tracking_age+=min(.1,dt)
		var v=r.grid[target]
		# Predict only travel over the filter delay, aim at the road surface.
		goal=v.pos+v.forward()*max(0,v.speed)*.058
		goal.y=R.floor_at(goal)+.12
	update_beam(dt,target>=0,goal)
func preview(dt):
	target=-1
	update_beam(dt,false)

func lod(eye,tier):
	fine.visible=eye.distance_squared_to(origin)<pow(69+tier*14+(8 if fine.visible else 0),2)

func ring(mesh,y1,y2,r1,r2,color,n=32):
	for i in range(n):
		var a=Z.rotated(UP,TAU*i/n)
		var b=Z.rotated(UP,TAU*(i+1)/n)
		var sun=clamp(.55+.46*(a+b).normalized().dot(Vector3(-.85,0,-.52)),.0,1.0)
		var c=color.darkened(.37*(1.0-sun))
		mesh.panel(base+a*r1+UP*y1,base+b*r1+UP*y1,base+b*r2+UP*y2,base+a*r2+UP*y2,c)

func opening(b,angle,y,r,w,h,frame,pane):
	var d=Z.rotated(UP,angle)
	var x=d.cross(UP)*w
	var p=base+UP*y+d*r
	var v=UP*h
	b.quad(p-x-v,p+x-v,p+x+v,p-x+v,frame)
	p+=d*.024
	x*=.73
	v*=.84
	b.quad(p-x-v,p+x-v,p+x+v,p-x+v,pane)
	p+=d*.018
	b.quad(p-x-UP*.04,p+x-UP*.04,p+x+UP*.04,p-x+UP*.04,frame)

func build(p,tools):
	base=p
	base.y=0
	origin=base+UP*21.1
	aim=origin+Vector3(-32,-16,-32)
	var island=B.new()
	var core=B.new()
	var detail=B.new()
	var glazing=B.new()
	var crystal=B.new()
	# Three courses of fractured bedrock plus an inset masonry foundation.
	for j in range(3):
		for i in range(27):
			var a=i*TAU/27
			var b=(i+1)*TAU/27
			var corners=[]
			for u in [a,b]:
				for level in [j,j+1]:
					var radius=10.8-2.06*level+sin(u*7+.87*level)*.63+.37*sin(u*11)
					var y=-1.32+level*1.23+.42*sin(5*u+level)*(.0 if level==3 else 1.0)
					corners.append(base+Z.rotated(UP,u)*radius+UP*y)
			island.panel(corners[0],corners[2],corners[3],corners[1],Color("898681").darkened(.19+.15*sin(i*4+j)))
	ring(island,2.36,2.37,5.99,0.0,Color("a59c88"))
	ring(island,1.68,2.57,4.83,4.68,Color("666c72"))
	ring(core,2.56,2.8,4.84,4.84,WHITE)
	ring(core,2.8,2.8,4.84,0.0,WHITE)
	for j in range(36):
		var n=Z.rotated(UP,TAU*j/36)
		var next=n.rotated(UP,TAU/36)
		if j in [19,20,21]: continue
		var pt=base+n*4.63+UP*2.84
		detail.box(pt+UP*.41,Vector3(.048,.48,.048),STEEL)
		for h in [.41,.89]:
			tools.arm(detail,pt+UP*h,base+next*4.63+UP*(2.84+h),.041,STEEL)
	ring(core,2.8,3.44,3.69,3.51,STEEL)
	for j in range(5):
		var y=3.44+j*3.0
		var r=3.42-.297*j
		ring(core,y,y+3.0,r,r-.297,RED if j%2 else WHITE)
		ring(detail,y,y+.083,r+.041,r+.03,(RED if j%2 else WHITE).darkened(.26))
		for k in range(4):
			if j!=0 or k!=2: opening(detail,PI*.5*k+.49,y+1.62,r-.068,.315,.61,STEEL,Color("91c3d1"))
	opening(core,PI+.49,4.85,3.5,.79,1.42,WHITE,Color("193645"))
	for j in range(4):
		var pt=base+Z.rotated(UP,PI+.49)*(4.36-.25*j)+UP*(2.9+.138*j)
		core.box(pt,Vector3(.87,.08,.21),Color("878d86"))
	ring(core,18.44,19.27,2.01,3.36,STEEL)
	ring(core,19.27,19.53,3.42,3.42,WHITE)
	ring(core,19.53,19.54,3.42,0.0,STEEL)
	ring(core,19.54,19.98,1.95,1.94,RED)
	ring(glazing,19.98,22.26,1.84,1.84,Color("7cbad5"),12)
	ring(crystal,20.11,22.13,.73,.73,Color.white,16)
	for j in range(7):
		ring(detail,20.26+j*.265,20.302+j*.265,.763,.763,BRASS,16)
	for i in range(24):
		var n=Z.rotated(UP,TAU*i/24)
		var a=base+n*3.23+UP*19.54
		var b=base+n.rotated(UP,TAU/24)*3.23+UP*19.54
		detail.box(a+UP*.53,Vector3(.044,.56,.044),STEEL)
		for y in [.51,1.066]: tools.arm(detail,a+UP*y,b+UP*y,.036,STEEL)
		if i%2==0: core.box(base+n*1.847+UP*21.11,Vector3(.071,1.145,.071),STEEL)
	ring(core,22.26,22.57,2.22,2.22,STEEL)
	ring(core,22.57,23.62,2.21,.86,RED)
	ring(core,23.62,23.92,.86,.11,RED)
	ring(core,23.9,25.2,.082,.047,STEEL,8)
	ring(core,25.14,25.43,.16,.13,BRASS,8)
	island.emit(self,plinth)
	core.emit(self,walls)
	fine=detail.emit(self,walls)
	var glass=B.flat()
	glass.flags_transparent=true
	glass.albedo_color=Color(1.0,1.0,1.0,.28)
	glazing.emit(self,glass)
	lantern=crystal.emit(self,flame)
	add_child(rotor)
	rotor.translation=origin
	var machinery=B.new()
	for s in [-1,1]:
		machinery.box(Vector3(.83*s,0,.23),Vector3(.09,.86,.5),BRASS)
	machinery.box(Vector3(0,0,.82),Vector3(.92,.82,.08),STEEL)
	machinery.emit(rotor,walls)
	var beam=B.new()
	for i in range(18):
		var d=X.rotated(Z,TAU*i/18)
		var e=X.rotated(Z,TAU*(i+1)/18)
		for k in [0,1,2,0,2,3]:
			var normal=d if k==0 or k==3 else e
			var dist=1.0 if k>=2 else 0.0
			beam.vertex(normal*(.26+3.15*dist)-Z*dist,Vector2(0,dist),Color.white,normal)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://beacon.shader")
	shaft=beam.emit(self,mat)
	shaft.translation=origin
	spot=SpotLight.new()
	spot.spot_range=114.0
	spot.spot_angle=8.0
	spot.spot_attenuation=1.1
	spot.light_color=Color("ffe4b5")
	spot.light_energy=.52
	spot.shadow_enabled=false
	spot.translation=origin
	add_child(spot)
	spot.visible=false
	shaft.visible=false
