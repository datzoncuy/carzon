extends SceneTree
var g
var out
var errors=0
var checks=0
var rows=[]
var images=0
var old_ms=0
var frame_ms=[]
var observations=[]
var boot_events=[]
var map_samples=[]
# Evidence files are encoded only after all wall-clock lifecycle measurements.
# Capturing every 260ms and encoding PNG synchronously during actual 4.6s intro
# or .125s photo half-fade can itself stall the llvmpipe presentation frame.
var captures=[]
var captured_dip=false
func flush_captures():
	for item in captures:
		check(item[1].save_png(out+"/"+item[0]+".png")==OK,"actual screenshot "+item[0])
	captures.clear()
func capture_raw(name,im):
	captures.append([name,im.duplicate()])
func safe_photo_sample(loader):
	return loader.displayed and loader.foreground and loader.dip_state==0 and loader.image_age<loader.SLIDE_INTERVAL-.35

func _init():call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("P44 GATE FAIL ",label)
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var now=OS.get_ticks_usec()
	if old_ms>0:frame_ms.append((now-old_ms)*.001)
	old_ms=now
func snap(name,allow_photo_dip=false):
	var im=get_root().get_texture().get_data()
	if not im or im.is_empty():
		check(false,"nonempty image "+name)
		return
	im.flip_y()
	if name.begins_with("intro-") and "shot" in name or name.begins_with("finish-coast-") or name=="finish-leaderboard" or name=="graphics-max" or name=="graphics-ultra":
		capture_raw("raw-"+name,im)
	im.resize(960,432,Image.INTERPOLATE_BILINEAR)
	im.convert(Image.FORMAT_RGB8)
	var thumb=im.duplicate()
	thumb.resize(16,8)
	thumb.lock()
	var high=0.0
	for x in range(16):
		for y in range(8):high=max(high,thumb.get_pixel(x,y).v)
	thumb.unlock()
	# The intentional P43 photo-only black dip must still show a bright, stable
	# actual progress bar and label. Verify pixels in the bottom UI, not a
	# coarse averaged thumbnail that loses this thin information.
	if high<=.08 and allow_photo_dip:
		var teal=0
		var label=0
		im.lock()
		for x in range(20,940,2):
			for y in range(380,423,2):
				var pixel=im.get_pixel(x,y)
				if pixel.g>.55 and pixel.b>.4 and pixel.g-pixel.r>.20: teal+=1
				if pixel.v>.6 and pixel.s<.35: label+=1
		im.unlock()
		check(teal>=20 and label>=6,"photo-only dip retains actual bar and label "+name)
	else: check(high>.08,"nonblack "+name)
	captures.append([name,im])
	images+=1
func wait_state(wanted,limit=90,record_prefix=""):
	var began=OS.get_ticks_msec()
	var next=0
	var seq=0
	frame_ms=[]
	old_ms=0
	while g.state!=wanted and OS.get_ticks_msec()-began<limit*1000:
		yield(frame(),"completed")
		if record_prefix!="" and OS.get_ticks_msec()-began>=next:
			snap("%s-%03d"%[record_prefix,seq])
			seq+=1
			next=OS.get_ticks_msec()-began+350
	check(g.state==wanted,"state "+wanted+" actual="+g.state)
func settled(limit=90,prefix=""):
	var began=OS.get_ticks_msec()
	var next=0
	var seq=0
	var last_picture=""
	frame_ms=[]
	old_ms=0
	while g.transition_busy and OS.get_ticks_msec()-began<limit*1000:
		yield(frame(),"completed")
		if prefix!="" and g.transition_busy and g.transition_loader.photo!=null and not g.transition_loader.shown.empty():
			var path=g.transition_loader.shown[-1]
			if path!=last_picture and safe_photo_sample(g.transition_loader):
				snap("%s-%03d"%[prefix,seq])
				last_picture=path
				seq+=1
			elif not captured_dip and g.transition_loader.dip>.95:
				snap(prefix+"-photo-only-dip",true)
				captured_dip=true
	check(not g.transition_busy,"loader completed")
func loader_check(kind,map):
	var s=g.transition_loader.summary.duplicate(true)
	check(s.get("context","")==kind and s.get("map",-2)==map and s.get("progress",0)==1,"context/ready "+kind)
	check(s.get("visible_s",0)>=5.0 if kind in ["entry","return"] else s.get("visible_s",0)>0,"visible duration "+kind)
	check(s.get("max_textures",99)<=2 and s.get("files",[]).size()>0,"bounded texture deck")
	check(s.has("dip_trace") and s.has("upload_ms"),"photo-only dip and upload trace")
	dip_check(s)
	var files=s.get("files",[])
	for id in range(files.size()):
		check("race-%d-"%map in files[id],"map-only images")
		if id>0:
			check(files[id]!=files[id-1],"no consecutive repeat")
			var delta=s.swap_s[id]-s.swap_s[id-1]
			check(delta>=1.5 and delta<=2.05,"swap cadence")
	check(not g.transition_loader.photo and not g.transition_loader.previous and not g.transition_loader.next_tex and not g.transition_loader.decoder,"textures released")
	s["memory_static"]=Performance.get_monitor(Performance.MEMORY_STATIC)
	s["nodes"]=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	s["resources"]=Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
	rows.append(s)
func rss():
	var out=[]
	if OS.get_name()!="X11": return null
	if OS.execute("cat",["/proc/%d/status"%OS.get_process_id()],true,out)!=0: return null
	var result={}
	for line in out[0].split("\n"):
		if line.begins_with("VmRSS:") or line.begins_with("VmHWM:"):
			var key=line.get_slice(":",0)
			result[key]=int(line.get_slice(":",1).strip_edges().split(" ")[0])
	return result
func memory():
	return {"rss_kib":rss(),"static":Performance.get_monitor(Performance.MEMORY_STATIC),"nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)}
func ui_tap(key,cancel=false,id=37):
	if not g.hud.zones.has(key):
		check(false,"touch zone "+key)
		return
	var rect=g.hud.zones[key]
	var pos=g.hud.rect_position+(rect.position+rect.size*.5)*g.hud.k
	var event=InputEventScreenTouch.new()
	event.index=id
	event.position=pos
	event.pressed=true
	g._input(event)
	if cancel:
		var drag=InputEventScreenDrag.new()
		drag.index=id
		drag.position=Vector2(4,4)
		g._input(drag)
	event=InputEventScreenTouch.new()
	event.index=id
	event.position=Vector2(4,4) if cancel else pos
	event.pressed=false
	g._input(event)
func browse():
	for mode in ["quick","explore"]:
		g.command(mode)
		yield(frame(),"completed")
		for i in range(6):
			var current=g.cfg.options.map
			var began=OS.get_ticks_usec()
			frame_ms=[]
			old_ms=began
			ui_tap("map")
			check(g.cfg.options.map==(current+1)%3,"touch selection committed")
			check(not g.transition_busy and g.state=="setup","no preview fullscreen")
			var select_ms=(OS.get_ticks_usec()-began)*.001
			yield(frame(),"completed")
			check(g.hud.route.road==g.hud.route.ROADS[g.cfg.options.map],"chosen route not live stale")
			var deadline=OS.get_ticks_msec()+20000
			while g.preview_busy and OS.get_ticks_msec()<deadline:
				yield(frame(),"completed")
				check(g.state=="setup" and not g.transition_busy,"no preview fullscreen during prepare")
			check(not g.preview_busy and g.valley.map_id==g.cfg.options.map and g.race.R==g.hud.route.ROADS[g.cfg.options.map],"actual selected 3D world")
			map_samples.append({"mode":mode,"map":g.cfg.options.map,"select_ms":select_ms,"ready_ms":(OS.get_ticks_usec()-began)*.001,"frame_ms":frame_ms.duplicate(),"memory":memory()})
			if i<3: snap("browse-"+mode+"-"+str(i))
		g.command("back")
		yield(frame(),"completed")
	# Simulate existing eviction path, then stress real touches while a map is cold.
	g.command("quick")
	yield(frame(),"completed")
	var target=(g.cfg.options.map+1)%3
	if target==0:
		ui_tap("map")
		yield(frame(),"completed")
		target=(g.cfg.options.map+1)%3
	if target!=0 and target!=g.valley.map_id: g.valley.drop_extra(target)
	ui_tap("map")
	yield(frame(),"completed")
	ui_tap("map",false,38)
	ui_tap("map",false,39)
	var latest=g.cfg.options.map
	check(not g.transition_busy,"rapid taps no full screen")
	while g.preview_busy:
		yield(frame(),"completed")
	check(g.valley.map_id==latest and g.cfg.options.map==latest and g.race.R==g.hud.route.ROADS[latest],"latest requested world wins after eviction")
	map_samples.append({"forced_eviction":target,"final":latest,"memory":memory()})
	snap("browse-eviction-latest")
	g.command("back")
	yield(frame(),"completed")
func dip_check(s):
	var dips=s.get("dip_trace",[])
	check(dips.size()%3==0,"all photo dips complete")
	for i in range(0,dips.size()-2,3):
		var a=dips[i]
		var b=dips[i+1]
		var c=dips[i+2]
		check(a[0]=="out" and b[0]=="swap" and c[0]=="in","photo dip ordering")
		# Intent is 250ms; allow one observed presentation frame each
		# under llvmpipe, never a prolonged black hold.
		var frames=s.get("frame_ms",[])
		var margin=min(.2,(frames.max() if not frames.empty() else 0)*.001)
		check(c[1]-a[1]>=.20 and c[1]-a[1]<=.25+2*margin+.02,"dip wall duration")
		check(c[1]-b[1]<=.125+margin+.02,"no extended black hold")
func startup_cadence(s):
	dip_check(s)
	var swaps=s.get("swap_s",[])
	for i in range(1,swaps.size()):
		var gap=swaps[i]-swaps[i-1]
		check(gap>=1.5 and gap<=2.05,"startup swap cadence")
func ui():
	g.command("custom")
	for i in range(12):yield(frame(),"completed")
	var root=g.hud.root_changes
	var region=g.hud.region_changes
	var cat=g.hud.category
	for i in range(12):
		g.hud.select_item(cat)
		yield(frame(),"completed")
	check(g.hud.root_changes==root and g.hud.region_changes==region,"repeat category idempotent")
	snap("custom-stable")
	for k in ["spoiler","wheel","caliper","spoiler","wheel","caliper","spoiler"]:
		g.hud.select_item(k)
		yield(frame(),"completed")
		check(g.hud.self_modulate.a>.99 and g.hud.slide_offset<.1,"stable shell")
		if k=="wheel":snap("custom-wheel-region")
	check(g.hud.category=="spoiler" and g.hud.root_changes==root and g.hud.region_changes>region,"scope latest category")
	g.command("back")
	g.command("options")
	for i in range(12):yield(frame(),"completed")
	root=g.hud.root_changes
	region=g.hud.region_changes
	for i in range(12):
		g.hud.dispatch_action([true,"tab0"])
		yield(frame(),"completed")
	check(g.hud.region_changes==region and g.hud.root_changes==root,"repeat settings no restart")
	for k in ["tab1","tab2","tab0","tab2","tab1"]:
		g.hud.dispatch_action([true,k])
		yield(frame(),"completed")
		check(g.hud.self_modulate.a>.99 and g.hud.slide_offset<.1,"settings stable shell")
	snap("settings-scope")
	check(g.hud.root_changes==root and g.hud.settings_tab==1,"settings latest")
	g.command("back")
func crossing(r):
	# Same final-gate fixture as P39; physics itself crosses the actual last gate.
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
	out=OS.get_environment("P44_GATE_OUT")
	Directory.new().make_dir_recursive(out)
	var startup=preload("res://boot.tscn").instance()
	get_root().add_child(startup)
	var boot=startup.get_node("Overlay/Boot")
	var begin=OS.get_ticks_msec()
	var next=0
	var seq=0
	var last_picture=""
	while OS.get_ticks_msec()-begin<90000:
		yield(frame(),"completed")
		if OS.get_ticks_msec()-begin>=next:
			next=OS.get_ticks_msec()-begin+250
			boot_events.append({"ms":OS.get_ticks_msec()-begin,"context":boot.context,"progress":boot.progress,"photo":boot.shown[-1] if not boot.shown.empty() else "","dip":boot.dip})
		if boot.context=="splash" and OS.get_ticks_msec()-begin>=seq*600:
			snap("startup-logo-%03d"%seq)
			seq+=1
		elif boot.context=="startup" and boot.photo!=null and not boot.shown.empty():
			var path=boot.shown[-1]
			if safe_photo_sample(boot) and path!=last_picture:
				snap("startup-%03d"%seq)
				last_picture=path
				seq+=1
			elif not captured_dip and boot.dip>.95:
				snap("startup-photo-only-dip",true)
				captured_dip=true
		if boot.app and not boot.app.initializing and boot.app.arrival>=1.0 and not boot.visible:break
	g=boot.app
	check(g!=null and not g.initializing and g.arrival>=1 and not boot.visible,"actual startup ready")
	if not g or g.initializing:
		print("P44 GATE CHECKS ",checks," FAILURES ",errors)
		quit(1)
		return
	check(boot.logo_summary.get("visible_s",0)>=3,"actual standalone splash")
	check(boot.summary.get("context","")=="startup" and boot.summary.get("progress",0)==1 and boot.summary.get("files",[]).size()>0,"startup real loading")
	startup_cadence(boot.summary)
	check(g.prewarm_ready and g.prewarm_trace.size()==10,"actual all map and seven model readiness")
	check(g.hud.route.preview_routes.size()==3 and g.hud.route.atlas!=null,"lightweight map readiness")
	for i in range(7): check(is_instance_valid(g.cars[i]),"prewarmed car "+str(i))
	observations.append({"prewarm":g.prewarm_trace,"boot_ms":OS.get_ticks_msec()-begin,"memory":memory()})
	rows.append(boot.logo_summary)
	rows.append(boot.summary)
	# Startup timing is finished; release captured image RAM before further QA.
	flush_captures()
	check(not g.cfg.adaptive,"fresh profile adaptive OFF")
	g.cfg.adaptive=false
	g.set_quality(3)
	g.cfg.options.weather=0
	g.cfg.options.climate=0
	g.cfg.options.laps=1
	g.cfg.options.racers=6
	yield(ui(),"completed")
	g.command("options")
	while g.hud.motion<1: yield(frame(),"completed")
	g.hud.dispatch_action([true,"tab0"])
	yield(frame(),"completed")
	for tier in range(6):
		check(g.hud.zones.has("q"+str(tier)),"six graphics buttons")
	ui_tap("q5",true)
	check(g.cfg.quality!=5,"cancel MAX touch")
	ui_tap("q5")
	yield(frame(),"completed")
	check(g.cfg.quality==5 and g.world.size.x>g.screen.x and g.world.size.y>g.screen.y,"MAX actual supersampling")
	snap("graphics-max")
	ui_tap("q4")
	yield(frame(),"completed")
	check(g.cfg.quality==4 and g.world.size==g.screen,"Ultra actual native")
	snap("graphics-ultra")
	ui_tap("adaptive")
	check(g.cfg.adaptive,"explicit adaptive ON")
	ui_tap("graphics_defaults")
	check(not g.cfg.adaptive and g.cfg.quality==2 and g.cfg.options.fps==0,"graphics only reset OFF")
	g.set_quality(4)
	g.command("back")
	yield(browse(),"completed")
	# All four selected camera transfers, five real entry/return cycles, all maps.
	var short=OS.get_environment("P42_SHORT")=="1"
	var exported=OS.get_environment("P42_EXPORTED")=="1"
	for cycle in range(1 if short else 6):
		g.set_quality(5 if cycle%2==1 else 4)
		g.command("quick" if cycle<4 else "explore")
		var map=cycle%3
		g.cfg.options.map=map
		g.cfg.options.camera=cycle%4
		g.cfg.options.racers=2 if cycle==1 else 6
		g.cfg.options.traffic=0 if cycle==4 else 1
		g.command("start")
		check(g.state=="loading" and g.transition_busy,"real command enters loader")
		yield(settled(90,"entry"+str(cycle) if cycle<2 else ""),"completed")
		loader_check("entry",map)
		var fixed=g.world.size
		observations.append({"cycle":cycle,"entry_render":g.render_diagnostics()})
		var ids=g.race.identities.duplicate(true)
		check(ids.size()==g.race.count and ids[0].name=="Kamu" and ids[0].country=="ID","actual roster")
		for i in range(ids.size()):check(ids[i].variant==g.race.grid[i].variant and ids[i].id==i,"grid identity")
		if cycle<4:
			check(g.state=="intro" and g.race.ticks==0,"intro before countdown")
			var intro_begin=OS.get_ticks_msec()
			var prev=-1
			var seq2=0
			var shots=[]
			while g.state=="intro" and OS.get_ticks_msec()-intro_begin<7000:
				yield(frame(),"completed")
				if g.intro_shot!=prev and g.state=="intro":
					prev=g.intro_shot
					shots.append(prev)
					snap("intro-%d-shot-%d"%[cycle,prev])
				# The four real shot captures above are sufficient; avoid a
				# second GPU readback on the same timed frame.
				check(g.race.ticks==0,"no racing during intro")
				check(g.world.size==fixed,"intro fixed qualified resolution")
			check(shots==[0,1,2,3] and g.state=="count","four shots then count")
			var elapsed=OS.get_ticks_msec()-intro_begin
			observations.append({"cycle":cycle,"intro_wall_ms":elapsed,"intro_clock_s":g.intro_age,"camera":g.mode,"shots":shots})
			check(elapsed<5100 and g.mode==cycle%4,"intro total and camera")
			check(g.intro_age>=g.P42_INTRO_DURATION,"intro wall clock reaches unchanged duration")
		else:check(g.state=="count" and g.race.count==(1 if cycle==4 else 6),"free drive no competitive cinematic, actual AI setting")
		yield(wait_state("play",12),"completed")
		check(g.mode==cycle%4 and g.race.ticks<20,"countdown once selected camera")
		check(g.world.size==fixed,"countdown/play fixed viewport")
		snap("drive-"+str(cycle))
		if cycle==0:
			g.set_physics_process(false)
			crossing(g.race)
			check(g.state=="coast","actual last gate triggers coast")
			var score=g.race.times[0]
			var origin=g.race.player.pos
			var entries=g.hud.result_entries
			for i in range(222):
				g._physics_process(g.race.DT)
				if i%30==0:
					g.refresh(1.0/60)
					yield(frame(),"completed")
					snap("finish-coast-%03d"%i)
					check(g.world.size==fixed,"coast fixed resolution")
			check(g.state=="results" and origin.distance_to(g.race.player.pos)>5,"automatic movement and delayed board")
			check(JSON.print(g.race.identities)==JSON.print(ids) and g.race.times[0]==score,"same identities and frozen player time")
			g.refresh(1)
			yield(frame(),"completed")
			snap("finish-enter-000")
			while g.hud.result_age<g.hud.RESULT_MOTION:
				yield(frame(),"completed")
				snap("finish-enter-%03d"%int(g.hud.result_age*1000))
			check(g.hud.result_entries==entries+1,"results entrance exactly once")
			check(g.world.size==fixed,"finish result fixed resolution")
			observations.append({"finish_render":g.render_diagnostics()})
			snap("finish-leaderboard")
			check(g.hud.fit_result_name("A deliberately extremely long racer name",165).ends_with("…"),"long name fit")
			var exits=g.hud.result_exits
			ui_tap("restart",true)
			check(g.hud.result_exit=="" and g.hud.result_exits==exits,"cancelled release does not exit")
			g.set_physics_process(true)
			yield(frame(),"completed")
			if not short:
				var seed_before=g.race.number
				ui_tap("restart")
				check(g.state=="results" and g.hud.result_exit=="restart","exit precedes replay")
				g.command("restart")
				check(g.hud.result_exits==exits+1,"repeat exit locked")
				while g.state=="results":
					yield(frame(),"completed")
					snap("finish-exit-%03d"%int(g.hud.result_age*1000))
				check(g.state=="loading","real replay entry")
				yield(settled(90,"replay"),"completed")
				loader_check("entry",map)
				check(g.race.number!=seed_before and g.race.ticks==0,"new real grid replay")
				yield(wait_state("play",16),"completed")
				g.command("pause")
				g.command("garage")
		else:
			g.command("pause")
			yield(frame(),"completed")
			g.command("garage")
		if g.state=="results":
			var exits_before=g.hud.result_exits
			ui_tap("garage")
			check(g.hud.result_exit=="garage" and g.hud.result_exits==exits_before+1,"garage exit precedes loader exactly once")
			while g.state=="results": yield(frame(),"completed")
		check(g.state=="loading","return loading only on leave")
		yield(settled(90,"return"+str(cycle) if cycle<2 else ""),"completed")
		loader_check("return",map)
		check(g.state=="garage" and g.cfg.options.map==map,"actual garage return")
		observations.append({"cycle":cycle,"memory":memory()})
		# Garage has no timed cinematic/loader; serialize and release the cycle evidence.
		flush_captures()
	if exported:
		var player=OS.has_feature("player_edition")
		var dev=OS.has_feature("developer_edition")
		check(player!=dev,"actual exported feature")
		yield(frame(),"completed")
		check(g.hud.zones.has("studio")==dev,"edition menu")
		g.command("studio")
		if dev:
			check(g.state=="studio","developer entry")
			yield(frame(),"completed")
			snap("developer-menu")
			g.studio.map_id=g.cfg.options.map
			g.studio.command("ds_enter")
			yield(frame(),"completed")
			check(g.state=="inspect","actual inspector entry")
			for i in range(6):
				if g.studio.quality==5:break
				g.studio.command("ds_quality")
			check(g.studio.quality==5 and g.cfg.quality==5 and g.world.size.x>g.screen.x,"developer MAX parity")
			snap("inspector")
			g.studio.command("ds_gallery")
			yield(frame(),"completed")
			snap("gallery")
			g.studio.leave()
		else:check(g.state=="garage","player hard gate")
		# Exact saved fixture, second real startup in this isolated user:// path.
		g.cfg.car=4
		g.set_quality(5)
		g.cfg.adaptive=false
		g.cfg.kits[4]["plate"]="P42TEST"
		g.save()
		startup.queue_free()
		yield(self,"idle_frame")
		g=null
		startup=preload("res://boot.tscn").instance()
		get_root().add_child(startup)
		boot=startup.get_node("Overlay/Boot")
		var warm_start=OS.get_ticks_msec()
		while OS.get_ticks_msec()-warm_start<90000:
			yield(frame(),"completed")
			if boot.app and not boot.app.initializing and boot.app.arrival>=1.0 and not boot.visible: break
		g=boot.app
		check(g!=null and not g.initializing and g.arrival>=1 and g.cfg.car==4 and g.cfg.kits[4].get("plate","")=="P42TEST","warm boot saved profile, arrival")
		check(boot.logo_summary.get("visible_s",0)>=3 and boot.summary.get("progress",0)==1,"warm visible splash and ready")
		check(g.cfg.quality==5 and not g.cfg.adaptive and g.world.size.x>g.screen.x,"MAX saved real warm boot")
		startup_cadence(boot.summary)
		rows.append(boot.logo_summary)
		rows.append(boot.summary)
		snap("warm-garage")
	check(images>=15,"actual screenshot inventory")
	# Freeze test frame presentation before filesystem PNG encode. No test timing
	# excludes engine work; only evidence serialization is outside that interval.
	g.set_process(false)
	g.set_physics_process(false)
	flush_captures()
	var f=File.new()
	f.open(out+"/gate.json",File.WRITE)
	f.store_string(JSON.print({"renderer":g.driver,"player":OS.has_feature("player_edition"),"developer":OS.has_feature("developer_edition"),"checks":checks,"failures":errors,"screenshots":images,"cycles":rows,"observations":observations,"map_samples":map_samples,"boot_events":boot_events},"  "))
	f.close()
	print("P44 GATE CHECKS ",checks," FAILURES ",errors," screenshots=",images)
	quit(1 if errors else 0)
