extends SceneTree
# Same code on exact P43 and candidate: no source monkey patch. Real renderer only.
var g
var output
var rows=[]
var errors=0
var safe_compat=false
var mode=""
var checks=0
func _init(): call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("P44 PROBE FAIL ",label)
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
func rss():
	var lines=[]
	if OS.execute("cat",["/proc/%d/status"%OS.get_process_id()],true,lines)!=0: return null
	for line in lines[0].split("\n"):
		if line.begins_with("VmRSS:"): return int(line.get_slice(":",1).strip_edges().split(" ")[0])
	return null
func info():
	return {"tier":g.cfg.quality,"adaptive":g.cfg.adaptive,"root":[int(g.screen.x),int(g.screen.y)],"world":[int(g.world.size.x),int(g.world.size.y)],"zoom":g.zoom,"fxaa":g.world.fxaa,"msaa":g.world.msaa,"map":g.cfg.options.map,"weather":g.cfg.options.weather,"camera":g.mode,"state":g.state,"car":g.cfg.car,"ai":g.race.count-1,"ticks":g.race.ticks,"rss_kib":rss(),"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"vertices":Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME),"calls":Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME),"camera_out":str(g.camera.global_transform),"fov":g.camera.fov}
func snap(label):
	yield(frame(),"completed")
	yield(frame(),"completed")
	var img=get_root().get_texture().get_data()
	if img==null or img.is_empty():
		check(false,"root screenshot "+label)
		return
	img.flip_y()
	img.convert(Image.FORMAT_RGB8)
	check(img.get_size()==get_root().size,"actual root dimensions "+label)
	var thumb=img.duplicate()
	thumb.resize(32,16)
	thumb.lock()
	var lit=0
	for x in range(32):
		for y in range(16):
			if thumb.get_pixel(x,y).v>.1: lit+=1
	thumb.unlock()
	check(lit>128,"nonblack actual root "+label)
	check(img.save_png(output+"/"+label+".png")==OK,"write unscaled "+label)
	var row=info()
	row.label=label
	if g.has_method("render_diagnostics"): row.policy=g.render_diagnostics()
	rows.append(row)
func race_setup(map,weather,ai,quality,adapt):
	g.cfg.options.map=map
	g.cfg.options.weather=weather
	g.cfg.options.climate=0
	g.cfg.options.racers=6
	g.cfg.options.camera=0
	g.cfg.options.traffic=int(ai)
	g.cfg.adaptive=adapt
	g.cfg.car=4
	g.free=not ai
	g.auto_drive=true
	g.set_time(1)
	g.set_quality(quality)
	if safe_compat and g.driver=="GLES2":g.world.msaa=Viewport.MSAA_DISABLED
	g.start_race(true)
	g.refresh(1.0)
func perf(label,tier,forced):
	race_setup(2,0,true,tier,false)
	if forced:
		g.world.size=Vector2(960,432)
		# Match exactly to P43 Ultra incl its MSAA, not unlike pixel budgets.
		g.world.msaa=Viewport.MSAA_DISABLED
		g.world.fxaa=g.driver=="GLES3"
	Engine.target_fps=0
	var until=OS.get_ticks_msec()+10000
	while OS.get_ticks_msec()<until:
		for i in range(2): g._physics_process(1.0/60)
		g.refresh(1.0/30)
		yield(frame(),"completed")
	g.start_race(true)
	if forced: g.world.size=Vector2(960,432)
	Engine.target_fps=0
	var start=OS.get_ticks_msec()
	var before=OS.get_ticks_usec()
	var samples=[]
	var rss_samples=[]
	var next_rss=0
	while OS.get_ticks_msec()-start<30000:
		for i in range(2): g._physics_process(1.0/60)
		g.refresh(1.0/30)
		yield(frame(),"completed")
		var now=OS.get_ticks_usec()
		samples.append((now-before)*.001)
		before=now
		if OS.get_ticks_msec()-start>=next_rss:
			rss_samples.append(rss())
			next_rss+=5000
	var row=info()
	row.label=label
	row.frame_ms=samples
	row.rss_samples=rss_samples
	row.warm_seconds=10
	row.sample_seconds=(OS.get_ticks_msec()-start)/1000.0
	rows.append(row)
	check(samples.size()>10,"actual sample "+label)
func run():
	output=OS.get_environment("P44_OUT")
	safe_compat=OS.get_environment("P44_COMPAT_SAFE")=="1"
	mode=OS.get_environment("P44_MODE")
	check(not output.empty(),"output")
	Directory.new().make_dir_recursive(output)
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	var candidate=g.has_method("render_diagnostics")
	var size=get_root().size
	# Fixture: exact API, actual screen, stable fixed timestep and identical seed.
	for map in ([] if mode=="equal" else ([0] if mode=="wide" else range(3))):
		for weather in ([0,4] if map==0 else [0]):
			for tier in ([4,5] if candidate and mode=="wide" else ([4] if mode=="wide" else ([3,4,5] if candidate else [3,4]))):
				race_setup(map,weather,true,tier,false)
				for i in range(120): g._physics_process(1.0/60)
				g.refresh(1.0)
				yield(snap("map-%d-weather-%d-tier-%d-off"%[map,weather,tier]),"completed")
				var fixed=g.world.size
				for i in range(120):
					if g.cfg.adaptive: g.adapt(.035)
					else: g.refresh(.0)
				check(g.world.size==fixed,"OFF fixture fixed")
				if candidate and tier==4 and map==0 and weather==0 and g.driver=="GLES3":
					var aa_before=g.world.fxaa
					g.world.fxaa=false
					yield(snap("aa-ultra-fxaa-off"),"completed")
					g.world.fxaa=aa_before
				if tier>=4:
					for camera in range(1,4):
						g.mode=camera
						g.cut_motion()
						g.refresh(1.0)
						yield(snap("map-%d-weather-%d-tier-%d-camera-%d"%[map,weather,tier,camera]),"completed")
				if tier==4 and weather==0:
					g.mode=0
					g.change("intro")
					for t in [.15,2.45,3.35,4.45]:
						g.intro_camera(t)
						yield(snap("intro-%d-%s"%[map,str(t)]),"completed")
						check(g.world.size==fixed,"intro fixed")
				if tier<=4 and weather==4:
					race_setup(map,weather,true,tier,true)
					for i in range(220): g.adapt(.04)
					g.refresh(1.0)
					yield(snap("map-%d-weather-%d-tier-%d-on-pressure"%[map,weather,tier]),"completed")
					for i in range(1400): g.adapt(.014)
					g.refresh(1.0)
					yield(snap("map-%d-weather-%d-tier-%d-on-recovery"%[map,weather,tier]),"completed")
	if mode!="wide":
		for rep in range(2):
			yield(perf("equal-960x432-"+str(rep),4,true),"completed")
	if mode!="wide" and mode!="equal":
		yield(perf("selected-ultra",4,false),"completed")
		if candidate: yield(perf("selected-max",5,false),"completed")
	var f=File.new()
	check(f.open(output+"/measurements.json",File.WRITE)==OK,"JSON output")
	f.store_string(JSON.print({"driver":g.driver,"root":str(size),"candidate":candidate,"rows":rows,"checks":checks,"failures":errors},"  "))
	f.close()
	print("P44 PROBE CHECKS ",checks," FAILURES ",errors)
	quit(0 if errors==0 else 1)
