extends SceneTree
# Actual renderer, exact owner report camera transforms. No owner descriptions or source PNGs in repository.
var failures=0
func expect(ok,msg):
	if not ok:
		failures+=1
		print("FAIL ",msg)
func _init(): call_deferred("run")
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
func capture(g,root,id):
	yield(frame(),"completed")
	yield(frame(),"completed")
	var image=g.world.get_texture().get_data()
	expect(image!=null and not image.is_empty(),"viewport "+id)
	if image:
		expect(image.get_width()==2000 and image.get_height()==900,"resolution "+id+" "+str(image.get_size()))
		image.lock()
		var nonblack=0
		for x in range(10):
			for y in range(6):
				var c=image.get_pixel(int((x+.5)*image.get_width()/10),int((y+.5)*image.get_height()/6))
				if c.r+c.g+c.b>.045: nonblack+=1
		image.unlock()
		expect(nonblack>10,"nonblack "+id)
		expect(image.save_png(root+"/"+id+".png")==OK,"write "+id)
func run():
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	var out=ProjectSettings.globalize_path("res://../build/p34-evidence/"+g.driver)
	Directory.new().make_dir_recursive(out)
	var f=File.new()
	f.open("res://tests/p34_views.json",File.READ)
	var views=JSON.parse(f.get_as_text()).result
	f.close()
	expect(views.size()==38,"38 report IDs")
	var st=g.studio
	if g.driver=="GLES3": st.store.root="user://p34-actual-reports-"+str(OS.get_ticks_usec())+"/inspection_reports"
	var active_map=-1
	var count=0
	for v in views:
		if active_map!=v.map:
			if active_map!=-1: st.leave()
			g.command("studio")
			st.map_id=v.map
			st.quality=v.quality
			st.hour=v.hour
			st.weather_id=v.weather
			st.command("ds_enter")
			active_map=v.map
		st.body.translation=Vector3(v.pos[0],v.pos[1],v.pos[2])
		st.pitch=deg2rad(v.rot[0])
		st.yaw=deg2rad(v.rot[1])
		st.fov=v.fov
		st.hour=v.hour
		st.weather_id=v.weather
		st.weather.begin(v.weather,0,0)
		g.set_time(v.hour)
		g.world.size=Vector2(2000,900)
		st.apply_camera()
		st.world_update()
		expect(g.camera.translation.distance_to(st.body.translation)<.001,"camera position")
		expect(abs(g.camera.fov-v.fov)<.001,"camera FOV")
		yield(capture(g,out,v.id),"completed")
		if g.driver=="GLES3":
			var actual=Image.new()
			expect(actual.load(out+"/"+v.id+".png")==OK,"actual screenshot for batch")
			var metadata=st.metadata()
			metadata.kind="issue"
			metadata.owner_description="P34 actual QA capture "+v.id
			expect(st.store.save_report(actual,metadata)!="","save actual visual QA report")
		print("POSE ",v.id," ",g.driver," map ",v.map," draw ",Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME)," verts ",Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME)," texture ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
		count+=1
	expect(count==38,"all 38 captured")
	if g.driver=="GLES3":
		st.command("ds_gallery")
		st.command("ds_exportall")
		var until=OS.get_ticks_msec()+90000
		while st.export_worker and OS.get_ticks_msec()<until:
			yield(self,"idle_frame")
			st.tick(.01)
		expect(st.export_worker==null and st.zip_path!="" and st.store.list_reports().size()==38,"one click 38 actual reports")
		if st.zip_path!="":
			expect(Directory.new().copy(st.zip_path,ProjectSettings.globalize_path("res://../build/p34-report-check.zip"))==OK,"QA archive")
		st.command("ds_galleryback")
	for map_id in [0,1]:
		if active_map!=map_id:
			st.leave()
			g.command("studio")
			st.map_id=map_id
			st.quality=4
			st.command("ds_enter")
			active_map=map_id
		for condition in [0,4,5]:
			st.reset_camera()
			st.body.translation+=Vector3.UP*5
			st.hour=3 if condition==4 else 1
			st.weather_id=condition
			st.weather.begin(condition,0,0)
			g.set_time(st.hour)
			g.world.size=Vector2(2000,900)
			st.apply_camera()
			st.world_update()
			yield(capture(g,out,"weather-"+str(map_id)+"-"+str(condition)),"completed")
		var selected=null
		for v in views:
			if v.id==("1798435133-1535211539" if map_id==0 else "1798434434-836256609"): selected=v
		expect(selected!=null,"matched fog camera")
		if selected:
			for cond in [0,4]:
				st.body.translation=Vector3(selected.pos[0],selected.pos[1],selected.pos[2])
				st.yaw=deg2rad(selected.rot[1])
				st.pitch=deg2rad(selected.rot[0])
				st.fov=selected.fov
				st.hour=3
				st.weather_id=cond
				st.weather.begin(cond,0,0)
				g.set_time(3)
				g.world.size=Vector2(2000,900)
				st.apply_camera()
				st.world_update()
				yield(capture(g,out,"fog-night-"+str(map_id)+"-"+str(cond)),"completed")
	# Supplement report captures with a moving lantern from a fixed view, both renderers.
	if active_map!=0:
		st.leave()
		g.command("studio")
		st.map_id=0
		st.quality=4
		st.command("ds_enter")
	st.hour=3
	st.weather_id=4
	st.weather.begin(4,0,0)
	g.set_time(3)
	st.body.translation=Vector3(-25.454935,9.457565,117.662491)
	st.yaw=deg2rad(-114.771576)
	st.pitch=deg2rad(-2.506124)
	st.fov=70
	st.apply_camera()
	st.world_update()
	for k in range(4):
		for j in range(20): g.valley.beacon.preview(.1)
		yield(capture(g,out,"beacon-motion-"+str(k)),"completed")
	print("P34 EVIDENCE FAILURES ",failures)
	quit(1 if failures else 0)
