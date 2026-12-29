extends SceneTree
const R=preload("res://velora.gd")
const V=preload("res://vehicle.gd")
const D=R.PLAN
# A fixture drives the real 60 Hz vehicle model in both directions.
# Set a start once per trip, then use only gas, brake, steer and lever.
var failed=0
func expect(ok,why):
	if not ok:
		print("FAIL ",why)
		failed+=1
func spawn(model,p,dir,speed):
	var v=V.new()
	v.variant=model
	v.Road=R
	v.free_drive=true
	v.pos=D.world(p)
	v.yaw=dir.angle()-PI*.5
	v.speed=speed
	v.suspension(0,0,true)
	return v

func drift(v,side):
	var gas=(.42+v.speed*v.speed*.0029+2.72+v.slide*1.68+(17.8-v.speed)*3.3)/([8.65,10.8,7.95,13.65,9.62,12.44,12.85][v.variant]-v.speed*.116)
	v.handbrake=true
	v.step(clamp(gas,0,1),0,side*.8)

func circles(model,side):
	var v=spawn(model,D.ring+Vector2(14 if model==4 else 16,-8*side),Vector2.DOWN*side,17.8)
	var lo=100.0
	var hi=0.0
	var beta=2.0
	var angle=0.0

	var n=0
	while angle<3.2*TAU and n<2400 and v.hits==0:
		var old=D.flat(v.pos)-D.ring
		drift(v,side)
		var p=D.flat(v.pos)-D.ring
		lo=min(p.length(),lo)
		hi=max(p.length(),hi)
		if n>50: beta=min(abs(v.drift),beta)
		angle+=side*old.angle_to(p)
		n+=1
	print("DRIFT ",model," ",side," r=",lo,"..",hi," betaMin=",rad2deg(beta)," rotations=",angle/TAU," ticks=",n," hits=",v.hits)
	expect(angle>=3*TAU and beta>.2 and v.hits==0,"3 circles")
	v.handbrake=false
	for _i in range(200):
		v.step(0,1,side*.52)
		if v.speed<=.1: break
	print("RECOVERY ",model," ",side," r=",D.flat(v.pos).distance_to(D.ring)," hit=",v.hits," slip=",v.drift)
	expect(v.hits==0 and abs(v.drift)<.04,"recovery")

var legs=[]
var ticks=0

# Pure pursuit, braking for stops. Reverse includes the normal pedal latch.
func drive(v,route,reverse=false,pace=4.0):
	if v.hits: return
	var index=0
	var dir=-1 if reverse else 1
	var look=4.3
	var goal=route[-1]
	var tick=0
	var old=v.pos
	while tick<8200 and not v.hits:
		var p=D.flat(v.pos)
		var left=p.distance_to(goal)
		if left<.23 or (index==route.size()-1 and left<1.4 and (goal-p).dot(D.flat(v.forward())*dir)<0):break
		while index<route.size()-1 and p.distance_to(route[index])<look:
			index+=1
		var offset=route[index]-p
		var err=(D.flat(v.forward())*dir).angle_to(offset)
		var wheel=dir*clamp(atan(2.0*v.WHEELBASE*sin(err)/max(look,offset.length()))/v.lock_angle(),-1,1)
		var desired=clamp(left*.95,.6,pace)
		var diff=desired-dir*v.speed
		var gas=clamp(.079+diff*.6,0,1)
		var pedal=clamp(-diff*.7,0,1)
		if reverse:
			gas=clamp(-diff*.46,0,1)
			pedal=clamp(diff*.76,0,1) if gas==0 else 0.0
		v.step(gas,pedal,wheel)
		tick+=1
	for i in range(90):
		if abs(v.speed)<.05:break
		var brake=Vector3(1,0,0) if reverse else Vector3(0,1,0)
		v.step(brake.x,brake.y,0)
	ticks+=tick
	legs.append(ticks)
	var miss=D.flat(v.pos).distance_to(goal)
	if v.hits or miss>=.8 or tick>=8200: print("BLOCK ",v.variant," ",old," to ",goal," at ",D.flat(v.pos)," heading ",D.flat(v.forward())," next ",route[index]," local ",R.lateral(v.pos)," hits ",v.hits," ticks ",tick)
	expect(not v.hits and miss<.8 and tick<8200,"navigation")

func road(t,side=0.0):
	return D.flat(R.at(t,side))

func ring_route(side):
	var path=[road(.043),road(.061,-1),road(.077,-7),road(.08,-19),Vector2(435,37),Vector2(427,33+side*9)]
	for j in range(38 if side>0 else 34):
		var angle=side*(PI*.25+j*TAU/20)
		path.append(D.ring+Vector2.RIGHT.rotated(angle)*19)
	path+=[Vector2(420,52),Vector2(422,63),Vector2(426,78),Vector2(429,90),Vector2(430,103),Vector2(431,109),Vector2(436,113),Vector2(444,113.8),Vector2(453,113.8),Vector2(456.5,110),Vector2(457.79,105),Vector2(457.79,99),Vector2(457.79,91.5)]
	return path

func route_trial(model,side):
	ticks=0
	legs=[]
	var v=spawn(model,road(.024),road(.025)-road(.024),4)
	var path=ring_route(side)
	drive(v,path,false,5)
	drive(v,[Vector2(457.79,102),Vector2(458.5,111),Vector2(459.5,115),Vector2(461.6,120),Vector2(466,122),Vector2(468.5,122)],true,3.2)
	var to_shop=[Vector2(460,122),Vector2(453,121.4),Vector2(443,121.4),Vector2(437,121.4),Vector2(432,124),Vector2(429,130)]
	for p in D.route:
		if p.y>=134 and p.distance_to(D.door)>12:to_shop.append(p)
	to_shop.append(D.shop(.25,-5))
	drive(v,to_shop,false,5)
	if not v.hits:
		var local=R.shop_frame().xform_inv(v.pos)
		expect(abs(local.x)<2 and local.z<6 and abs(v.yaw-R.BAY)<.47,"A1 alignment")
		print("TO BAY model ",model," sign ",side," lengths ",legs," shop ",R.shop_frame().xform_inv(v.pos)," heading ",rad2deg(v.yaw-R.BAY))
		drive(v,[D.shop(2,-14),D.shop(4,-21),D.shop(9,-28),Vector2(342,246),Vector2(349,246),Vector2(353,251),Vector2(354,258)],true,3.2)
		var home=[Vector2(353,245),Vector2(355,239),Vector2(361,234)]
		for i in range(D.route.size()-1,-1,-1):
			var p=D.route[i]
			if p.y<=230 and p.y>=167:home.append(p)
		home+=[Vector2(428,160),Vector2(436,157),road(.34,-35),road(.34,-22),road(.34,-10),road(.35,-3),road(.37)]
		drive(v,home,false,5)

func turning(model):
	# At 4 m/s the output is rack-limited. Measure settled curvature on
	# the actual lane instead of inferring it from the body mesh.
	var v=spawn(model,D.ring+Vector2(27,0),Vector2.DOWN,4)
	var meters=0.0
	var rotation=0.0
	for i in range(320):
		var prev=v.pos
		var angle=v.yaw
		v.step(clamp(.06+(4-v.speed)*.7,0,1),0,1)
		if i>=80:
			meters+=v.pos.distance_to(prev)
			rotation+=wrapf(v.yaw-angle,-PI,PI)
	var radius=meters/rotation
	print("TURN car ",model," speed ",v.speed," radius ",radius," hits ",v.hits)
	expect(v.hits==0 and radius>4 and radius<9,"turning room")

func _init():
	D.prepare(R)
	for model in range(7):
		turning(model)
		for side in [-1,1]:
			route_trial(model,side)
		if model in [4,6]:
			for side in [-1,1]: circles(model,side)
	for i in range(896):
		var t=i*D.STATION
		var heading=Vector3.FORWARD.rotated(Vector3.UP,R.direction(t))
		for side in [-5.5,5.5]:
			expect(R.allowed(R.at(t,side),heading),["open main lane",i,side])
	for t in R.EXITS:
		for i in range(48):expect(R.allowed(R.at(t,-i),R.at(t,-1)-R.at(t)),[t,i])
	for p in D.BAYS+[D.ring,Vector2(441,117.5),Vector2(448,95),Vector2(459.5,86)]:
		expect(not R.allowed(D.world(p),Vector3.RIGHT),["solid",p])
	print("ROUTE failures ",failed)
	quit(1 if failed else 0)
