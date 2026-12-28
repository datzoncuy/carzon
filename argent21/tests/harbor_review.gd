extends SceneTree
var g
var dir="res://../build/p32/"
func _init(): call_deferred("run")
func shot(label):
	g.refresh(1)
	g.hud.update()
	yield(self,"idle_frame")
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var img=get_root().get_texture().get_data()
	img.flip_y()
	print("SHOT ",label," ",img.save_png(dir+label+".png")," calls ",Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME))
func pose(t,s=1.0):
	g.race.player.lane=s
	g.race.player.reset(t)
	g.cut_motion()
func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.set_quality(3)
	g.cfg.adaptive=false
	var o=g.cfg.options
	g.command("model2")
	yield(shot("lake-garage"),"completed")
	g.start_race(true)
	for i in range(480): g.race.step(g.race.player.test_inputs())
	yield(shot("lake"),"completed")
	g.command("garage")
	g.command("map")
	for i in range(7):
		g.command("model"+str(i))
		yield(shot("model"+str(i)),"completed")
	g.command("model4")
	g.command("custom")
	g.cfg.kits[4]={"paint":Color("ef3560"),"body":1,"wheel":2,"spoiler":2,"rim":3,"plate":"DRS 32","caliper":4,"finish":1}
	g.rebuild()
	yield(shot("custom"),"completed")
	g.command("back")
	g.command("quick")
	yield(shot("setup"),"completed")
	g.start_race(true)
	g.cut=0
	g.refresh(1)
	g.camera.translation=g.R.at(-.048,-4,7)
	g.camera.look_at(g.R.at(.013,0,1),Vector3.UP)
	g.camera.fov=58
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var img=get_root().get_texture().get_data()
	img.flip_y()
	img.save_png(dir+"grid.png")
	for j in range(4):
		g.mode=j
		pose(.845)
		yield(shot("camera"+str(j)),"completed")
	g.mode=0
	for j in range(4):
		g.set_time(j)
		pose(3.245)
		yield(shot("hour"+str(j)),"completed")
	g.set_time(2)
	for t in [1.52,2.31,3.41,4.5,5.67,.15]:
		pose(t)
		yield(shot("sector"+str(t)),"completed")
	g.set_time(1)
	for j in range(6):
		g.race.weather.begin(j,0,32)
		pose(.97)
		g.refresh(1)
		for k in range(9): yield(self,"idle_frame")
		yield(shot("weather"+str(j)),"completed")
	g.command("garage")
	g.command("explore")
	g.start_race(true)
	pose(.22,-48)
	yield(shot("free"),"completed")
	g.command("garage")
	g.command("options")
	yield(shot("options"),"completed")
	g.command("back")
	g.command("lab")
	yield(shot("laboratory"),"completed")
	quit()
