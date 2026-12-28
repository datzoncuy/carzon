extends SceneTree
var failures=0
func expect(ok,msg):
	if not ok:
		failures+=1
		print("FAIL ",msg)
func _init(): call_deferred("run")
func snap(g,path):
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var image=g.world.get_texture().get_data()
	expect(image!=null and not image.is_empty(),"actual viewport")
	if image: expect(image.save_png(path)==OK,"write PNG")
func run():
	var root=ProjectSettings.globalize_path("res://../build/p33-evidence")
	Directory.new().make_dir_recursive(root)
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	var st=g.studio
	var f=File.new()
	f.open("res://tests/p33_views.json",File.READ)
	var views=JSON.parse(f.get_as_text()).result
	f.close()
	g.command("studio")
	st.map_id=1
	st.quality=4
	st.command("ds_enter")
	for v in views:
		st.body.translation=Vector3(v.pos[0],v.pos[1],v.pos[2])
		st.pitch=deg2rad(v.rot[0])
		st.yaw=deg2rad(v.rot[1])
		st.hour=v.hour
		st.weather_id=v.weather
		st.weather.begin(v.weather,0,0)
		g.set_time(v.hour)
		st.apply_camera()
		st.world_update()
		var visible=0
		for row in g.valley.port.sectors:
			if row[1].visible: visible+=1
		expect(visible==32,"inspector structural coverage")
		yield(snap(g,root+"/"+g.driver+"-"+v.id+".png"),"completed")
	st.reset_camera()
	st.world_update()
	g.hud.update()
	yield(self,"idle_frame")
	st.touch(11,Vector2(110,430),true)
	st.touch(12,Vector2(g.hud.width-65,310),true)
	st.touch(13,Vector2(242,435),true)
	var before=st.yaw
	st.touch(12,Vector2(g.hud.width-92,280),true,true)
	expect(st.move.length()>.1 and st.yaw!=before and st.fingers.values().has("ascend"),"three simultaneous touch roles")
	st.release_controls()
	expect(st.fingers.empty() and st.move==Vector2.ZERO,"release all")
	st.leave()
	for map in [0,1]:
		g.command("studio")
		st.map_id=map
		st.quality=3
		st.hour=1
		st.weather_id=5
		st.command("ds_enter")
		st.pitch=-.33
		st.apply_camera()
		st.world_update()
		yield(snap(g,root+"/"+g.driver+"-snow-map-"+str(map)+".png"),"completed")
		st.weather_id=0
		st.weather.begin(0,0,0)
		g.valley.last_weather=-1
		st.world_update()
		yield(snap(g,root+"/"+g.driver+"-clear-map-"+str(map)+".png"),"completed")
		st.leave()
	print("P33 EVIDENCE FAILURES ",failures)
	quit(1 if failures else 0)
