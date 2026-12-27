extends SceneTree
var g
var folder
var errors=0
func _init(): call_deferred("run")

func shot(name,eye,aim,fov):
	g.camera.translation=eye
	g.camera.look_at(aim,Vector3.UP)
	g.camera.fov=fov
	g.valley.update_lod(eye,g.cfg.quality)
	for _i in range(4): yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var img=get_root().get_texture().get_data()
	img.flip_y()
	if img.save_png("res://../build/p31/"+folder+"/"+name+".png")!=OK: errors+=1
	print("POSE ",name," ",g.camera.transform," ",fov)

func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.cfg.adaptive=false
	g.set_quality(3 if g.driver=="GLES3" else 0)
	g.command("model2")
	var first=0
	var end=4
	var baseline=OS.get_environment("REF31")=="1"
	if baseline or g.driver=="GLES2": first=3
	for k in range(first,end):
		folder="before" if baseline else ("gl2" if g.driver=="GLES2" else ["pagi","siang","sore","malam"][k])
		g.open_garage()
		g.hud.show()
		if not baseline: g.set_time(k)
		g.lock_pose=true
		g.refresh(1)
		yield(shot("garage",g.camera.translation,g.camera.translation-g.camera.transform.basis.z,g.camera.fov),"completed")
		g.hud.hide()
		g.lock_pose=false
		g.auto_drive=true
		g.start_race(true)
		for tick in [480,1420]:
			while g.race.ticks<tick: g._physics_process(1.0/60)
			g.lock_pose=true
			g.refresh(1)
			yield(shot("race"+str(tick),g.camera.translation,g.camera.translation-g.camera.transform.basis.z,g.camera.fov),"completed")
			if tick==480:
				yield(shot("pier",Vector3(-5,13,-111),Vector3(-27,2.5,-115),43),"completed")
			else:
				yield(shot("tower",Vector3(-30,14,100),Vector3(5,10,129),37),"completed")
				yield(shot("coast",Vector3(38,28,83),Vector3(1,6,119),46),"completed")
			g.lock_pose=false
	print("SCENERY ERRORS ",errors)
	quit(errors)
