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
	if image:
		image.lock()
		var lit=0
		for x in range(8):
			for y in range(5):
				var c=image.get_pixel(int((x+.5)*image.get_width()/8),int((y+.5)*image.get_height()/5))
				if c.r+c.g+c.b>.07: lit+=1
		image.unlock()
		expect(lit>4,"not black viewport "+path)
		expect(image.save_png(path)==OK,"write PNG")
func frame_target(st,target,offset):
	st.body.translation=target+offset
	var delta=(target-st.body.translation).normalized()
	st.yaw=atan2(-delta.x,-delta.z)
	st.pitch=asin(delta.y)
	st.apply_camera()
	st.world_update()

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
	if g.driver=="GLES3": st.store.root="user://p33-actual-reports-"+str(OS.get_ticks_usec())+"/inspection_reports"
	var actual_count=0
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
		for n in g.valley.local_nodes: expect(not n.is_visible_in_tree(),"other-map geometry hidden")
		var capture=root+"/"+g.driver+"-"+v.id+".png"
		yield(snap(g,capture),"completed")
		if g.driver=="GLES3" and actual_count<12:
			var image=Image.new()
			expect(image.load(capture)==OK,"actual screenshot for export")
			var metadata=st.metadata()
			metadata.kind="issue"
			metadata.owner_description="QA actual rendered view "+str(actual_count+1)
			expect(st.store.save_report(image,metadata)!="","save actual report")
			actual_count+=1
	if g.driver=="GLES3":
		st.command("ds_gallery")
		st.command("ds_exportall")
		var until=OS.get_ticks_msec()+90000
		while st.export_worker and OS.get_ticks_msec()<until:
			yield(self,"idle_frame")
			st.tick(.01)
		expect(st.export_worker==null and st.zip_path!="" and st.store.list_reports().size()==12,"one click actual 12 report export")
		if st.zip_path!="":
			expect(Directory.new().copy(st.zip_path,root+"/actual-12-reports.zip")==OK,"export artifact")
		st.command("ds_galleryback")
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
	var location=st.body.translation+Vector3.UP*20
	st.detail_data={"camera_world_position":[location.x,location.y,location.z],"camera_rotation":[20,72,0],"map_id":1,"camera_fov":63,"time_preset":"SIANG","weather_preset":"CERAH","graphics_profile":"HIGH"}
	st.command("ds_location")
	for _i in range(5): yield(self,"physics_frame")
	expect(st.body.translation.distance_to(location)<.1 and abs(st.fov-63)<.01,"report location restored")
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
		var targets=[]
		if map==0:
			var cabin=preload("res://road.gd").at(.32,28)
			cabin.y=.28
			targets.append(["lake-cabin",cabin+Vector3.UP*3,Vector3(16,24,19)])
			targets.append(["lake-lighthouse",g.valley.beacon.base+Vector3.UP*12,Vector3(22,26,24)])
		else:
			var yard=preload("res://velora.gd").at(1.1,20)
			targets.append(["port-yard",yard,Vector3(38,40,35)])
			var vessel=preload("res://velora.gd").at(80.0*TAU/896.0,116)
			targets.append(["port-maritime",vessel,Vector3(30,32,35)])
		for target in targets:
			frame_target(st,target[1],target[2])
			yield(snap(g,root+"/"+g.driver+"-snow-"+target[0]+".png"),"completed")
		st.reset_camera()
		st.pitch=-.33
		st.apply_camera()
		st.world_update()
		st.weather_id=0
		st.weather.begin(0,0,0)
		g.valley.last_weather=-1
		st.world_update()
		yield(snap(g,root+"/"+g.driver+"-clear-map-"+str(map)+".png"),"completed")
		st.leave()
	print("P33 EVIDENCE FAILURES ",failures)
	quit(1 if failures else 0)
