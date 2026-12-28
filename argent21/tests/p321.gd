extends SceneTree
# Runtime smoke test; software rendering is not evidence of physical-phone performance.
var failures=0
var headless=OS.get_name()=="Server"
func expect(ok,msg):
	if not ok:
		failures+=1
		print("FAIL ",msg)
func _init(): call_deferred("run")
func run():
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	var old=g.cfg.options.duplicate(true)
	var oldq=g.cfg.quality
	var oldh=g.cfg.daytime
	var st=g.studio
	for map in [0,1]:
		g.command("studio")
		expect(g.state=="studio","menu")
		st.map_id=map
		st.quality=0
		st.command("ds_enter")
		expect(g.state=="inspect" and g.valley.city==bool(map),"actual map")
		expect(not g.markers.visible,"markers hidden")
		for c in g.cars: expect(not c.visible,"cars hidden")
		expect(is_instance_valid(st.body) and st.collisions.entries.size()>0,"collision geometry registered")
		yield(self,"physics_frame")
		yield(self,"physics_frame")
		var start=st.body.translation
		st.move=Vector2(0,-1)
		for i in range(20): st.physics(1.0/60)
		expect(start.distance_to(st.body.translation)>.05,"move")
		st.release_controls()
		var old_yaw=st.yaw
		st.look=Vector2(.7,-.25)
		st.fingers[3]="ascend"
		var height=st.body.translation.y
		for i in range(20): st.physics(1.0/60)
		expect(st.yaw!=old_yaw and st.body.translation.y>height,"look and rise")
		st.release_controls()
		expect(st.fingers.empty() and st.move==Vector2.ZERO and st.look==Vector2.ZERO,"release")
		st.command("ds_time")
		expect(g.cfg.daytime==st.hour,"time")
		st.command("ds_weather")
		expect(st.weather.index==st.weather_id,"weather")
		st.command("ds_quality")
		expect(g.cfg.quality==st.quality,"quality")
		st.command("ds_speed")
		st.command("ds_fov-")
		expect(st.fov==65,"fov")
		st.command("ds_reset")
		expect(st.fov==70,"reset")
		st.selection={}
		var data=st.metadata()
		expect(data.selected_object_id==null and data.map_id==map and data.camera_world_position.size()==3,"area metadata")
		if not headless:
			var dir="user://p321-runtime-test-"+str(map)+"-"+str(OS.get_ticks_usec())
			st.store.root=dir
			st.command("ds_report")
			st.description.text="QA actual viewport"
			st.command("ds_submit")
			for i in range(20):
				yield(self,"idle_frame")
				if not st.capturing: break
			var reports=st.store.list_reports()
			expect(reports.size()==1,"actual screenshot + report")
			if reports.size()==1:
				var id=reports[0].report_id
				var img=Image.new()
				expect(img.load(st.store.path(id,"screenshot.png"))==OK and img.get_width()==int(g.world.size.x),"actual viewport PNG dimensions")
				expect(st.store.remove(id),"cleanup QA report")
			Directory.new().remove(dir)
		else: print("P321 HEADLESS: actual viewport capture not tested")
		st.leave()
		expect(g.state=="garage" and g.cfg.quality==oldq and g.cfg.daytime==oldh,"restore gameplay settings")
		for k in old: expect(g.cfg.options[k]==old[k],"restore "+k)
		expect(not is_instance_valid(st.body),"inspection body cleanup")
	g.command("quick")
	g.start_race(true)
	expect(g.state=="play" and g.race.count==6,"race regression entry")
	g.command("garage")
	g.command("explore")
	g.start_race(true)
	expect(g.state=="play" and g.race.free_drive,"free drive regression entry")
	g.command("garage")
	print("P321 FAILURES ",failures)
	quit(1 if failures else 0)
