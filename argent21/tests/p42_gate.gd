extends SceneTree
var g
var out
var errors=0
var checks=0
var rows=[]
var images=0
var old_ms=0
var frame_ms=[]
func _init():call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("P42 GATE FAIL ",label)
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var now=OS.get_ticks_usec()
	if old_ms>0:frame_ms.append((now-old_ms)*.001)
	old_ms=now
func snap(name):
	var im=get_root().get_texture().get_data()
	if not im or im.is_empty():
		check(false,"nonempty image "+name)
		return
	im.flip_y()
	im.resize(960,432,Image.INTERPOLATE_BILINEAR)
	im.convert(Image.FORMAT_RGB8)
	var thumb=im.duplicate()
	thumb.resize(16,8)
	thumb.lock()
	var high=0.0
	for x in range(16):
		for y in range(8):high=max(high,thumb.get_pixel(x,y).v)
	thumb.unlock()
	check(high>.08,"nonblack "+name)
	check(im.save_png(out+"/"+name+".png")==OK,"actual screenshot "+name)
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
	frame_ms=[]
	old_ms=0
	while g.transition_busy and OS.get_ticks_msec()-began<limit*1000:
		yield(frame(),"completed")
		if prefix!="" and OS.get_ticks_msec()-began>=next:
			snap("%s-%03d"%[prefix,seq])
			seq+=1
			next=OS.get_ticks_msec()-began+350
	check(not g.transition_busy,"loader completed")
func loader_check(kind,map):
	var s=g.transition_loader.summary.duplicate(true)
	check(s.get("context","")==kind and s.get("map",-2)==map and s.get("progress",0)==1,"context/ready "+kind)
	check(s.get("visible_s",0)>=5.0 if kind in ["entry","return"] else s.get("visible_s",0)>0,"visible duration "+kind)
	check(s.get("max_textures",99)<=2 and s.get("files",[]).size()>0,"bounded texture deck")
	var files=s.get("files",[])
	for id in range(files.size()):
		check("race-%d-"%map in files[id],"map-only images")
		if id>0:
			check(files[id]!=files[id-1],"no consecutive repeat")
			var delta=s.swap_s[id]-s.swap_s[id-1]
			check(delta>=1.5 and delta<=2.05,"swap cadence")
	check(not g.transition_loader.photo and not g.transition_loader.previous,"textures released")
	s["memory_static"]=Performance.get_monitor(Performance.MEMORY_STATIC)
	s["nodes"]=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	s["resources"]=Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
	rows.append(s)
func startup_cadence(s):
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
	out=OS.get_environment("P42_GATE_OUT")
	Directory.new().make_dir_recursive(out)
	var startup=preload("res://boot.tscn").instance()
	get_root().add_child(startup)
	var boot=startup.get_node("Overlay/Boot")
	var begin=OS.get_ticks_msec()
	var next=0
	var seq=0
	while OS.get_ticks_msec()-begin<90000:
		yield(frame(),"completed")
		if OS.get_ticks_msec()-begin>=next:
			snap("startup-%03d"%seq)
			seq+=1
			next=OS.get_ticks_msec()-begin+350
		if boot.app and not boot.app.initializing and boot.app.arrival>=1.0 and not boot.visible:break
	g=boot.app
	check(g!=null and not g.initializing and g.arrival>=1 and not boot.visible,"actual startup ready")
	if not g or g.initializing:
		print("P42 GATE CHECKS ",checks," FAILURES ",errors)
		quit(1)
		return
	check(boot.logo_summary.get("visible_s",0)>=3,"actual standalone splash")
	check(boot.summary.get("context","")=="startup" and boot.summary.get("progress",0)==1 and boot.summary.get("files",[]).size()>0,"startup real loading")
	startup_cadence(boot.summary)
	rows.append(boot.logo_summary)
	rows.append(boot.summary)
	g.cfg.adaptive=false
	g.set_quality(3)
	g.cfg.options.weather=0
	g.cfg.options.climate=0
	g.cfg.options.laps=1
	g.cfg.options.racers=6
	yield(ui(),"completed")
	# All four selected camera transfers, five real entry/return cycles, all maps.
	var short=OS.get_environment("P42_SHORT")=="1"
	var exported=OS.get_environment("P42_EXPORTED")=="1"
	for cycle in range(1 if short else 6):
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
				if cycle==0 and OS.get_ticks_msec()-intro_begin>=seq2*260:
					snap("intro-motion-%03d"%seq2)
					seq2+=1
				check(g.race.ticks==0,"no racing during intro")
			check(shots==[0,1,2,3] and g.state=="count","four shots then count")
			check((OS.get_ticks_msec()-intro_begin)<5100 and g.mode==cycle%4,"intro total and camera")
		else:check(g.state=="count" and g.race.count==(1 if cycle==4 else 6),"free drive no competitive cinematic, actual AI setting")
		yield(wait_state("play",12),"completed")
		check(g.mode==cycle%4 and g.race.ticks<20,"countdown once selected camera")
		snap("drive-"+str(cycle))
		if cycle==0:
			g.set_physics_process(false)
			crossing(g.race)
			check(g.state=="coast","actual last gate triggers coast")
			var score=g.race.times[0]
			var origin=g.race.player.pos
			for i in range(222):
				g._physics_process(g.race.DT)
				if i%30==0:
					g.refresh(1.0/60)
					yield(frame(),"completed")
					snap("finish-coast-%03d"%i)
			check(g.state=="results" and origin.distance_to(g.race.player.pos)>5,"automatic movement and delayed board")
			check(JSON.print(g.race.identities)==JSON.print(ids) and g.race.times[0]==score,"same identities and frozen player time")
			g.refresh(1)
			yield(frame(),"completed")
			snap("finish-leaderboard")
			g.set_physics_process(true)
			if not short:
				var seed_before=g.race.number
				g.command("restart")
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
		check(g.state=="loading","return loading only on leave")
		yield(settled(90,"return"+str(cycle) if cycle<2 else ""),"completed")
		loader_check("return",map)
		check(g.state=="garage" and g.cfg.options.map==map,"actual garage return")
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
			snap("inspector")
			g.studio.command("ds_gallery")
			yield(frame(),"completed")
			snap("gallery")
			g.studio.leave()
		else:check(g.state=="garage","player hard gate")
		# Exact saved fixture, second real startup in this isolated user:// path.
		g.cfg.car=4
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
		startup_cadence(boot.summary)
		rows.append(boot.logo_summary)
		rows.append(boot.summary)
		snap("warm-garage")
	check(images>=15,"actual screenshot inventory")
	var f=File.new()
	f.open(out+"/gate.json",File.WRITE)
	f.store_string(JSON.print({"renderer":g.driver,"player":OS.has_feature("player_edition"),"developer":OS.has_feature("developer_edition"),"checks":checks,"failures":errors,"screenshots":images,"cycles":rows},"  "))
	f.close()
	print("P42 GATE CHECKS ",checks," FAILURES ",errors," screenshots=",images)
	quit(1 if errors else 0)
