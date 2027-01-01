extends SceneTree
# Exact runtime P43/P44 comparison, isolated test only. Same final checkpoint
# fixture as the historical P39 test; actual physics crosses the gate.
var g
var out
var rows=[]
var checks=0
var failed=0
func _init():call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		failed+=1
		print("P44 FINISH FAIL ",label)
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
func snap(label,fixed):
	yield(frame(),"completed")
	yield(frame(),"completed")
	var img=get_root().get_texture().get_data()
	check(img!=null and not img.is_empty(),"real frame "+label)
	if img==null or img.is_empty():return
	img.flip_y()
	img.convert(Image.FORMAT_RGB8)
	check(img.get_size()==get_root().size,"raw dimensions "+label)
	var thumb=img.duplicate()
	thumb.resize(32,16)
	thumb.lock()
	var lit=0
	for x in range(32):
		for y in range(16):
			if thumb.get_pixel(x,y).v>.1:lit+=1
	thumb.unlock()
	check(lit>128,"nonblack "+label)
	check(img.save_png(out+"/"+label+".png")==OK,"PNG "+label)
	check(g.world.size==fixed,"fixed render "+label)
	rows.append({"label":label,"map":g.cfg.options.map,"weather":g.cfg.options.weather,"time":g.cfg.daytime,"car":g.cfg.car,"ai":g.race.count-1,"cam":g.mode,"world":[int(g.world.size.x),int(g.world.size.y)],"root":[int(g.screen.x),int(g.screen.y)],"msaa":g.world.msaa,"fxaa":g.world.fxaa,"state":g.state,"ticks":g.race.ticks,"position":str(g.race.player.pos),"camera":str(g.camera.global_transform),"fov":g.camera.fov})
func crossing(r):
	r.ticks=5400*r.rounds
	for i in range(r.count):
		var ahead=i>0 and i<3
		var t=((i*7.5) if ahead else (-.09-i*7.5))/r.R.radius(0)
		r.grid[i].reset(t)
		r.grid[i].speed=18.0
		r.current[i]=r.rounds*TAU+t
		r.last[i]=t
		r.gates[i]=r.rounds*r.SECTORS-(0 if ahead else 1)
		r.laps_start[i]=(r.rounds-1)*90
		if ahead:r.times[i]=r.ticks*r.DT-i*.29
	g._physics_process(r.DT)
func run():
	out=OS.get_environment("P44_FINISH_OUT")
	Directory.new().make_dir_recursive(out)
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.cfg.adaptive=false
	g.cfg.car=4
	g.cfg.options.laps=1
	g.cfg.options.racers=6
	g.cfg.options.climate=0
	g.set_time(1)
	g.set_quality(4)
	# P43 GLES2 MSAA black already independently captured unmodified.
	# This same safe AA override isolates valid scene fidelity at equal input.
	if g.driver=="GLES2":g.world.msaa=Viewport.MSAA_DISABLED
	for map in range(3):
		g.cfg.options.map=map
		g.cfg.options.weather=4 if map==0 else 0
		g.cfg.options.camera=0
		g.cfg.options.traffic=0
		g.free=true
		g.auto_drive=true
		g.start_race(true)
		var fixed=g.world.size
		g.refresh(1.0)
		yield(snap("solo-%d-stationary"%map,fixed),"completed")
		for i in range(120): g._physics_process(1.0/60)
		g.cut_motion()
		g.refresh(1.0)
		yield(snap("solo-%d-moving"%map,fixed),"completed")
		g.free=false
		g.cfg.options.traffic=1
		g.cfg.options.weather=0
		g.cfg.options.camera=map
		g.start_race(true)
		crossing(g.race)
		check(g.state=="coast" and g.finish_rank==3,"actual finish "+str(map))
		var origin=g.race.player.pos
		var score=g.race.times[0]
		var identity=JSON.print(g.race.identities)
		for tick in range(222):
			g._physics_process(g.race.DT)
			if tick in [0,90,180,221]:
				g.refresh(1.0/60)
				yield(snap("finish-%d-%03d"%[map,tick],fixed),"completed")
		check(g.state=="results" and score==g.race.times[0] and origin.distance_to(g.race.player.pos)>5 and identity==JSON.print(g.race.identities),"same outcome, actual movement")
	if g.has_method("render_diagnostics"):
		g.cfg.options.map=0
		g.cfg.options.weather=0
		g.cfg.options.camera=0
		g.cfg.adaptive=true
		g.set_quality(4)
		g.start_race(true)
		for i in range(180):g.adapt(.04)
		var pressure_size=g.world.size
		check(pressure_size.y<g.screen.y,"actual ON target responds to pressure")
		crossing(g.race)
		for i in range(150):g._process(.04)
		check(g.world.size==pressure_size and g.state=="coast","ON cinematic holds actual qualified viewport")
		yield(snap("adaptive-on-coast",pressure_size),"completed")
		g.cfg.adaptive=false
		g.set_quality(4)
		check(g.world.size==g.screen,"OFF restores native target")
	var f=File.new()
	check(f.open(out+"/finish.json",File.WRITE)==OK,"metadata")
	f.store_string(JSON.print({"driver":g.driver,"checks":checks,"failures":failed,"rows":rows},"  "))
	f.close()
	print("P44 FINISH CHECKS ",checks," FAILURES ",failed)
	quit(0 if failed==0 else 1)
