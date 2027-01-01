extends SceneTree
var app
var problems=0
var root_path="res://../build/"
func _init():
	call_deferred("run")

func check(ok,label):
	if not ok:
		print("FAIL ",label)
		problems+=1

func shot(label):
	var img=get_root().get_texture().get_data()
	img.flip_y()
	check(img.save_png(root_path+label+".png")==OK,"screenshot")

func run():
	app=preload("res://main.tscn").instance()
	app.testing=true
	get_root().add_child(app)
	app.command("lab")
	var l=app.lab
	var h=app.hud
	var m=app.metrics.summarize([10000,20000,30000,40000,100000],200000,1)
	check(m.fps==25 and m.low1_fps==10 and m.p99_ms==100 and m.median_ms==30 and m.over_100==0 and m.over_33_33==2,"statistics")
	var original=[app.cfg.car,app.cfg.quality,app.cfg.adaptive]
	for i in range(3): yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	shot("menu")
	for key in h.zones:
		check(Rect2(Vector2.ZERO,h.rect_size).encloses(h.zones[key]),key)
		for other in h.zones:
			if key!=other: check(not h.zones[key].intersects(h.zones[other]),key+other)
	l.command("mode4")
	l.command("car")
	l.command("run")
	check(l.row.physics.fixture_ok,"fixture")
	for _i in range(2600): app._physics_process(1.0/60)
	check(app.laps>0 and l.row.resets==1 and l.row.ai_gates>0,"lap+reset")
	app._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	check(l.report.status=="INTERRUPTED" and not app.metrics.active,"focus")
	app._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
	l.command("exit")
	l.command("mode1")
	l.command("run")
	check(app.cfg.quality==0 and app.queue==[1,2,3,4,5],"comparison includes all six tiers")
	l.command("stop")
	check(l.report.status=="STOPPED","stop")
	l.command("exit")
	l.command("mode5")
	l.command("run")
	var deadline=OS.get_ticks_msec()+60000
	var captured=false
	while app.qa=="lab" and OS.get_ticks_msec()<deadline:
		yield(self,"idle_frame")
		if l.elapsed>7 and not captured:
			shot("auto")
			captured=true
	check(l.report.status=="COMPLETE" and l.report.screenshot,"visual completion")
	check(original==[app.cfg.car,app.cfg.quality,app.cfg.adaptive],"restore")
	yield(VisualServer,"frame_post_draw")
	shot("results")
	var s=l.store
	s.load_history()
	check(s.history.size()>=3 and s.history[0].status=="COMPLETE" and s.history[2].status=="INTERRUPTED","history")
	for ext in ["json","txt","csv","png"]:
		var path=s.export_report(s.history[0],ext)
		var f=File.new()
		check(f.open(path,File.READ)==OK and f.get_len()>100,ext)
		f.close()
		var dest=root_path+"sample."+ext
		check(Directory.new().copy(path,dest)==OK,"copy "+ext)
	print("LAB FAILURES ",problems)
	quit(1 if problems else 0)
