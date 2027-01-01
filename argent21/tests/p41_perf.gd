extends SceneTree
# Matched software-renderer diagnostic, independent of phone FPS/thermal.
var g
var failed=0
func _init(): call_deferred("run")
func run():
	var begin=OS.get_ticks_usec()
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	var ready=(OS.get_ticks_usec()-begin)*.001
	g.cfg.adaptive=false
	g.cfg.options.map=2
	g.cfg.options.weather=0
	g.cfg.options.climate=0
	g.cfg.options.racers=6
	g.cfg.options.laps=3
	g.cfg.car=4
	g.set_time(1)
	g.set_quality(4)
	g.world.msaa=Viewport.MSAA_DISABLED
	g.auto_drive=true
	g.start_race(true)
	g.world.size=Vector2(960,432)
	Engine.target_fps=0
	var warm_until=OS.get_ticks_msec()+10000
	while OS.get_ticks_msec()<warm_until:
		for i in range(2): g._physics_process(1.0/60)
		g.refresh(1.0/30)
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
	# Reset exact seed/pose at sample start; no adaptive resolution.
	g.start_race(true)
	g.world.size=Vector2(960,432)
	Engine.target_fps=0
	var sample=[]
	var vertices=[]
	var calls=[]
	var start=OS.get_ticks_msec()
	var previous=OS.get_ticks_usec()
	while OS.get_ticks_msec()-start<20000:
		for i in range(2): g._physics_process(1.0/60)
		g.refresh(1.0/30)
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
		var now=OS.get_ticks_usec()
		sample.append((now-previous)*.001)
		previous=now
		vertices.append(Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME))
		calls.append(Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME))
	var f=File.new()
	var out=OS.get_environment("P41_PERF_OUT")
	if out.empty() or f.open(out,File.WRITE)!=OK:
		print("P41 PERF FAIL output")
		quit(1)
		return
	f.store_string(JSON.print({"driver":g.driver,"resolution":[960,432],"map":2,"car":4,"ai":5,"quality":4,"warm_seconds":10,"sample_seconds":20,"initial_main_scene_ms":ready,"frame_ms":sample,"vertices":vertices,"draw_calls":calls,"static_memory":Performance.get_monitor(Performance.MEMORY_STATIC)}, "  "))
	f.close()
	print("P41 PERF FRAMES ",sample.size())
	quit(0 if sample.size()>10 else 1)
