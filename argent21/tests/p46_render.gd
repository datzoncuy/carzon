extends "res://tests/p45_perf.gd"
# Copy this fixture into the pinned checkout too. All captures are real draws.
func setup(map,hour,weather,traffic,cap):
	g.cfg.options.map=map
	g.cfg.options.weather=weather
	g.cfg.options.climate=0
	g.cfg.options.racers=6
	g.cfg.options.camera=0
	g.cfg.options.difficulty=3
	g.cfg.options.traffic=int(traffic)
	g.cfg.car=3
	g.cfg.adaptive=false
	g.free=not traffic
	g.auto_drive=true
	g.set_time(hour)
	g.set_quality(5)
	g.apply_cap(cap)
	g.start_race(true)
	g.valley.beacon.time=0.0
	g.valley.beacon.bearing=1.2
	g.valley.beacon.elevation=-.13
	g.valley.beacon.reach=108.0
	if g.valley.port: g.valley.port.elapsed=0.0
	g.refresh(1.0)

func run():
	out=OS.get_environment("P46_OUT")
	Directory.new().make_dir_recursive(out)
	deterministic_visual=true
	seed(32)
	VisualServer.set_shader_time_scale(0)
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.cfg.car=3
	g.cfg.kits[3]={"legacy":Color(.911865,.145299,0),"paint":Color("e92500"),"finish":2,"rim":0,"caliper":4,"spoiler":0,"body":1,"tint":0,"front_mm":-96,"rear_mm":-96,"plate":"CARZON"}
	g.rebuild()
	var map=int(OS.get_environment("P46_MAP"))
	if g.driver=="GLES3" and OS.get_environment("P46_NARROW")!="1":
		check(not ProjectSettings.get_setting("rendering/quality/depth_prepass/enable") and ProjectSettings.get_setting("rendering/quality/shading/force_vertex_shading"),"mobile project settings")
	var narrow=OS.get_environment("P46_NARROW")=="1"
	var expected=Vector2(3600,1620) if g.driver=="GLES3" else g.Quality.qualify(Vector2(2400,1080),5,"GLES2","Android").size
	for hour in ([3] if narrow else range(4)):
		for weather in ([0] if narrow else range(6)):
			setup(map,hour,weather,true,60)
			check(g.screen==Vector2(2400,1080) and g.world.size==expected and not g.cfg.adaptive,"fixed qualified world")
			for tick in [120,180]:
				for i in range(120 if tick==120 else 60): g._physics_process(1.0/60)
				g.refresh(1.0)
				yield(snap("map-%d-hour-%d-weather-%d-tick-%d"%[map,hour,weather,tick]),"completed")
	if not narrow:
		for camera in range(4):
			g.mode=camera
			g.snap_camera=true
			g.refresh(1.0)
			yield(snap("camera-%d"%camera),"completed")
		g.open_garage()
		g.refresh(1.0)
		yield(snap("lobby"),"completed")
		g.change("custom")
		g.refresh(1.0)
		yield(snap("custom"),"completed")
		g.change("options")
		yield(snap("settings"),"completed")
		setup(map,3,0,true,60)
		g.change("intro")
		for t in [.15,2.45,3.35,4.45]:
			g.intro_camera(t)
			yield(snap("intro-"+str(t)),"completed")
	var f=File.new()
	check(f.open(out+"/measurements.json",File.WRITE)==OK,"measurements")
	f.store_string(JSON.print({"driver":g.driver,"rows":rows,"source":OS.get_environment("P46_SOURCE"),"checks":checks,"failures":failures,"depth_prepass":ProjectSettings.get_setting("rendering/quality/depth_prepass/enable")}, "  "))
	f.close()
	print("P46 CHECKS ",checks," FAILURES ",failures)
	quit(0 if failures==0 else 1)
