extends SceneTree
const Race=preload("res://race.gd")
const Profile=preload("res://profile.gd")
const Driver=preload("res://driver.gd")
const Port=preload("res://velora.gd")
var errors=0
func expect(ok,msg):
	if not ok:
		print("FAIL ",msg)
		errors+=1
func _init(): call_deferred("run")

func handling():
	var d=Driver.new()
	var r=Race.new()
	r.begin(4,true,1,1,2,41,true)
	var v=r.player
	v.manual=true
	expect(d.apply(r,Vector3.ZERO,false,0)==Vector3.ZERO,"passive default")
	for k in range(30): d.apply(r,Vector3.ZERO,false,3)
	expect(d.feed>.98,"smooth launch")
	expect(d.apply(r,Vector3(1,1,0),false,3)==Vector3(0,1,0),"brake priority")
	var resume=d.apply(r,Vector3.ZERO,false,3)
	expect(resume.x>0 and resume.x<.12,"progressive resume")
	v.speed=-2
	expect(d.apply(r,Vector3.ZERO,false,3).x==0,"reverse")
	v.speed=0
	expect(d.apply(r,Vector3.ZERO,false,3).x==0,"reverse latch")
	d.apply(r,Vector3(1,0,0),false,3)
	v.speed=17
	v.pos=Port.at(.2,-48)
	for k in range(80): expect(d.apply(r,Vector3.ZERO,false,3).z==0,"service")
	v.reset(.32)
	v.speed=18
	for k in range(40): expect(d.apply(r,Vector3.ZERO,false,3).z==0,"junction")
	d.clear()
	v.reset(.46)
	v.speed=18
	for k in range(50): d.apply(r,Vector3.ZERO,false,3)
	expect(abs(d.correction)<=.185 and abs(d.correction)>.0001,"soft correction")
	expect(d.apply(r,Vector3(0,0,-1),false,3).z==-1 and d.correction==0,"manual override")
	expect(d.apply(r,Vector3.ZERO,true,3)==Vector3.ZERO,"lever override")
	for model in range(7):
		r.begin(model,false,1)
		for k in range(12):
			d.apply(r,Vector3.ZERO,true,0)
			r.step(Vector3(0,0,.8))
		expect(v.slide==0,"no low speed drift")
		v.speed=18
		for k in range(22):
			d.apply(r,Vector3.ZERO,true,0)
			r.step(Vector3(.25,0,.69))
		var peak=abs(v.drift)
		expect(peak>.065 and peak<.56 and v.slide>.4,"drift builds")
		for k in range(48):
			d.apply(r,Vector3.ZERO,false,0)
			r.step(Vector3(0,0,-.25 if k<10 else 0))
		expect(v.slide==0 and abs(v.drift)<.055 and abs(r.R.lateral(v.pos))<5.6,"recovery")
		print("DRIFT ",model," ",rad2deg(peak)," recovery ",v.drift," hits ",v.hits)
		v.reset()
		expect(v.slide==0 and v.drift==0 and not v.handbrake,"reset")

func race_clock():
	for city in [false,true]:
		var expected=""
		for cap in [30,60,90,120]:
			var race=Race.new()
			Engine.target_fps=cap
			race.begin(3,city,6,2,2,55)
			var ticks=0
			for frame in range(cap*8):
				ticks+=60
				while ticks>=cap:
					ticks-=cap
					race.step(race.player.test_inputs())
			for i in range(1,6): expect(race.minds[i].ticks_driven==480,"AI cadence")
			var result=str(race.current)
			if expected=="": expected=result
			expect(race.ticks==480 and result==expected,"identical fixed steps")
		print("CLOCK ",city," ",expected)

# Port snow exposed repeated rail strikes by the V8 on the first hairpin.
func snow_entry():
	var r=Race.new()
	r.begin(4,true,6,2,2,87)
	r.weather.begin(5,0,87)
	r.player.reset(.42)
	r.current[0]=.42
	r.last[0]=.42
	for k in range(2700): r.step(r.player.test_inputs())
	for i in range(1,6):
		expect(r.grid[i].hits==0 and r.minds[i].ticks_driven==2700,"snow approach")
		expect(r.current[i]>1.4,"snow pace")

func run():
	snow_entry()
	handling()
	race_clock()
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	var cfg=Profile.new()
	cfg.path="user://p35-test-profile.cfg"
	cfg.read_values(ConfigFile.new())
	expect(cfg.options.assist==0 and cfg.options.fps==0,"old save")
	cfg.options.fps=4
	cfg.options.assist=2
	expect(cfg.store(),"save")
	cfg.options.assist=0
	cfg.load_settings()
	expect(cfg.options.assist==2 and cfg.options.fps==4,"reload")
	g.cfg.options=cfg.options.duplicate()
	g.set_quality(3)
	expect(Engine.target_fps==120 and Engine.iterations_per_second==60,"cap")
	g.cfg.options.map=1
	g.cfg.car=4
	g.start_race(true)
	var h=g.valley.port
	var models={}
	var closest=100.0
	for i in range(h.parked.size()):
		var entry=h.parked[i]
		models[entry[0]]=true
		expect(abs(Port.lateral(entry[1]))>11.4 and not Port.allowed(entry[1]),"parking clearance")
		for j in range(i):
			closest=min(closest,entry[1].distance_to(h.parked[j][1]))
	expect(closest>2.48 and models.size()==7,"parking variation spacing")
	print("PARK ",h.parked.size()," ",models," min ",closest)
	var clear=999.0
	for row in h.fence_lines:
		for j in range(21):
			clear=min(clear,-Port.lateral(row[0].linear_interpolate(row[1],j*.05))-Port.HALF)
	expect(clear>4.8 and h.fence_lines.size()>400,"guardrail")
	for i in range(22): g._physics_process(1.0/60)
	expect(g.race.player.throttle>.7,"assisted throttle")
	g.command("pause")
	expect(g.aid.feed==0,"paused")
	g.command("back")
	g.race.player.speed=18
	g.hud.held={0:"drift",1:"left"}
	for i in range(21): g._physics_process(1.0/60)
	expect(g.race.player.slide>.2 and g.skid.multimesh!=null,"manual skids")
	g.command("reset")
	expect(g.race.player.slide==0 and g.aid.feed==0,"reset assist")
	g.cfg.options.map=0
	g.start_race(true)
	g.set_time(3)
	var b=g.valley.beacon
	var r=g.race
	r.current[5]=4.65
	r.grid[5].reset(4.65)
	for i in range(80): b.follow(r,null,null,.04,true)
	expect(b.target==5 and b.aim.distance_to(r.grid[5].pos)<1.0,"AI track")
	r.current[1]=4.51
	b.follow(r,null,null,.04,true)
	expect(b.target==5,"nonleader")
	r.current[0]=4.72
	r.player.reset(4.72)
	for i in range(38): b.follow(r,null,null,.04,true)
	expect(b.target==0 and b.pass_events==1 and b.aim.distance_to(r.player.pos)<1.0,"handoff")
	r.player.speed=-3
	b.follow(r,null,null,.04,true)
	expect(b.target==-1,"reverse")
	r.current[0]=5.6
	for i in range(70): b.follow(r,null,null,.1,true)
	r.current[0]=TAU+4.6
	r.player.reset(4.6)
	b.follow(r,null,null,.04,true)
	expect(b.target==0 and b.pass_events==2,"next lap")
	r.recovery=60
	b.follow(r,null,null,.04,true)
	expect(b.target==-1,"reset suppresses lock")
	r.free_drive=true
	b.follow(r,null,null,.04,true)
	expect(b.target==-1,"independent free sweep")
	print("P35 FAILURES ",errors)
	quit(1 if errors else 0)
