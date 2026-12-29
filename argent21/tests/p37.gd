extends SceneTree
const P=preload("res://velora.gd")
const V=preload("res://vehicle.gd")
var g
var failed=0
func check(c,why):
	if not c:
		if failed<24: print("FAIL ",why)
		failed+=1
func _init(): call_deferred("run")
func tick(n):
	for _i in range(n): g._physics_process(1.0/60)
func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.cfg.adaptive=false
	g.cfg.options.map=1
	g.cfg.path="user://isolated-p37-"+str(OS.get_ticks_usec())+".cfg"
	g.cfg.car=4
	g.open_garage()
	var q=g.race.player.pos
	for _k in range(8): g.command("rotate")
	for _k in range(260):
		var a=g.orb.turn
		g.refresh(1.0/60)
		check(abs(wrapf(g.orb.turn-a,-PI,PI))<.045,"rotation discontinuity")
	check(abs(wrapf(g.orb.turn,-PI,PI))<.001 and q==g.race.player.pos,"turn wrap")
	var u=g.hud
	var p=u.rect_position+Vector2(u.width*.71,290)*u.k
	u.touch(6,p,true)
	u.touch(6,p+Vector2(67,21),true,true)
	u.touch(6,p,false)
	g.refresh(.5)
	check(g.orb.full and abs(g.camera.unproject_position(q+Vector3.UP*.68).x-g.world.size.x*.5)<2,"preview center")
	g.command("quick")
	check(g.state=="garage","hidden buttons")
	g.command("return_view")
	g.refresh(.5)
	var shop=g.shop
	g.cfg.options.traffic=1
	g.cfg.options.assist=2
	g.free=true
	for i in range(7):
		g.cfg.car=i
		g.cfg.options.camera=i%4
		g.cfg.options.manual=i%2
		g.start_race(true)
		var v=g.race.player
		var bay=shop.frame
		v.pos=bay.xform(Vector3(.22,0,11.9))
		v.yaw=P.BAY
		v.suspension(0,0,true)
		v.speed=3.6
		var id=v.get_instance_id()
		g.refresh(1)
		var peak=0.0
		for j in range(820):
			var old=v.pos
			tick(1)
			peak=max(peak,v.pos.distance_to(old))
			var local=bay.xform_inv(v.pos)
			if abs(local.z)<2.92: check(shop.door==1,"door vs shell")
			if j%16==0: g.refresh(.26)
			if shop.editing(): break
		check(shop.editing() and shop.door==0 and peak<.115,"entry")
		if not shop.editing():
			print("STRANDED ",shop.state," ",bay.xform_inv(v.pos)," ",v.speed)
			continue
		g.refresh(.5)
		g.command("wheel")
		g.set_plate("TEST"+str(i))
		var stored=preload("res://profile.gd").new()
		stored.path=g.cfg.path
		check(g.cfg.store(),"kit write")
		stored.load_settings()
		check(stored.kits[i].wheel==1 and stored.kits[i].plate=="TEST"+str(i),"kit persistence")
		g.orb.pitch=.97
		for k in range(24):
			g.orb.yaw=k*TAU/24
			g.refresh(.16)
			var cam=bay.xform_inv(g.camera.translation)
			check(cam.y>1 and cam.y<7 and abs(cam.x)<5.95 and cam.z< -2,"camera clamp")
		g.command("back")
		g.command("back")
		tick(34)
		g._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
		var oldticks=shop.ticks
		tick(10)
		check(g.state=="pause" and oldticks==shop.ticks,"pause freezes")
		g._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
		g.command("back")
		for j in range(540):
			var old=v.pos
			tick(1)
			peak=max(peak,old.distance_to(v.pos))
			if j%20==0: g.refresh(.32)
			if not shop.locked(): break
		check(shop.state=="cooldown" and shop.wait==900 and shop.door==0 and peak<.115,"safe exit")
		check(v.get_instance_id()==id and g.mode==i%4 and g.hud.held.empty(),"same vehicle")
		tick(899)
		check(shop.wait==1 and abs(v.speed)<.001,"no stale throttle")
		tick(3)
		check(not shop.locked() and not shop.armed,"no reentry")
		print("A1 ",i," ",shop.state," step ",peak," pose ",bay.xform_inv(v.pos)," mode ",g.mode," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," mem ",OS.get_static_memory_usage())
		yield(self,"idle_frame")
	g.free=false
	g.start_race(true)
	tick(100)
	check(shop.door==0 and not shop.locked(),"race")
	print("P37 FAILURES ",failed)
	quit(1 if failed else 0)
