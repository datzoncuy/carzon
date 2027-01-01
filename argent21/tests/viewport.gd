extends SceneTree
# Run separately from packaging so Windows can choose a different root size.
var errors=0
func _init():
	call_deferred("verify")

func expect(condition,reason):
	if not condition:
		print("FAIL ",reason)
		errors+=1

func verify():
	var app=preload("res://main.tscn").instance()
	app.testing=true
	get_root().add_child(app)
	app.set_physics_process(false)
	app.set_process(false)
	var size=get_root().size
	for i in range(6):
		app.set_quality(i)
		expect(abs(app.world.size.aspect()-size.aspect())<0.005,"aspect")
	var bounds=Rect2(Vector2.ZERO,size)
	for page in ["garage","options","play","pause","results"]:
		if page=="play": app.start_race(true)
		if page=="results":
			app.race.times=[40.0,41.5,42.0,43.0,44.0,45.0]
			app.race.gates=[8,8,8,8,8,8]
		app.change(page)
		yield(self,"idle_frame")
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
		var h=app.hud
		if page=="results":
			# P43 now deliberately locks touch zones during real panel entry.
			# This historical viewport fixture disables app._process(), so
			# drive the same animator on explicit frame steps before testing
			# bounds. Verify the initial lock AND the unlocked final zones.
			expect(h.zones.empty(),"results entry input lock")
			var steps=0
			while h.result_age<h.RESULT_MOTION and steps<60:
				h.animate_tick(1.0/60.0)
				h.update()
				yield(self,"idle_frame")
				yield(VisualServer,"frame_post_draw")
				steps+=1
			expect(h.result_age>=h.RESULT_MOTION,"results entry animation completed")
			expect(h.zones.has("garage") and h.zones.has("restart"),"results action zones after animation")
		expect(h.zones.size()>=2,page)
		for key in h.zones:
			var r=h.zones[key]
			var region=Rect2(h.rect_position+r.position*h.k,r.size*h.k)
			expect(bounds.encloses(region),page+" bounds "+key)
			for other in h.zones:
				if other!=key: expect(not r.intersects(h.zones[other]),"touch overlap "+key)
		if page in ["garage","play"]:
			var dest="res://../build/p21/test-%dx%d-%s.png" % [size.x,size.y,page]
			var img=get_root().get_texture().get_data()
			img.flip_y()
			if not File.new().file_exists(dest): expect(img.save_png(dest)==OK,"PNG")
	app.set_quality(2)
	app.start_race(true)
	var fixed=app.world.size
	for i in range(360): app._process(1.0/30)
	expect(app.zoom==1.0 and app.world.size==fixed,"default OFF fixed under pressure")
	app.cfg.adaptive=true
	app.set_quality(2)
	for i in range(360): app._process(1.0/30)
	expect(app.zoom<=0.71,"opt-in scale-down")
	var lo=app.zoom
	for i in range(1440): app._process(1.0/60)
	expect(app.zoom>lo+.08 and app.zoom<=1.0,"bounded recovery after clean windows")
	for i in range(3000): app._process(1.0/60)
	expect(app.zoom>=0.99,"eventual full scale recovery")
	app.begin_test("compare",[2])
	app._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	expect(app.qa=="" and app.state=="garage" and not app.metrics.active,"cancel on focus loss")
	print("VIEWPORT ",size," adaptive ",lo," -> ",app.zoom," errors ",errors)
	quit(1 if errors else 0)
