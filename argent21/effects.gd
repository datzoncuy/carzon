extends Spatial
# Both renderers use the same contact samples and two bounded, unlit draws.
const CAP=152
const DRIVER=104
var traffic_cursor=DRIVER
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
var smoke=MultiMeshInstance.new()
var jets=MultiMeshInstance.new()
var heat=[0.0,0.0,0.0,0.0,0.0,0.0]
var credit=[0.0,0.0,0.0,0.0,0.0,0.0]
var pool=[]
var remaining=0.0
var active=0
var emitted=0
var peak=0
var cursor=0
var cost_area=0.0

class Puff:
	var age=0.0
	var life=0.0
	var pos=Vector3.ZERO
	var velocity=Vector3.ZERO
	var spin=0.0
	var ground=0.0
	var tint=Color.white
	var radius=0.0

func batch(node,mesh,n):
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.color_format=MultiMesh.COLOR_8BIT
	m.mesh=mesh
	m.instance_count=n
	m.visible_instance_count=0
	node.multimesh=m
	node.cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _ready():
	var mat=SpatialMaterial.new()
	mat.flags_unshaded=true
	mat.flags_transparent=true
	mat.params_cull_mode=SpatialMaterial.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	mat.albedo_texture=preload("res://art/plume.png")
	var quad=QuadMesh.new()
	quad.size=Vector2.ONE
	quad.material=mat
	batch(smoke,quad,CAP)
	for i in range(CAP): pool.append(Puff.new())
	# Crossed tapered sheets and a transverse core visible down the tailpipe.
	var b=preload("res://batch.gd").new()
	for axis in [X,Y]:
		# Flare just beyond the chrome lip, taper towards the tail.
		var flare=Z*.27
		b.quad(-axis*.071,axis*.071,flare+axis*.148,flare-axis*.148,Color.white,Vector2.ZERO,Vector2(1,.27))
		b.quad(flare-axis*.148,flare+axis*.148,axis*.026+Z,-axis*.026+Z,Color.white,Vector2(0,.27))
	b.quad(Vector3(-.061,.061,.07),Vector3(.061,.061,.07),Vector3(.061,-.061,.07),Vector3(-.061,-.061,.07),Color.white)
	var flame=ShaderMaterial.new()
	flame.shader=preload("res://afterfire.shader")
	# Draw the hot core over translucent exhaust haze, still depth-tested.
	flame.render_priority=1
	b.st.set_material(flame)
	batch(jets,b.st.commit(),12)

func clear():
	for p in pool: p.life=0
	for i in range(6):
		heat[i]=0
		credit[i]=0
	active=0
	remaining=0
	peak=0
	emitted=0
	cursor=0
	traffic_cursor=DRIVER
	jets.multimesh.visible_instance_count=0
	smoke.multimesh.visible_instance_count=0

func sample(v,i,weather,tier):
	var water=weather[1]
	var snow=weather[3]
	# Handbrake load starts a plume before beta builds. Require actual
	# rear velocity and retain a lower release threshold only while warm.
	var threshold=.56 if heat[i]>.08 else .84
	var sliding=smoothstep(threshold,4.7,abs(v.rear_slip))*max(smoothstep(.081,.16,abs(v.drift)),smoothstep(.045,.36,v.slide))
	if v.handbrake and v.slide>.015 and abs(v.rear_slip)>.24:
		# Close to the 5 m/s release limit a short lock can end before
		# the regular emission accumulator reaches one pair of contacts.
		var lockup=.36*(1-smoothstep(5.5,7.0,v.speed))
		sliding=max(sliding,max(lockup,smoothstep(.24,1.52,abs(v.rear_slip))*.78))
	var power=sliding*(.68+.32*v.throttle)
	var spray=(.26*water+.18*snow)*smoothstep(8.0,20.0,v.speed)
	var dirt=.0
	if v.Road!=v.Port and abs(v.Road.lateral(v.pos))>3.98: dirt=.23
	var demand=max(power,max(spray,dirt))
	if v.speed<5 or v.impact>0 or demand<.001:
		heat[i]=max(0,heat[i]-.035)
		credit[i]=max(0,credit[i]-.065)
		return
	if i==0 and power>.01 and heat[i]<.001: credit[i]=1.0
	heat[i]=move_toward(heat[i],demand,.13)
	credit[i]+=(.19+.34*heat[i])*(.60 if tier<=1 else 1.0)*(1.0 if i==0 else .25)
	if credit[i]<1: return
	credit[i]-=1
	var f=v.forward()
	var right=f.cross(Y)
	for side in [-1,1]:
		var root=v.pos-f*1.34+right*side*.883
		var floor_y=v.Road.floor_at(root)
		if abs(v.spring[2 if side<0 else 3]-floor_y)>.20: continue
		root.y=floor_y+.095
		var p=pool[cursor if i==0 else traffic_cursor]
		if i==0: cursor=(cursor+1)%DRIVER
		else: traffic_cursor=DRIVER+(traffic_cursor+1-DRIVER)%(CAP-DRIVER)
		emitted+=1
		var seed_value=emitted*2.39996
		p.pos=root
		p.ground=floor_y
		p.age=0.0
		p.life=2.76+.17*cos(seed_value)-1.24*water-.42*snow
		remaining=max(remaining,p.life)
		p.spin=seed_value
		var h=heat[i]
		p.velocity=f.rotated(Y,-v.drift)*v.speed*.093+right*(.21*side+.32*sin(seed_value))+Y*(.39+.57*h+.25*water)
		p.radius=(1.68+2.01*h+.25*sin(seed_value))*(1-.32*water)
		var colour=Color(.86,.87,.89) if dirt==0 else Color(.79,.69,.57)
		p.tint=colour.linear_interpolate(Color(.68,.81,.95),water).linear_interpolate(Color(.96,.98,1),snow)
		p.tint.a=(.47+.51*h)*(.90+.09*sin(seed_value))*(1-.21*water)

func render(dt,race,cars,cam,dark):
	var count=0
	var eye=cam.translation
	for i in range(race.count):
		var v=race.grid[i]
		var car=cars[v.variant]
		if v.burn<=.012 or not car.visible or (i>0 and not car.full): continue
		var world=car.body.global_transform
		for side in [-1,1]:
			var length=(.19+1.10*v.burn)*(1+.043*side*sin(v.distance*1.8))
			var anchor=world*Transform(Basis(X,Y,Z*length),car.outlet(side)+Z*.004)
			jets.multimesh.set_instance_transform(count,anchor)
			jets.multimesh.set_instance_color(count,Color(1,1,1,sqrt(v.burn)))
			count+=1
	jets.multimesh.visible_instance_count=count
	if remaining<=0 and active==0: return
	remaining=max(0,remaining-dt)
	var axis=cam.transform.basis
	var wind=Vector3(.53,0,.23)*(1+race.weather.values[0]*1.25)
	var sight=race.player.pos+Y*.55-eye
	var reach=max(.01,sight.length_squared())
	active=0
	cost_area=0.0
	for p in pool:
		if p.age>=p.life: continue
		p.age+=dt
		var t=min(1,p.age/p.life)
		var swirl=sin(p.spin+p.age*3.7)
		p.pos+=dt*(p.velocity*(1-.75*t)+wind*t+Vector3(.2*swirl,.08*swirl,0))
		var distance=p.pos.distance_squared_to(eye)
		if distance<.6 or distance>8100 or axis.z.dot(p.pos-eye)>2.6: continue
		var size=p.radius*(.30+sqrt(t)*1.21)
		p.pos.y=max(p.ground+size*.44,p.pos.y)
		var c=p.tint
		if dark: c=Color(c.r*.48,c.g*.53,c.b*.64,c.a)
		c.a*=smoothstep(0,.019,t)*(1-smoothstep(.22,1.0,t))*smoothstep(.65,4.8,distance)
		# Keep the car readable as the chase camera crosses the world trail.
		if distance<reach and reach>9:
			var along=clamp((p.pos-eye).dot(sight)/reach,0,1)
			var offset=p.pos.distance_squared_to(eye+sight*along)
			c.a*=.16+.84*smoothstep(.16,2.45,offset)
		if c.a<.006: continue
		var basis=axis*Basis(Z,p.spin+.65*swirl)
		basis.x*=size
		basis.y*=size*.83
		smoke.multimesh.set_instance_transform(active,Transform(basis,p.pos))
		smoke.multimesh.set_instance_color(active,c)
		cost_area+=size*size/distance
		active+=1
	smoke.multimesh.visible_instance_count=active
	peak=max(peak,active)
