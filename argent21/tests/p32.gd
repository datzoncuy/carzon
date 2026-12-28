extends SceneTree
const Race=preload("res://race.gd")
const Profile=preload("res://profile.gd")
var errors=0
func expect(condition,message):
	if not condition:
		print("FAIL ",message)
		errors+=1
func _init(): call_deferred("run")

func navigation():
	for city in [false,true]:
		for laps in range(1,6):
			var r=Race.new()
			r.begin(3,city,6,laps,laps%4,32)
			var length=0.0
			for i in range(1024): length+=r.R.at(TAU*i/1024).distance_to(r.R.at(TAU*(i+1)/1024))
			expect(abs(length-(2883.84 if city else 739.37))<.1,"length")
			for i in range(laps*620):
				r.ticks+=1
				r.progress(0,(i+1)*TAU/620,0)
			expect(r.times[0]>0 and r.lap_times[0].size()==laps and r.gates[0]==laps*r.SECTORS,"ordered laps")
			r.begin(3,city,6,laps)
			r.progress(0,1.7,0)
			expect(r.invalid and r.times[0]==0,"skip")
			r.begin(3,city,6,laps)
			for i in range(6): r.current[i]=.1*i
			expect(r.leader()==5 and r.rank_of(0)==6,"six ranks")
			r.current[5]=4.44
			if not city: expect(preload("res://lighthouse.gd").leader(r)==5,"last slot tracking")
			r.times[2]=20
			r.times[1]=21
			expect(r.rank_of(2)==1 and r.rank_of(1)==2,"finish ordering")
	print("P32 ROUTES both maps, 1-5 laps, rank, skip, CP06")

func replay():
	var r=Race.new()
	r.begin(3,true,6,1,1,32)
	var personalities=[]
	for i in range(1,6):
		expect(not r.minds[i].role in personalities,"distinct roles")
		personalities.append(r.minds[i].role)
	for i in range(850):
		var u=r.player.test_inputs()
		u=preload("res://lab.gd").rival_inputs(r,u)
		r.step(u)
	print("P32 OVERTAKE ",r.minds[2].events," / ",r.minds[5].events)
	expect(r.minds[2].stats.success>0 and r.minds[5].stats.cancel>0 and r.minds[5].stats.retry>0,"overtake cancel retry")
	var base=0.0
	for i in range(4):
		r.begin(0,true,6,1,i,77)
		expect(r.minds[2].tempo>base,"independent difficulty")
		base=r.minds[2].tempo
	r.begin(0,true,6,1,1,32)
	r.grid[1].speed=16
	r.grid[0].speed=9
	r.grid[0].pos=r.R.at(.016,-2.27)
	for i in range(6): r.side[i]=r.R.lateral(r.grid[i].pos)
	var u=r.minds[1].drive(r,1)
	expect(u.x==0 and u.y>0,"brake for slower traffic")

func run():
	navigation()
	replay()
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.command("quick")
	g.command("map")
	g.command("back")
	g.command("model3")
	g.command("custom")
	for part in g.cfg.PARTS: g.command(part)
	g.set_plate("T-EST 327")
	expect(g.cars[3].kit.plate=="TEST 32" and g.cfg.kits[1].empty(),"plate sanitized and isolated")
	g.cfg.path="user://profile32-test.cfg"
	g.cfg.options.manual=1
	g.cfg.options.control=1
	g.cfg.improve(120.25)
	expect(g.cfg.store(),"save")
	var profile=Profile.new()
	profile.path=g.cfg.path
	profile.load_settings()
	expect(profile.car==3 and profile.options.map==1 and profile.kits[3].wheel==1 and profile.personal()==120.25 and profile.options.manual==1,"load")
	g.command("back")
	g.command("start")
	for i in range(180): g._physics_process(1.0/60)
	g.command("up")
	expect(g.race.player.gear()==2,"upshift")
	g.command("down")
	expect(g.race.player.gear()==1,"downshift")
	for i in range(4):
		g.refresh(1)
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
		expect(g.mode==i,"camera "+str(i))
		g.command("cam")
	var h=g.hud
	h.touch(1,h.rect_position+h.k*(h.zones.wheel.position+Vector2(30,81)),true)
	expect(h.axes().z>.4,"wheel")
	h.touch(1,Vector2.ZERO,false)
	g.cfg.options.control=2
	expect(h.axes().z==0 and not g.tilt_ok,"no sensor fallback")
	var v=g.race.player
	v.speed=38
	v.yaw+=1.04
	for i in range(38): v.step(1,0,0)
	expect(v.damage>0,"scrapes")
	g.command("reset")
	expect(v.damage==0 and g.race.penalty==2,"repair")
	g.command("garage")
	g.command("explore")
	g.command("traffic")
	g.start_race(true)
	expect(g.race.count==1 and g.race.free_drive,"solo")
	for i in range(2100): g.race.step(g.lab.free_inputs(g.race,v.test_inputs()))
	expect(g.R.lateral(v.pos)<-42 and g.race.gates[0]==0 and v.hits==0,"service road")
	g.command("garage")
	g.command("traffic")
	g.start_race(true)
	for i in range(120): g.race.step(Vector3.ZERO)
	expect(g.race.grid[5].speed>1 and g.race.gates[5]==0,"free traffic")
	g.command("garage")
	g.command("lab")
	var l=g.lab
	l.command("bank")
	for index in range(7,13):
		l.command("mode"+str(index))
		l.start()
		for i in range(995 if index==9 else 5): g._physics_process(1.0/60)
		g.refresh(1)
		l.snapshot()
		expect(l.row.rivals.size()==6 and l.report.map=="PORT VELORA","report")
		if index==9: expect(l.row.transitions.size()==2,"transition event")
		if index==12: expect(l.row.physics.round_trip,"kit probe")
		l.command("stop")
		expect(l.report.status=="STOPPED","stop")
		l.command("exit")
	expect(g.cfg.options.map==1 and g.cfg.options.manual==1 and g.sounds.engines.size()==7,"preferences and audio")
	print("P32 FAILURES ",errors)
	quit(1 if errors else 0)
