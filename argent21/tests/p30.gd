extends SceneTree
var app
var errors=0
func _init(): call_deferred("run")

func expect(ok,why):
	if not ok:
		print("FAIL ",why)
		errors+=1

func frame():
	for i in range(2): yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")

func tap(key):
	var h=app.hud
	if not h.zones.has(key):
		expect(false,"missing "+key)
		return
	var loc=h.rect_position+(h.zones[key].position+h.zones[key].size*.5)*h.k
	h.touch(1,loc,true)
	h.touch(1,loc,false)

func run():
	app=preload("res://main.tscn").instance()
	app.testing=true
	get_root().add_child(app)
	app.set_physics_process(false)
	app.set_process(false)
	var data=ConfigFile.new()
	var profile=preload("res://profile.gd").new()
	data.set_value("v1","best0",35.25)
	data.set_value("v1","best1",39.8)
	profile.read_values(data)
	expect(profile.best==[35.25,39.8,0.0,0.0,0.0,0.0,0.0],"two-car save migration")
	data.set_value("v1","car",2)
	data.set_value("v1","best2",38.91)
	profile.read_values(data)
	expect(profile.car==2 and abs(profile.best[2]-38.91)<.001,"third car record")
	yield(frame(),"completed")
	for car in [1,2]:
		tap("next_car")
		expect(app.carousel.active,"start carousel")
		for _i in range(26): app.refresh(.05)
		app.hud.update()
		yield(frame(),"completed")
		expect(app.cfg.car==car and not app.carousel.active,"commit carousel")
	expect(app.cfg.car==2 and app.cars[2].visible and not app.cars[0].visible,"garage selection")
	tap("lab")
	var l=app.lab
	expect(app.state=="lab" and l.car==2,"garage to lab")
	l.tier=4
	# P44 defaults OFF, explicitly choose ON before testing scoped restore.
	expect(not app.cfg.adaptive,"fresh adaptive OFF")
	app.cfg.adaptive=true
	for i in range(9):
		if i==3 and app.driver=="GLES2": continue
		yield(frame(),"completed")
		expect(l.choice==i,"choice "+str(i))
		tap("run")
		expect(app.qa=="lab" and app.race.player.variant==2,"test start")
		expect(app.cfg.adaptive==(i in [1,6]),"adaptive")
		expect(app.world.fxaa==(app.driver=="GLES3" and not i in [2,7]),"FXAA")
		expect((app.world.msaa==Viewport.MSAA_2X)==(i==7),"MSAA")
		expect(app.auto_drive==(not i in [5,6]),"driver")
		expect(l.report.manual==(i in [5,6]) and l.report.route.ends_with("manual" if i in [5,6] else "test_inputs v2"),"driver label")
		if i==0:
			# A single slow frame after simultaneous probes counts for both jobs.
			l.sampled=true
			l.persisted=true
			l.previous_frame=OS.get_ticks_usec()-51000
			l.tick()
			l.tick()
			expect(l.row.post_sensor_stalls==1 and l.row.post_store_stalls==1,"overlap")
		if i in [1,6]:
			for j in range(300): app._process(1.0/30)
			expect(l.row.adaptive_changes>=1 and l.row.min_scale<1,"resize")
		yield(frame(),"completed")
		if i in [5,6]:
			var h=app.hud
			var gas=h.zones["gas"]
			h.touch(2,h.rect_position+(gas.position+gas.size*.5)*h.k,true)
			for j in range(90): app._physics_process(1.0/60)
			expect(app.race.player.speed>1,"manual gas")
			h.touch(2,Vector2.ZERO,false)
			tap("reset")
			expect(l.row.resets==1,"manual reset")
			tap("pause")
		else: tap("stop")
		expect(l.report.status=="STOPPED" and app.cfg.car==2 and app.cfg.quality==2 and app.cfg.adaptive,"restore")
		yield(frame(),"completed")
		tap("exit")
		yield(frame(),"completed")
		tap("check")
	print("P30 FAILURES ",errors)
	quit(1 if errors else 0)
