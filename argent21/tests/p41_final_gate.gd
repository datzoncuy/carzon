extends SceneTree
# Headless-compatible state checks and real renderer evidence when run with X11.
# Can run external to actual exported feature packs using --main-pack.
const R=preload("res://vale_route.tres")
var g
var out
var fail=0
var count=0
var player=false
func _init():call_deferred("run")
func check(ok,label):
	count+=1
	if not ok:
		fail+=1
		print("P41 FINAL FAIL ",label)
func frames(n=2):
	for _i in range(n):
		g.hud.update()
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
func snap(name,clean=false):
	yield(frames(), "completed")
	var img=(g.world if clean else get_root()).get_texture().get_data()
	check(img!=null and not img.is_empty(),"image "+name)
	if img and not img.is_empty():
		if not clean: img.flip_y()
		img.convert(Image.FORMAT_RGB8)
		check(img.save_png(out+"/"+name+".png")==OK,"write "+name)
func point(key):
	var r=g.hud.zones.get(key,Rect2())
	return g.hud.rect_position+(r.position+r.size*.5)*g.hud.k
func tap(key,id=7):
	var p=point(key)
	g.hud.touch(id,p,true)
	g.hud.touch(id,p,false)
func advance_ui():
	for _i in range(8):g.hud.animate_tick(.05)
func run():
	out=OS.get_environment("P41_GATE_OUT")
	Directory.new().make_dir_recursive(out)
	player=OS.has_feature("player_edition")
	var developer=OS.has_feature("developer_edition")
	check(player!=developer,"exact edition flag")
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.cfg.adaptive=false
	g.cfg.options.map=2
	g.cfg.options.weather=0
	g.set_time(1)
	g.set_quality(3)
	g.open_garage()
	advance_ui()
	yield(snap("garage"),"completed")
	check(g.hud.zones.has("studio")==developer,"studio button availability")
	if player:
		g.command("studio")
		check(g.state=="garage","player hard gate")
	var opt=point("options")
	g.hud.touch(99,opt,true)
	yield(create_timer(2.2),"timeout")
	check(g.state=="garage" and g.hud.actions.armed("options"),"2.2 seconds hold no action")
	yield(snap("hold-2s"),"completed")
	g.hud.touch(99,opt,false)
	check(g.state=="options","release once")
	for t in range(3):
		g.hud.settings_tab=t
		advance_ui()
		yield(snap("settings-"+str(t)),"completed")
	g.command("controller")
	yield(snap("controller"),"completed")
	g.hud.pad.set_opacity(47)
	g.hud.pad.request_exit(g.hud)
	yield(create_timer(.22),"timeout")
	yield(snap("controller-dirty"),"completed")
	g.hud.pad.handle_action(g.hud,"discard")
	g.hud.pad.tick(g.hud,.18)
	check(not g.hud.pad.editing,"discard modal")
	g.open_garage()
	advance_ui()
	yield(frames(),"completed")
	opt=point("options")
	g.hud.touch(98,opt,true)
	g._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	g._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
	g.hud.touch(98,opt,false)
	check(g.state=="garage" and not g.hud.actions.armed("options"),"focus cancels armed action")
	# Actual full car carousel sequence; 2 intermediate frames and final
	# display per direction, with exact data endpoint checks for every car.
	g.hud.animate_tick(.5)
	for dir in [1,-1]:
		for j in range(7):
			var old=g.cfg.car
			var target=posmod(old+dir,7)
			g.command("next_car" if dir==1 else "prev_car")
			for _i in range(25):g.refresh(.05)
			check(g.cfg.car==target and not g.carousel.active,"car selection exact")
			g.hud.animate_tick(.06)
			check(g.hud.info_new==target and g.hud.info_old==old,"car info endpoints")
			if j==0: yield(snap("car-motion-"+str(dir)+"-early"),"completed")
			g.hud.animate_tick(.16)
			if j==0: yield(snap("car-motion-"+str(dir)+"-mid"),"completed")
			g.hud.animate_tick(.6)
			yield(snap("car-"+str(dir)+"-"+str(target)),"completed")
	g.command("custom")
	advance_ui()
	yield(snap("custom"),"completed")
	g.hud.select_item("wheel")
	advance_ui()
	yield(snap("custom-wheel"),"completed")
	g.open_garage()
	for mode in ["quick","explore"]:
		g.command(mode)
		advance_ui()
		yield(snap("setup-"+mode),"completed")
		g.open_garage()
	g.command("lab")
	advance_ui()
	yield(snap("performance-lab"),"completed")
	g.lab.command("exit")
	g.open_garage()
	var oldcar=g.cfg.car
	var oldmap=g.cfg.options.map
	g.command("photo")
	for _i in range(10):g.refresh(.05)
	g.photo.action(g,"wide")
	g.photo.action(g,"pan")
	g.photo.action(g,"expose")
	yield(frames(4),"completed")
	check(g.photo.picture!=null and not g.photo.picture.is_empty(),"photo image produced")
	if g.photo.picture:
		check(g.photo.store(out+"/photo-clean.png"),"photo clean PNG stored")
		var before=g.photo.picture
		g.photo.action(g,"expose")
		check(g.photo.picture==before,"duplicate capture suppressed")
	yield(snap("photo-preview"),"completed")
	g.command("back")
	for _i in range(10):g.refresh(.05)
	check(g.state=="garage" and g.cfg.car==oldcar and g.cfg.options.map==oldmap,"photo return state")
	g.cfg.options.racers=6
	g.free=false
	g.start_race(true)
	yield(snap("drive"),"completed")
	g.command("pause")
	var ticks=g.race.ticks
	advance_ui()
	yield(snap("pause"),"completed")
	for _i in range(30):g._physics_process(1.0/60)
	check(g.race.ticks==ticks,"pause animation preserves race pause")
	g.command("back")
	check(g.state=="play","resume")
	# Nearby playable road perspective of the three reported village/hill views.
	var shots={"VV01":Vector3(70,0,338),"VV04":Vector3(-715,0,-36),"VV06":Vector3(-531,0,266)}
	for key in shots:
		var t=R.angle(shots[key])
		g.race.player.reset(t)
		g.race.player.lane=1.6
		g.race.player.pos=R.at(t,1.6)
		g.mode=0
		g.refresh(1.0)
		yield(snap("road-"+key,true),"completed")
	g.open_garage()
	if developer:
		g.command("studio")
		yield(snap("studio"),"completed")
		g.studio.map_id=2
		g.studio.quality=3
		g.studio.hour=1
		g.studio.weather_id=0
		g.studio.command("ds_enter")
		yield(snap("inspector"),"completed")
		g.studio.command("ds_report")
		yield(snap("report-editor"),"completed")
		g.studio.command("ds_cancel")
		g.studio.command("ds_gallery")
		yield(snap("report-gallery"),"completed")
		g.studio.gallery=false
		var herd=g.valley.vale.herd
		check(herd.animals.size()==5,"pasture cattle population")
		if herd.animals.size():
			var cow=herd.animals[0][0]
			var eye=cow.translation+Vector3(4,2.1,4)
			g.studio.body.translation=eye
			g.camera.translation=eye
			g.camera.look_at(cow.translation+Vector3.UP*.7,Vector3.UP)
			g.camera.fov=48
			g.world.size=Vector2(960,432)
			var first=cow.translation
			var head=herd.animals[0][2].rotation.x
			for k in range(30):
				# Real herd animation advances through its 24 sec grazing cycle,
				# sampled at fixed phases for a short time-compressed evidence clip.
				herd.base_phase=k*.32
				herd.accumulated=.10
				herd.last_time=OS.get_ticks_msec()
				herd.tick(eye,3)
				yield(snap("cow-"+("%03d"%k),true),"completed")
				check(abs(cow.translation.y-herd.height(cow.translation))<.1 and abs(R.lateral(cow.translation))>13,"cow ground and verge")
			check(first.distance_to(cow.translation)>.1 or abs(head-herd.animals[0][2].rotation.x)>.1,"animation changes actual pose")
			herd.accumulated=.10
			herd.tick(cow.translation+Vector3(1000,0,1000),0)
			check(not cow.visible,"far LOD cull")
		g.studio.leave()
	print("P41 FINAL CHECKS ",count," FAILURES ",fail," edition ",("PLAYER" if player else "DEVELOPER")," renderer ",g.driver)
	quit(1 if fail else 0)
