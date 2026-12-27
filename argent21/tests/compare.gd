extends SceneTree
# Image checks are deterministic in pose only. They do not measure phone FPS.
var app
var first
var failed=false
func _init():
	call_deferred("run")

func run():
	app=preload("res://main.tscn").instance()
	app.testing=true
	# Avoid the desktop window manager's physical size cap.
	var canvas=Viewport.new()
	canvas.size=Vector2(2400,1080)
	canvas.render_target_update_mode=Viewport.UPDATE_ALWAYS
	get_root().add_child(canvas)
	canvas.add_child(app)
	app.set_physics_process(false)
	app.set_process(false)
	app.cfg.adaptive=false
	app.auto_drive=true
	for i in range(5):
		app.set_quality(i)
		app.start_race(true)
		for j in range(150): app._physics_process(1.0/60.0)
		app.lock_pose=true
		app.refresh(1.0)
		app.hud.update()
		if i==0: first=app.camera.transform
		if first!=app.camera.transform or app.race.ticks!=150: failed=true
		for j in range(3): yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
		var img=canvas.get_texture().get_data()
		if img.get_size()!=canvas.size or app.screen!=canvas.size: failed=true
		img.flip_y()
		var file="res://../build/p21/r04/desktop-wide-"+app.driver+"-"+str(i)+".png"
		if not File.new().file_exists(file) and img.save_png(file)!=OK: failed=true
		print("FIXED ",app.driver," ",i," ",app.world.size," ",app.camera.translation," ",app.camera.fov)
		app.lock_pose=false
	print("POSE FAILED ",failed)
	quit(1 if failed else 0)
