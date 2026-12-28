extends SceneTree
# Renderer-required acceptance: no fabricated framebuffer or collision evidence.
var errors=0
func expect(ok,msg):
	if not ok:
		errors+=1
		print("FAIL ",msg)
func _init(): call_deferred("run")
func run():
	var root=ProjectSettings.globalize_path("res://../build/inspector-evidence")
	var fs=Directory.new()
	fs.make_dir_recursive(root)
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	var st=g.studio
	for map in [0,1]:
		g.command("studio")
		st.map_id=map
		st.quality=3
		st.hour=3 if map==1 else 1
		st.command("ds_enter")
		st.store.root="user://inspection-evidence-"+str(map)+"-"+str(OS.get_ticks_usec())
		st.world_update()
		yield(self,"physics_frame")
		yield(self,"physics_frame")
		expect(st.collisions.active.size()>0,"active real mesh proxies")
		st.pitch=-1.45
		st.apply_camera()
		st.pick()
		expect(not st.selection.empty(),"road mesh ray "+str(map))
		if not st.selection.empty(): print("P321 PICK ",map," ",st.selection.object_id," ",st.selection.hit_position)
		var start=st.body.translation
		var result=st.body.move_and_collide(Vector3.DOWN*12)
		expect(result!=null and st.body.translation.y<start.y and st.body.translation.y>start.y-7,"swept solid road collision")
		st.reset_camera()
		yield(self,"physics_frame")
		# Exercise the three touch indices together with actual HUD hit zones.
		g.hud.update()
		yield(self,"idle_frame")
		st.touch(11,Vector2(110,430),true)
		st.touch(12,Vector2(g.hud.width-50,310),true)
		var before_yaw=st.yaw
		st.touch(12,Vector2(g.hud.width-80,290),true,true)
		st.touch(13,Vector2(242,435),true)
		expect(st.move.length()>.1 and st.yaw!=before_yaw and st.fingers.values().has("ascend"),"three simultaneous touch roles")
		st.touch(11,Vector2.ZERO,false)
		st.touch(12,Vector2.ZERO,false)
		st.touch(13,Vector2.ZERO,false)
		expect(st.move==Vector2.ZERO and st.look==Vector2.ZERO and st.fingers.empty(),"release all indices")
		st.release_controls()
		st.reset_camera()
		st.world_update()
		g.hud.update()
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
		var ui=get_root().get_texture().get_data()
		ui.flip_y()
		expect(ui.save_png(root+"/map-"+str(map)+"-hud.png")==OK,"HUD PNG")
		st.command("ds_report")
		st.description.text="CI actual rendered report"
		st.command("ds_submit")
		for i in range(30):
			yield(self,"idle_frame")
			if not st.capturing: break
		var reports=st.store.list_reports()
		expect(reports.size()==1,"report from current world viewport")
		if reports.size()==1:
			var id=reports[0].report_id
			for f in ["screenshot.png","report.json","report.txt"]:
				expect(fs.copy(st.store.path(id,f),root+"/map-"+str(map)+"-"+f)==OK,"persist "+f)
			st.store.remove(id)
		st.leave()
		fs.remove(st.store.root)
	print("P321 EVIDENCE FAILURES ",errors)
	quit(1 if errors else 0)
