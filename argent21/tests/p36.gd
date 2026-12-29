extends SceneTree
const V=preload("res://vehicle.gd")
const Pose=preload("res://visual_pose.gd")
var failures=0
class Pad:
	static func floor_at(_p): return 0.0
	static func at(t,lane=0): return Vector3(lane,0,-t*400)
	static func direction(_t): return 0.0
	static func lateral(_p): return 0.0
	static func angle(p): return -p.z/400.0

func expect(value,label):
	if not value:
		print("FAIL ",label)
		failures+=1

func _init(): call_deferred("run")

func trial(model,grip,lever,side,cap):
	var v=V.new()
	v.variant=model
	v.Road=Pad
	v.lane=0
	v.reset()
	v.speed=17
	v.traction=grip
	var peak=0.0
	var pose=Pose.new()
	var frame_phase=0
	for i in range(126):
		var wheel=.68 if i<39 else (-.51 if i<57 else 0.0)
		v.handbrake=lever and i<39
		pose.remember(v)
		v.step(.5,0,side*wheel)
		var u=(v.pos-pose.prev.pos)*60
		var f=v.forward()
		var beta=atan2(u.dot(f.cross(Vector3.UP)),u.dot(f))
		if abs(beta)>abs(peak): peak=beta
		if i==39: expect(sign(v.yaw)==side and sign(beta)==side,"response sign")
		frame_phase+=cap
		while frame_phase>=60:
			frame_phase-=60
			var pos=pose.sample(v,1.0-float(frame_phase)/cap).pos
			expect(pos.distance_to(v.pos)<=u.length()/60+.001,"interpolation")
	expect(abs(v.drift)<.002 and v.slide==0 and abs(v.yaw)<1.3,"settle")
	if lever: expect(abs(peak)>.135 and abs(peak)<.54,"physical slide")
	else: expect(abs(peak)<.09,"normal beta")
	return Vector3(v.pos.x*side,v.pos.z,peak*side)

func run():
	for model in range(7):
		for grip in [1.0,.90,.78,.64]:
			for lever in [true,false]:
				var standard=trial(model,grip,lever,1,60)
				for cap in [30,60,90,120]:
					Engine.target_fps=cap
					expect(standard.distance_to(trial(model,grip,lever,-1,cap))<.0001,"symmetry and cap")
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.cfg.options.map=1
	g.cfg.adaptive=false
	g.cfg.options.traffic=0
	g.cfg.options.assist=0
	g.free=true
	g.set_time(1)
	g.set_quality(4)
	g.start_race(true)
	var size=g.world.size
	var aa=g.world.msaa
	var shadows=g.valley.sunlight.shadow_enabled
	for index in [1,2,3,4]:
		g.cfg.options.fps=index
		g.set_quality(4)
		expect(Engine.target_fps==[0,30,60,90,120][index] and g.world.size==size and g.world.msaa==aa and g.valley.sunlight.shadow_enabled==shadows,"independent cap")
		for j in range(127): g.adapt(1.0/60)
		expect(g.zoom==1.0,"cap alone must not reduce quality")
	print("CAPS ",size," AA ",aa," FXAA ",g.world.fxaa," shadow ",shadows," species ",g.valley.port.species)
	expect(g.valley.port.species[0]>=15 and g.valley.port.species[2]>80,"planting")
	for model in range(7):
		g.cfg.car=model
		g.start_race(true)
		var v=g.race.player
		var c=g.cars[model]
		var e=g.effects
		var shift_peak=0.0
		v.manual=true
		for i in range(100):
			v.step(1,0,0)
			shift_peak=max(shift_peak,v.burn)
		v.shift(1)
		for _j in range(5): v.step(1,0,0)
		expect(shift_peak>0 and v.burn>.4,"launch and manual shift")
		v.manual=false
		v.reset(.24)
		v.speed=20
		for i in range(16):
			v.step(1,0,.4)
			e.sample(v,0,g.race.weather.values,4)
		expect(e.emitted==0,"ordinary corner")
		for i in range(5): v.step(0,0,0)
		g.refresh(1)
		g.update_dust(.016)
		var jets=e.jets.multimesh
		expect(jets.visible_instance_count==2,"lift afterfire")
		for i in range(2):
			var nozzle=c.outlet(i*2-1)
			var local=c.body.to_local(jets.get_instance_transform(i).origin)
			expect(local.distance_to(nozzle)<.006 and nozzle.z>1.85,"socket")
		print("SOCKET ",model," ",c.outlet(1)," lift ",v.burn)
		v.reset(.24)
		v.speed=17
		v.handbrake=true
		for i in range(41):
			v.step(1,0,.72)
			e.sample(v,0,g.race.weather.values,4)
			g.skid.sample(v,g.race.weather.values)
			g.update_dust(.016)
		expect(e.active>=4 and g.skid.multimesh.visible_instance_count>4,"smoke + strips")
		var anchor=e.pool[0].pos
		v.reset()
		expect(v.burn==0,"instant flame reset")
		for i in range(12): g.update_dust(.016)
		expect(e.active>0 and e.pool[0].pos.distance_to(anchor)<2.0 and e.jets.multimesh.visible_instance_count==0,"detached")
		# P38 dry puffs live up to 2.93 s. Check complete retirement at 3 s,
		# including particles temporarily behind the chase camera.
		for i in range(176): g.update_dust(.016)
		for p in e.pool: expect(p.age>=p.life,"expired puff")
		expect(e.active==0 and v.burn==0,"decay and reset")
	print("P36 FAILURES ",failures)
	quit(1 if failures else 0)
