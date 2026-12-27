extends SceneTree
# Re-render gameplay using a fixed 60 Hz simulation and 30 Hz presentation.
# This offline capture never feeds benchmark results.
func _init():
	call_deferred("film")

func film():
	var path="res://../build/p21/r04/desktop/"
	if File.new().file_exists(path+"video-telemetry.csv"):
		print("Capture already exists")
		quit(1)
		return
	var app=preload("res://main.tscn").instance()
	app.testing=true
	get_root().add_child(app)
	app.set_physics_process(false)
	app.cfg.adaptive=false
	app.set_quality(4)
	for i in range(8): yield(self,"idle_frame")
	var trace=File.new()
	if trace.open(path+"video-telemetry.csv",File.WRITE)!=OK:
		quit(1)
		return
	trace.store_line("frame,rpm,speed,gas,slip,hits,gear,state,cue")
	var stop=0
	var last=0
	for i in range(1900):
		var cue=0.0
		if i==69: app.command("model1")
		if i==145:
			app.auto_drive=true
			app.start_race()
			cue=0.9
		if i in [175,205]: cue=0.9
		if i==234: cue=1.52
		if i in [460,693,912,1078]: app.command("cam")
		for j in range(2): app._physics_process(1.0/60)
		if last!=app.race.gates[0]:
			last=app.race.gates[0]
			cue=1.21 if last<8 else 1.7
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
		var img=get_root().get_texture().get_data()
		img.flip_y()
		if img.save_png(path+"frames/%04d.png" % i)!=OK:
			quit(1)
			return
		var v=app.race.player
		trace.store_line("%d,%.4f,%.4f,%.4f,%.4f,%d,%d,%s,%.3f" % [i,v.rpm(),v.speed,v.throttle,v.slip,v.hits,v.gear(),app.state,cue])
		if i%120==0: print("Frame ",i," gates ",last)
		if app.state=="results":
			stop+=1
			if stop==95: break
	trace.close()
	print("Film gates ",last," lap ",app.race.times[0])
	quit(0 if last==8 else 1)
