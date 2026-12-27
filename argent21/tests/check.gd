extends SceneTree
var failures=0
var app
var path="res://../build/p21/"
func _init():
	call_deferred("run")

func check(ok,why):
	if not ok:
		print("FAIL ",why)
		failures+=1

func snap(label):
	yield(self,"idle_frame")
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var img=get_root().get_texture().get_data()
	img.flip_y()
	var file=path+"final04-"+app.driver+"-"+label+".png"
	if not File.new().file_exists(file): check(img.save_png(file)==OK,label)
	print("SCENE ",label," ",img.get_size())

func run():
	app=preload("res://main.tscn").instance()
	app.testing=true
	get_root().add_child(app)
	app.set_physics_process(false)
	app.cfg.adaptive=false
	check(app.sounds.layers.size()==4,"audio layers")
	for n in range(5):
		app.command("q"+str(n))
		yield(self,"idle_frame")
		check(app.cfg.quality==n,"tier")
	yield(snap("showroom"),"completed")
	app.command("model1")
	check(app.cfg.car==1,"Elara")
	yield(snap("gt"),"completed")
	app.command("options")
	yield(snap("options"),"completed")
	app.command("back")
	app.command("start")
	for i in range(180): app._physics_process(1.0/60)
	app.cut=0
	check(app.state=="play","green")
	yield(snap("launch"),"completed")
	for key in ["gas","left"]:
		var p=app.hud.zones[key]
		app.hud.touch(key,app.hud.rect_position+app.hud.k*(p.position+p.size/2),true)
	check(app.hud.axes()==Vector3(1,0,1),"multi-touch")
	for i in range(90): app._physics_process(1.0/60)
	check(app.race.player.speed>1.0,"acceleration")
	app.command("pause")
	check(app.hud.axes()==Vector3.ZERO,"release")
	var t=app.race.ticks
	app._physics_process(1.0/60)
	check(app.race.ticks==t,"pause")
	app.command("back")
	app.command("reset")
	check(app.race.penalty==2 and app.race.player.speed==0,"restore")
	app.command("restart")
	check(app.countdown==180 and app.race.elapsed()==0,"restart")
	var r=app.race
	r.progress(0,2.5,0)
	check(r.invalid and r.gates[0]==0,"skip")
	r.begin(0)
	for i in range(160): r.step(Vector3(0,1,0))
	check(r.player.speed<0 and r.wrong_way and r.gates[0]==0,"reverse")
	r.begin(0)
	for i in range(360): r.step(Vector3(1,0,0))
	check(r.player.hits>0 and abs(r.player.Road.lateral(r.player.pos))<5.6,"rail")
	for n in range(3):
		app.cfg.car=n
		app.start_race(true)
		app.auto_drive=true
		var passed=0
		for i in range(4800):
			app._physics_process(1.0/60)
			if i in [260,750,1210] and n==0:
				app.refresh(1.0)
				yield(snap("lap"+str(i)),"completed")
			if r.gates[0]!=passed:
				check(r.gates[0]==passed+1,"order")
				passed+=1
			if app.state=="results": break
		print("RACE ",n," ",r.times," ",r.gates," ",r.player.distance," hits ",r.player.hits," contact ",r.touches)
		check(r.times[0]>0 and passed==8 and r.penalty==0 and app.cfg.best[n]==0 and r.gates[1]>4,"finish")
		if n==1: yield(snap("end"),"completed")
		r.begin(n)
		for i in range(4800):
			r.step(Vector3.ZERO)
			if r.times[1]>0: break
		check(r.times[1]>0 and not r.leading(),"opponent finish")
		print("AI ",r.times[1]," hits ",r.cpu.hits)
	app.command("garage")
	var m=app.metrics
	m.begin(0)
	for i in range(6): m.tick(5000000+i*20000)
	check(m.samples.size()==5 and m.elapsed==100000,"warmup")
	m.interrupt("test")
	check(not m.active and m.samples.empty(),"interruption")
	print("P21 TEST FAILURES ",failures)
	quit(1 if failures else 0)
