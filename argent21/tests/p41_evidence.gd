extends SceneTree
var failures=0
var g
var out
func check(ok,label):
	if not ok:
		failures+=1
		print("P41 FAIL ",label)
func _init(): call_deferred("run")
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
func capture(id,clean=true):
	yield(frame(),"completed")
	yield(frame(),"completed")
	var img=(g.world if clean else get_root()).get_texture().get_data()
	check(img!=null and not img.is_empty(),"capture "+id)
	if img and not img.is_empty():
		img.convert(Image.FORMAT_RGB8)
		if not clean: img.flip_y()
		var sample=img.duplicate()
		sample.resize(16,8)
		sample.lock()
		var bright=0
		for x in range(16):
			for y in range(8):
				if sample.get_pixel(x,y).v>.10: bright+=1
		sample.unlock()
		check(bright>12,"nonblank "+id)
		check(img.save_png(out+"/"+id+".png")==OK,"save "+id)
func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.cfg.adaptive=false
	out=ProjectSettings.globalize_path("res://../build/p41-evidence/"+g.driver)
	Directory.new().make_dir_recursive(out)
	var f=File.new()
	f.open("res://tests/p41_views.json",File.READ)
	var views=JSON.parse(f.get_as_text()).result
	f.close()
	g.command("studio")
	var st=g.studio
	st.map_id=2
	st.quality=4
	st.hour=1
	st.weather_id=0
	st.command("ds_enter")
	check(g.valley.vale.herd.animals.size()>=3,"pasture cattle")
	for v in views:
		st.body.translation=Vector3(v.pos[0],v.pos[1],v.pos[2])
		st.pitch=deg2rad(v.rot[0])
		st.yaw=deg2rad(v.rot[1])
		st.fov=v.fov
		g.world.size=Vector2(2000,900)
		st.apply_camera()
		st.world_update()
		yield(capture(v.id),"completed")
		print("P41 POSE ",v.id," draw ",Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME)," verts ",Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME))
	# Extra pasture close shot and three successive animation frames.
	if g.valley.vale.herd.animals.size()>0:
		var cow=g.valley.vale.herd.animals[0][0]
		st.body.translation=cow.translation+Vector3(5,2.4,5)
		g.camera.translation=st.body.translation
		g.camera.look_at(cow.translation+Vector3.UP*.7,Vector3.UP)
		g.camera.fov=58
		g.valley.update_lod(g.camera.translation,4)
		yield(capture("pasture-close"),"completed")
	st.leave()
	# Actual racing stills from all three maps with six real race grid cars.
	# Capture before any added overlay and while the player/AI are running.
	for map in range(3):
		for j in range(3 if map==2 else 2):
			g.cfg.options.map=map
			g.cfg.car=(map*2+j)%7
			g.cfg.options.racers=6
			g.cfg.options.laps=1
			g.cfg.options.weather=j*2
			g.set_time(1+j)
			g.free=false
			g.auto_drive=true
			g.start_race(true)
			for k in range(120+j*45): g._physics_process(1.0/60)
			g.mode=0
			g.refresh(1)
			g.world.size=Vector2(1280,576)
			yield(capture("race-"+str(map)+"-"+str(j)),"completed")
			print("P41 RACE ",map," car ",g.cfg.car," count ",g.race.count," ticks ",g.race.ticks)
			if g.driver=="GLES3" and j==0:
				var frames=out+"/clip-"+str(map)
				Directory.new().make_dir_recursive(frames)
				g.world.size=Vector2(960,432)
				for frame_id in range(30):
					for _step in range(5): g._physics_process(1.0/60)
					g.refresh(5.0/60)
					yield(frame(),"completed")
					var shot=g.world.get_texture().get_data()
					shot.convert(Image.FORMAT_RGB8)
					check(shot.save_png(frames+"/%03d.png"%frame_id)==OK,"gameplay video frame")
	g.open_garage()
	g.command("options")
	g.command("controller")
	g.hud.update()
	yield(capture("controller",false),"completed")
	g.hud.pad.set_opacity(46)
	g.hud.pad.request_exit(g.hud)
	g.hud.update()
	yield(capture("controller-modal",false),"completed")
	g.hud.pad.handle_action(g.hud,"continue_edit")
	g.hud.pad.tick(g.hud,.18)
	g.hud.pad.handle_action(g.hud,"save")
	g.open_garage()
	g.command("photo")
	for i in range(8): g.refresh(.05)
	g.hud.update()
	yield(capture("photo",false),"completed")
	g.command("back")
	print("P41 EVIDENCE FAILURES ",failures)
	quit(1 if failures else 0)
