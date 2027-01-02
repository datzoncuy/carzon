extends SceneTree
func _init(): call_deferred("run")
func run():
	seed(32)
	var dir=OS.get_environment("RESULTS")
	Directory.new().make_dir_recursive(dir)
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.cfg.car=3
	g.cfg.kits[3]={"legacy":Color(.911865,.145299,0),"paint":Color("e92500"),"finish":2,"rim":0,"caliper":4,"spoiler":0,"body":1,"tint":0,"front_mm":-96,"rear_mm":-96,"plate":"CARZON"}
	g.rebuild()
	g.command("lab")
	var l=g.lab
	for task in OS.get_environment("ROUTES").split(","):
		l.selection=0
		l.choice=0
		l.tier=4 if task=="ultra" else 5
		l.car=3
		l.daytime=1 if task=="day" else (2 if task.begins_with("dusk") else 3)
		l.settings.map=1
		l.settings.weather=3 if task=="rain" else 0
		l.settings.climate=0
		l.settings.difficulty=3
		l.settings.camera=0
		l.racers=1 if task=="solo" else 6
		l.number=32
		l.settings.fps=3 if task=="90" else (4 if task=="dusk120" else 2)
		l.duration_index=1
		var saved=[g.cfg.car,g.cfg.quality,g.cfg.adaptive,g.cfg.daytime,g.cfg.options.duplicate()]
		l.command("run")
		print("START ",task," ",g.render_diagnostics())
		print("DEPTH PREPASS ",ProjectSettings.get_setting("rendering/quality/depth_prepass/enable")," VERTEX SHADING ",ProjectSettings.get_setting("rendering/quality/shading/force_vertex_shading"))
		var start=OS.get_ticks_msec()
		while g.qa=="lab" and OS.get_ticks_msec()-start<100000:
			yield(self,"idle_frame")
		var report=l.report
		var restored=str(saved)==str([g.cfg.car,g.cfg.quality,g.cfg.adaptive,g.cfg.daytime,g.cfg.options])
		print("END ",task," ",report.status," restore ",restored)
		if report.status!="COMPLETE" or not restored:
			quit(1)
			return
		var f=File.new()
		f.open(dir+"/"+task+".json",File.WRITE)
		f.store_string(JSON.print(report,"  "))
		f.close()
		yield(self,"idle_frame")
	quit()
