extends SceneTree
# Capture an identical camera relative to each car, without timing as a benchmark.
var app
var path
var errors=0
func _init(): call_deferred("run")

func snap(label):
	app.hud.update()
	for _j in range(3): yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var img=get_root().get_texture().get_data()
	img.flip_y()
	if img.save_png(path+label+".png")!=OK: errors+=1
	print("POSE ",label," ",app.camera.transform," ",app.camera.fov)

func run():
	path="res://../build/p30/"+("before" if OS.get_environment("P30_BASE")=="1" else "after")+"/"
	app=preload("res://main.tscn").instance()
	app.testing=true
	get_root().add_child(app)
	app.set_physics_process(false)
	app.set_process(false)
	app.cfg.adaptive=false
	app.set_quality(3)
	for model in range(app.cars.size()):
		app.command("model"+str(model))
		yield(snap("garage"+str(model)),"completed")
		app.hud.hide()
		var v=app.race.player
		var f=v.forward()
		var side=Vector3(-f.z,0,f.x)
		for angle in [1,-1]:
			app.camera.translation=v.pos+f*angle*5.1-side*3.72+Vector3.UP*1.81
			app.camera.look_at(v.pos+Vector3.UP*.72,Vector3.UP)
			app.camera.fov=29
			yield(snap(("front" if angle==1 else "rear")+str(model)),"completed")
		app.hud.show()
	app.command("model0")
	app.auto_drive=true
	app.start_race(true)
	app.hud.hide()
	for tick in [1,150,318,520,770,903,1110,1360,1600,1830]:
		while app.race.ticks<tick and app.state=="play": app._physics_process(1.0/60)
		app.lock_pose=true
		app.refresh(1.0)
		yield(snap("lap"+str(tick)),"completed")
		app.lock_pose=false
	print("REVIEW FAILURES ",errors)
	quit(errors)
