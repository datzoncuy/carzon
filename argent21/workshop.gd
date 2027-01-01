extends Reference
const P=preload("res://velora.gd")
const FRAME_TICKS=110
const END=-10.0
const OUT=8.0
const CLEARED=6.3
var frame=P.shop_frame()
var state="idle"
var ticks=0
var door=0.0
var start=Vector3.ZERO
var heading=0.0
var saved_mode=0
var saved_gear=1
var leave=false
var armed=true
var inhibit=false
var anchor
var blocked=0
var panel=0.0
var from_orbit=null
var path_tick=0

func editing(): return state=="customize"
func locked(): return not state in ["idle","opening","ready","outside"]
func go(next):
	state=next
	ticks=0

func reset(g):
	go("idle")
	door=0
	armed=true
	inhibit=false
	leave=false
	panel=0
	blocked=0
	if g.valley.port and is_instance_valid(g.valley.port.bay.shutter):
		g.valley.port.bay.shutter.translation.y=0
		g.valley.port.bay.parked=false

func shutter(g,open):
	door=move_toward(door,1.0 if open else 0.0,1.0/82)
	g.valley.port.bay.shutter.translation.y=5.16*smoothstep(0,1,door)

func approach(g):
	var v=g.race.player
	var q=frame.xform_inv(v.pos)
	var angle=wrapf(v.yaw-P.BAY,-PI,PI)
	# OUT is beyond the capture line but still within the outer approach
	# sensor. Require actual inward travel, not a delay or a new race.
	if state=="outside":
		if q.z>CLEARED or abs(q.x)>6: armed=true
		if q.z>14 or abs(q.x)>10:
			go("idle")
		elif armed and v.speed>.12 and abs(angle)<.84 and q.z<OUT-.02:
			go("idle")
		else: return
	if not armed: return
	var near=q.z>0 and q.z<12 and abs(q.x)<4.7 and abs(angle)<.84 and v.speed>=-.05 and v.speed<9
	if not near:
		shutter(g,false)
		go("idle")
		return
	shutter(g,true)
	go("ready" if door>=1 else "opening")
	# The unsupervised centre cannot cross the stop line. At low speed
	# hold safely while the shutter finishes rising, even with Auto Gas.
	if q.z>4.9 or abs(q.x)>2.0 or abs(angle)>.47 or v.speed>5.7 or v.speed<-.05: return
	if q.z<3.40 and v.speed>=0:
		v.speed=0
		g.aid.clear()
	if state!="ready": return
	for i in range(1,g.race.count):
		if frame.xform_inv(g.race.grid[i].pos).length()<16: return
	start=q
	heading=angle
	saved_mode=g.mode
	saved_gear=v.selected_gear
	anchor=[g.camera.translation,g.camera.translation-g.camera.transform.basis.z*7,g.camera.fov]
	leave=false
	panel=0
	path_tick=0
	from_orbit=null
	v.speed=0
	v.throttle=0
	v.burn=0
	v.heat=0
	v.handbrake=false
	v.slide=0
	v.drift=0
	v.yaw_rate=0
	v.rear_slip=0
	g.hud.held.clear()
	g.hud.zones.clear()
	g.aid.clear()
	g.cut_motion()
	g.effects.clear()
	g.valley.port.bay.parked=true
	go("capture")

func exit_shop(g):
	if not editing(): return
	if g.cfg.plate(g.plate_entry.text)!=g.cfg.kits[g.cfg.car].get("plate","CARZON"): g.close_plate()
	if not g.testing and not g.cfg.store():
		g.dropped=true
		return
	g.dropped=false
	from_orbit=orbit_camera(g)
	g.change("play")
	g.orb.reset()
	go("exit_open")

func clear_path(g,p):
	var q=frame.xform_inv(p)
	# Swept steps below 10 cm. Conservative oriented exterior (wing + mirrors).
	if abs(q.x)>2.3 or q.z<END-.01 or q.z>OUT+.01: return false
	if abs(q.z)<3.1 and door<1: return false
	for i in range(1,g.race.count):
		if g.race.grid[i].pos.distance_squared_to(p)<36: return false
	return true

func move_car(g,q,angle,reverse):
	var v=g.race.player
	var dest=frame.xform(q)
	var step=dest.distance_to(v.pos)
	if step>.115 or not clear_path(g,dest):
		v.speed=0
		blocked+=1
		return false
	blocked=0
	v.speed=step*60*(-1 if reverse else 1)
	v.steer=clamp((angle+P.BAY-v.yaw)*46,-.65,.65)
	v.pos=dest
	v.yaw=P.BAY+angle
	v.brake=step<.006
	v.wheel_radians=fmod(v.wheel_radians+v.speed/20.7,TAU)
	v.distance+=step
	v.suspension(0,0,false)
	return true

func step(g):
	var v=g.race.player
	ticks+=1
	if blocked>90 or ticks>660:
		# External obstruction: stop with an interlocked door. Retry reverse
		# on the recorded path. A normal recovery reset is a last resort.
		if state=="reverse":
			g.race.restore(0)
			g.cut_motion()
			go("closing")
		else:
			leave=true
			go("exit_open")
		blocked=0
	match state:
		"capture":
			if ticks>=FRAME_TICKS:
				if leave: go("exit_open")
				else: go("enter")
		"enter":
			var k=smoothstep(0,1,(path_tick+1)/246.0)
			var align=smoothstep(0,.54,k)
			var q=Vector3(start.x*(1-align),0,lerp(start.z,END,k))
			if move_car(g,q,heading*(1-align),false): path_tick+=1
			if path_tick>=246:
				v.speed=0
				v.steer=0
				v.brake=false
				go("park")
		"park":
			shutter(g,false)
			if door<=0:
				if leave: go("exit_open")
				else:
					go("customize")
					g.orb.reset()
					g.orb.yaw=2.23
					g.orb.pitch=.295
					g.change("custom")
		"exit_open":
			shutter(g,true)
			if door>=1 and ticks>=52:
				start=frame.xform_inv(v.pos)
				heading=wrapf(v.yaw-P.BAY,-PI,PI)
				go("reverse")
		"reverse":
			var next=ticks
			var k=smoothstep(0,1,next/286.0)
			if not move_car(g,start.linear_interpolate(Vector3(0,0,OUT),k),heading*(1-k),true):
				ticks-=1
			elif next>=286:
				v.speed=0
				v.steer=0
				v.brake=false
				v.reverse_hold=0
				go("closing")
		"closing":
			if abs(frame.xform_inv(v.pos).z)>=3 or abs(frame.xform_inv(v.pos).x)>6: shutter(g,false)
			if door<=0:
				g.mode=saved_mode
				v.selected_gear=saved_gear
				g.cut_motion()
				g.hud.held.clear()
				g.hud.zones.clear()
				g.aid.clear()
				g.valley.port.bay.parked=false
				inhibit=true
				armed=frame.xform_inv(v.pos).z>CLEARED
				go("outside")

func orbit_camera(g):
	var o=g.orb
	var delta=Vector3(sin(o.yaw)*cos(o.pitch),sin(o.pitch),cos(o.yaw)*cos(o.pitch))
	var target=Vector3(0,.76,END)
	var radius=clamp(6.28-o.zoom+(g.cars[g.cfg.car].extent-2.3),4.85,6.78)
	# Reserve the perimeter for machinery. Compensate the swept side-wall
	# clearance in the field of view so the far zoom still frames the car.
	var safe=min(radius,5.46/max(.01,abs(delta.x)))
	var eye=target+delta*safe
	var side=Vector3(cos(o.yaw),0,-sin(o.yaw))
	var offset=clamp((g.hud.m+334)/g.hud.width,.23,.45)
	var base=max(44.0,56.0/g.screen.aspect()+13.0)+o.pitch*7
	return [frame.xform(eye),frame.xform(target-side*offset*4.25),rad2deg(2*atan(tan(deg2rad(base*.5))*radius/safe))]

func blend(a,b,t):
	return [a[0].linear_interpolate(b[0],t),a[1].linear_interpolate(b[1],t),lerp(float(a[2]),float(b[2]),t)]

func camera(g,normal):
	var q=frame.xform_inv(g.race.player.pos)
	var indoor=[frame.xform(Vector3(4.94,2.78,-14)),frame.xform(Vector3(0,.76,q.z)),52.0]
	if state=="capture":
		var t=ticks/float(FRAME_TICKS)
		# Pass above the windscreen, then thread the centre of the open rail.
		var mid=[frame.xform(Vector3(1.64,3.9,.32)),frame.xform(Vector3(.0,.84,q.z)),68.0]
		var high=[frame.xform(Vector3(2.15,3.94,q.z+1.5)),frame.xform(Vector3(.0,.80,q.z)),66.0]
		if t<.29: return blend(anchor,high,smoothstep(0,.29,t))
		if t<.52: return blend(high,mid,smoothstep(.29,.52,t))
		return blend(mid,indoor,smoothstep(.52,1,t))
	if editing(): return blend(indoor,orbit_camera(g),smoothstep(0,1,panel))
	if state=="exit_open" and from_orbit: return blend(from_orbit,indoor,smoothstep(0,48,ticks))
	if state=="reverse" and q.z>-.6:
		var mid=[frame.xform(Vector3(1.65,3.78,.28)),frame.xform(Vector3(0,.75,q.z)),64.0]
		if q.z<4.2: return blend(indoor,mid,smoothstep(-.6,4.2,q.z))
		var high=[frame.xform(Vector3(2.1,3.65,q.z+1.7)),frame.xform(Vector3(0,.71,q.z)),66.0]
		if q.z<6.6: return blend(mid,high,smoothstep(4.2,6.6,q.z))
		return blend(high,normal,smoothstep(6.6,8,q.z))
	if state=="closing": return normal
	return indoor
