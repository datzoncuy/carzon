extends SceneTree
# Test-only fixture, copied to exact P44 checkout for the matched comparison.
# No shipping visual toggle. Actual renderer, same qualified MAX dimensions.
var g
var out
var rows=[]
var checks=0
var failures=0
var deterministic_visual=false
func _init(): call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		print("P45 FAIL ",label)
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
func setup(map,hour,weather,traffic,cap):
	g.cfg.options.map=map
	g.cfg.options.weather=weather
	g.cfg.options.climate=0
	g.cfg.options.racers=6
	g.cfg.options.camera=0
	g.cfg.options.traffic=int(traffic)
	g.cfg.car=4
	g.cfg.adaptive=false
	g.free=not traffic
	g.auto_drive=true
	g.set_time(hour)
	g.set_quality(5)
	g.apply_cap(cap)
	g.start_race(true)
	if deterministic_visual:
		g.valley.beacon.time=0.0
		g.valley.beacon.bearing=1.2
		g.valley.beacon.elevation=-.13
		g.valley.beacon.reach=108.0
		if g.valley.port: g.valley.port.elapsed=0.0
	g.refresh(1.0)
func state():
	return {"map":g.cfg.options.map,"hour":g.cfg.daytime,"weather":g.cfg.options.weather,"car":g.cfg.car,"seed":g.selection_seed,"ai":g.race.count-1,"root":[int(g.screen.x),int(g.screen.y)],"world":[int(g.world.size.x),int(g.world.size.y)],"cap":Engine.target_fps,"adaptive":g.cfg.adaptive,"profile":g.cfg.quality,"fxaa":g.world.fxaa,"msaa":g.world.msaa,"camera":g.mode,"view":str(g.camera.global_transform),"ticks":g.race.ticks,"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"draw_calls":Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME),"vertices":Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME)}
func snap(label):
	yield(frame(),"completed")
	yield(frame(),"completed")
	var img=get_root().get_texture().get_data()
	check(img!=null and not img.is_empty(),label+" real image")
	if img==null or img.is_empty(): return
	img.flip_y()
	img.convert(Image.FORMAT_RGB8)
	check(img.get_size()==get_root().size,label+" actual dimensions")
	var thumb=img.duplicate()
	thumb.resize(32,16)
	thumb.lock()
	var lit=0
	for x in range(32):
		for y in range(16):
			if thumb.get_pixel(x,y).v>.05: lit+=1
	thumb.unlock()
	check(lit>96,label+" nonblack")
	check(img.save_png(out+"/"+label+".png")==OK,label+" PNG")
	if deterministic_visual and label.ends_with("weather-0-tick-120"):
		var world=g.world.get_texture().get_data()
		check(world!=null and not world.is_empty() and world.get_size()==g.world.size,label+" actual unscaled world target")
		if world!=null and not world.is_empty():
			world.convert(Image.FORMAT_RGB8)
			check(world.save_png(out+"/"+label+"-world.png")==OK,label+" full world PNG")
	var r=state()
	r.label=label
	r.kind="capture"
	rows.append(r)
func timed(label,map,hour,cap,probe="normal"):
	setup(map,hour,0,true,cap)
	# A fixed simulation timestep per real iteration, same sequence in both
	# sources, never claim this is device timing or an actual 120 Hertz display.
	var initial=g.world.size
	var end=OS.get_ticks_msec()+10000
	while OS.get_ticks_msec()<end:
		g._physics_process(1.0/60)
		g.refresh(1.0/60)
		if probe=="spots": g.valley.light_root.visible=false
		if probe=="beams": g.valley.asphalt.set_shader_param("low_beams",false)
		yield(frame(),"completed")
	setup(map,hour,0,true,cap)
	var start=OS.get_ticks_usec()
	var previous=start
	var frames=[]
	var refresh=[]
	var physics=[]
	while OS.get_ticks_usec()-start<30000000:
		var step=OS.get_ticks_usec()
		g._physics_process(1.0/60)
		var mid=OS.get_ticks_usec()
		g.refresh(1.0/60)
		var after=OS.get_ticks_usec()
		if probe=="spots": g.valley.light_root.visible=false
		if probe=="beams": g.valley.asphalt.set_shader_param("low_beams",false)
		yield(frame(),"completed")
		var now=OS.get_ticks_usec()
		frames.append((now-previous)*.001)
		refresh.append((after-mid)*.001)
		physics.append((mid-step)*.001)
		previous=now
	var r=state()
	r.label=label
	r.kind="timing"
	r.probe=probe
	r.frame_ms=frames
	r.refresh_cpu_ms=refresh
	r.physics_cpu_ms=physics
	r.sample_seconds=(OS.get_ticks_usec()-start)*.000001
	r.warm_seconds=10
	rows.append(r)
	check(frames.size()>4,label+" actual frame intervals")
	check(g.world.size==initial and not g.cfg.adaptive,label+" fixed resolution")
	g.valley.light_root.visible=true
	print("P45 SAMPLE ",label," frames=",frames.size()," seconds=",r.sample_seconds)
func run():
	out=OS.get_environment("P45_OUT")
	var mode=OS.get_environment("P45_MODE")
	deterministic_visual=mode=="visual"
	seed(32)
	if deterministic_visual: VisualServer.set_shader_time_scale(0.0)
	Directory.new().make_dir_recursive(out)
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	for map in range(3):
		for hour in range(4):
			for weather in (range(6) if mode=="visual" else [0]):
				setup(map,hour,weather,true,120)
				for i in range(120): g._physics_process(1.0/60)
				g.refresh(1.0)
				yield(snap("map-%d-hour-%d-weather-%d-tick-120"%[map,hour,weather]),"completed")
				if mode=="visual":
					for i in range(60): g._physics_process(1.0/60)
					g.refresh(1.0)
					yield(snap("map-%d-hour-%d-weather-%d-tick-180"%[map,hour,weather]),"completed")
	if mode=="visual":
		for map in range(3):
			for hour in [1,2,3]:
				setup(map,hour,0,false,120)
				yield(snap("solo-%d-hour-%d"%[map,hour]),"completed")
				g.open_garage()
				g.refresh(1.0)
				yield(snap("lobby-%d-hour-%d"%[map,hour]),"completed")
				g.change("custom")
				g.refresh(1.0)
				yield(snap("custom-%d-hour-%d"%[map,hour]),"completed")
				g.change("options")
				yield(snap("settings-%d-hour-%d"%[map,hour]),"completed")
				setup(map,hour,0,true,120)
				g.change("intro")
				for t in [.15,2.45,3.35,4.45]:
					g.intro_camera(t)
					yield(snap("intro-%d-hour-%d-pose-%s"%[map,hour,str(t)]),"completed")
	if mode=="baseline":
		for map in range(3):
			for hour in [1,2,3]:
				yield(timed("map-%d-hour-%d-120"%[map,hour],map,hour,120),"completed")
		yield(timed("lake-night-60",0,3,60),"completed")
		yield(timed("lake-night-120-repeat",0,3,120),"completed")
		yield(timed("lake-night-120-no-beams-DIAGNOSTIC",0,3,120,"beams"),"completed")
		if g.driver=="GLES3":
			yield(timed("lake-night-120-no-spots-DIAGNOSTIC",0,3,120,"spots"),"completed")
	elif mode=="matched":
		for rep in range(2):
			for hour in [1,2,3]:
				yield(timed("lake-hour-%d-120-rep-%d"%[hour,rep],0,hour,120),"completed")
			yield(timed("lake-night-60-rep-%d"%rep,0,3,60),"completed")
	var f=File.new()
	check(f.open(out+"/measurements.json",File.WRITE)==OK,"JSON")
	f.store_string(JSON.print({"driver":g.driver,"mode":mode,"rows":rows,"source":OS.get_environment("P45_SOURCE"),"checks":checks,"failures":failures,"gpu_time":null,"presentation":null,"thermal":null},"  "))
	f.close()
	print("P45 CHECKS ",checks," FAILURES ",failures)
	quit(0 if failures==0 else 1)
