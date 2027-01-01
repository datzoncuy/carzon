extends SceneTree
const L=preload("res://lab.gd")
const V=preload("res://vehicle.gd")
const P=preload("res://profile.gd")
const R=preload("res://road.gd")
const Race=preload("res://race.gd")
var errors=0
var g
class Cache:
	var id
	var reply=""
	func sdk(): return 36
	func sample(token,_full):
		id=token
		return token
	func snapshot(): return reply

func expect(ok,label):
	if not ok:
		print("FAIL ",label)
		errors+=1

func _init(): call_deferred("run")

func pose():
	var v=V.new()
	var visual=preload("res://visual_pose.gd").new()
	v.wheel_radians=TAU-.15
	v.yaw=PI-.01
	visual.remember(v)
	v.pos=Vector3(.68,0,0)
	v.yaw=-PI+.01
	v.wheel_radians=.15
	var sample=visual.sample(v,.5)
	expect(abs(sample.pos.x-.34)<.001 and abs(v.pos.x-.68)<.001,"visual midpoint only")
	expect(abs(cos(sample.wheel_radians)-1)<.001 and cos(sample.yaw)<-.999,"wrapped yaw and wheel")
	v.impact=1
	expect(visual.sample(v,.1)==v,"impact cut")
	v.impact=0
	v.pos=Vector3(31,0,0)
	expect(visual.sample(v,.1)==v,"teleport cut")
	g.start_race(true)
	g._physics_process(.016)
	g.command("cam")
	g.refresh(.016)
	expect(g.blend==1 and g.mode==1,"camera switch")
	g.command("reset")
	expect(g.cars[g.cfg.car].translation==g.race.player.pos and not g.player_pose.ready,"reset")
	g.command("pause")
	g.command("back")
	expect(g.snap_camera,"resume")
	g.command("restart")
	expect(g.blend==1 and g.race.ticks==0,"restart")
	g.open_garage()
	var stat={"fps":59.5,"p95_ms":18.0,"p99_ms":22.0,"low1_fps":50.0,"stalls":0,"min_scale":.71}
	expect(L.qualifies(stat,60),"target inclusive")
	for key in ["fps","p95_ms","p99_ms","low1_fps","stalls"]:
		var changed=stat.duplicate()
		changed[key]+= -1 if key in ["fps","low1_fps"] else 1
		expect(not L.qualifies(changed,60),"reject "+key)
	# P44 is explicitly opt-in and only adapts during driving. Exercise the
	# original pressure/cooldown invariant in the actual valid session state.
	var saved_adaptive=g.cfg.adaptive
	g.cfg.adaptive=false
	g.set_quality(4)
	g.start_race(true)
	for _i in range(65): g.adapt(.0334)
	expect(g.zoom==1,"adaptive OFF fixed during driving pressure")
	g.cfg.adaptive=true
	g.set_quality(4)
	g.adapt(.1)
	for _i in range(118): g.adapt(1.0/60)
	expect(g.zoom==1,"single stall cannot trigger resize")
	for _i in range(65): g.adapt(.0334)
	var reduced=g.zoom
	for _i in range(70): g.adapt(.0334)
	expect(reduced<1 and g.zoom==reduced,"resize cooldown")
	g.cfg.adaptive=saved_adaptive
	g.set_quality(4)
	g.open_garage()

func scenery():
	var alpine=g.valley.alpine
	var b=g.valley.beacon
	var path=alpine.footway
	var cabin=R.at(1.8,28)
	cabin.y=.71
	expect(path.size()==33 and path[0].distance_to(cabin+Vector3.BACK*4.52)<.001,"porch")
	expect(path[32].distance_to(alpine.shore)<.002 and abs(R.lateral(path[32])-7.72)<.01,"shore connection")
	for j in range(1,33):
		var delta=path[j]-path[j-1]
		expect(delta.y>0 and delta.y<.21 and delta.z>.26 and delta.z<.58 and path[j].y>.60 and R.lateral(path[j])>7.6,"tread "+str(j))
		var side=R.lateral(path[j])
		if side>8 and side<17:
			var t=R.angle(path[j])
			var bank=lerp(R.height(t,8)-.12,R.height(t,17)-28,(side-8)/9)
			expect(path[j].y>bank-.04,"bank clearance")
	print("LANDING ",path[0]," to ",path[32]," rise ",path[1].y-path[0].y)
	b.lod(b.origin,2)
	expect(b.fine.visible,"tower detail")
	b.lod(Vector3(450,0,0),4)
	expect(not b.fine.visible,"tower cull")
	var test=P.new()
	test.path="user://qa-time.cfg"
	for i in range(4):
		g.set_time(i)
		test.daytime=i
		expect(test.store(),"time write")
		test.daytime=-1
		test.load_settings()
		expect(test.daytime==i,"time restore")
		expect(b.active==(i>=2) and b.shaft.visible==b.active,"activation")
		expect(g.valley.environment.glow_enabled==false,"no full-screen glow")
		for car in g.cars: expect(car.dark_hour==b.active,"projector")
	g.set_time(1)

func drive(id,hour):
	g.command("model"+str(id))
	g.command("lab")
	var lab=g.lab
	lab.selection=6
	lab.daytime=hour
	lab.start()
	var b=g.valley.beacon
	var control=Race.new()
	control.begin(id,false,6)
	var yielded=false
	var previous=-1
	var sweep_samples=0
	var following=0
	var previous_aim=b.aim
	for _i in range(2600):
		var input=control.player.test_inputs()
		if control.current[0]>4.37 and not yielded:
			if not control.leading(): yielded=true
			else:
				input.x=0
				input.y=.88
		control.step(input)
		g._physics_process(1.0/60)
		if g.laps>0: break
		if _i%4!=0: continue
		g.refresh(4.0/60)
		expect(control.gates==g.race.gates and control.player.pos==g.race.player.pos and control.cpu.pos==g.race.cpu.pos,"race invariant")
		if b.target>=0:
			expect(b.target==g.race.leader(),"leader")
			var lead=g.race.grid[b.target]
			if b.aim.distance_to(previous_aim)>.001: sweep_samples+=1
			if b.tracking and b.aim.distance_to(lead.pos)<3: following+=1
			expect(b.aim.distance_to(b.shaft.to_global(Vector3.FORWARD))<.001,"beam axis")
			if previous!=b.target and previous>=0: expect(b.aim.distance_to(previous_aim)<32,"bounded tracking handoff")
		previous=b.target
		previous_aim=b.aim
	var t=lab.row.tracking
	print("TRACK ",id," ",hour," ",t.events," sweep ",sweep_samples," events ",b.pass_events)
	expect(g.laps==1 and control.times[0]>0 and control.gates[0]==8 and t.errors==0,"one lap and timing")
	if hour>=2: expect(t.handoffs>=1 and t.exits==1 and t.last==-1 and sweep_samples>55 and following>24 and b.pass_events==1,"one cue, moving beam and sustained leader tracking")
	else: expect(t.player==0 and t.cpu==0,"no day light")
	lab.command("stop")
	expect(g.cfg.daytime==1,"restore time")
	lab.command("exit")
	lab.command("exit")

func sensors():
	g.command("lab")
	var l=g.lab
	l.bridge=Cache.new()
	l.command("mode0")
	l.command("run")
	l.tick()
	var token=l.bridge.id
	l.bridge.reply=str(token-1)+",3,490,-1,110,0,0,0"
	l.next_poll=0
	l.tick()
	expect(g.qa=="lab" and l.row.sensor_replies==0,"stale rejected")
	l.bridge.reply=str(token)+",1,372,87312,23021,1800,81235,79435"
	l.next_poll=0
	l.tick()
	expect(l.row.sensor_replies==1 and l.row.pss_peak_kib==87312 and abs(l.row.worker_max_ms-81.235)<.001,"worker timing")
	l.last_reply-=7000000
	l.tick()
	expect(l.report.status=="SENSOR TIMEOUT","timeout")
	l.command("exit")
	l.start()
	l.tick()
	l.bridge.reply=str(l.bridge.id)+",1,451,-1,23021,1800,1810,10"
	l.next_poll=0
	l.tick()
	expect(l.report.status=="THERMAL STOP","battery")
	l.bridge=null

func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	pose()
	scenery()
	for i in range(3): drive(i,2+i%2)
	drive(2,0)
	sensors()
	print("P31 FAILURES ",errors)
	quit(1 if errors else 0)
