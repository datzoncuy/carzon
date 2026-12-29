extends SceneTree
# Exercise the real countdown, not start_race(true), which bypasses it.
const DT=1.0/60
var g
var fx
var v
var failures=0

func _init(): call_deferred("run")

func check(ok,label):
	if not ok:
		failures+=1
		if failures<12: print("FAIL ",label)

func tick(n):
	for _i in range(n): g._physics_process(DT)

func capture(label):
	g._process(DT)
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var path=OS.get_environment("P38_VFX_DIR")
	if path!="":
		var img=g.world.get_texture().get_data()
		check(img.save_png(path+"/"+g.driver+"-"+label+".png")==OK,"PNG export")

func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.interpolation=false
	g.cfg.adaptive=false
	g.cfg.options.map=0
	g.cfg.options.traffic=0
	g.cfg.options.control=1
	g.cfg.car=4
	g.command("explore")
	g.command("start")
	fx=g.effects
	v=g.race.player
	var mesh=fx.jets.multimesh
	tick(178)
	g.hud.held[1]="gas"
	g.hud.held[2]="wheel"
	g.wheel_input=.23
	tick(2)
	check(g.state=="play" and fx.is_visible_in_tree() and g.skid.is_visible_in_tree(),"first green")
	check(g.hud.held.size()==2 and is_equal_approx(g.wheel_input,.23),"held through green")
	g.hud.held.erase(2)
	tick(76)
	yield(capture("loaded"),"completed")
	var load_peak=v.burn
	check(v.throttle>0 and load_peak>.7 and mesh.visible_instance_count==2,"gas")
	g.hud.held.clear()
	tick(14)
	yield(capture("lift"),"completed")
	print("LOAD ",load_peak," LIFT ",v.burn," SPEED ",v.speed)
	check(v.burn>.05 and v.burn<load_peak*.65,"coast")
	g.hud.held[3]="brake"
	tick(1)
	yield(capture("brake"),"completed")
	check(v.burn==0 and mesh.visible_instance_count==0,"braking")
	tick(102)
	check(v.speed<0 and v.burn==0,"reverse")
	g.command("restart")
	check(g.state=="count" and not fx.visible and fx.emitted==0,"restart cleared")
	g.cfg.options.control=0
	g.cfg.options.assist=3
	tick(180+100)
	g.hud.held[1]="left"
	g.hud.held[2]="drift"
	tick(30)
	yield(capture("drift"),"completed")
	check(v.throttle==0 and v.burn>.6 and fx.active>0 and g.skid.cursor>0,"auto lever")
	var first=fx.pool[0]
	var old=first.pos
	g.command("pause")
	var age=first.age
	yield(capture("pause"),"completed")
	check(age==first.age and fx.is_visible_in_tree(),"frozen")
	g.command("back")
	for cam in [1,2,3,0]:
		g.command("cam")
		yield(capture("cam"+str(cam)),"completed")
		check(g.mode==cam and fx.visible and mesh.visible_instance_count==2,"camera")
	var car=g.cars[v.variant]
	# Exterior three-quarter view for verifying projection down the outlet axis.
	g.camera.translation=v.pos-v.forward()*4.65+v.forward().cross(Vector3.UP)*4.2+Vector3.UP*1.3
	g.camera.look_at(v.pos-v.forward()*1.5+Vector3.UP*.48,Vector3.UP)
	g.update_dust(0)
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var path=OS.get_environment("P38_VFX_DIR")
	if path!="": check(g.world.get_texture().get_data().save_png(path+"/"+g.driver+"-exterior.png")==OK,"exterior")
	for i in range(2):
		var nozzle=car.outlet(i*2-1)
		var socket=mesh.get_instance_transform(i)
		check(car.body.to_local(socket.origin).distance_to(nozzle)<.006,"anchor")
		check(socket.basis.z.normalized().dot(car.body.global_transform.basis.z.normalized())>.999,"orientation")
	g.set_quality(1)
	g.race.weather.begin(3,0,32)
	yield(capture("rain"),"completed")
	check(mesh==fx.jets.multimesh and fx.active>0 and first.pos.distance_to(old)<1,"reuse")
	g.command("reset")
	check(fx.active==0 and mesh.visible_instance_count==0 and g.skid.cursor==0,"reset")
	v.speed=18
	v.handbrake=true
	v.slide=.7
	v.rear_slip=5
	v.spring[2]+=3
	v.spring[3]+=3
	for _k in range(20): fx.sample(v,0,g.race.weather.values,1)
	check(fx.emitted==0,"no rear contact")
	v.suspension(0,0,true)
	for _k in range(420):
		for j in range(6): fx.sample(v,j,g.race.weather.values,4)
	check(fx.emitted>fx.CAP and fx.pool.size()==fx.CAP and fx.cursor<fx.DRIVER and fx.traffic_cursor>=fx.DRIVER,"bounded")
	print("POOL ",fx.pool.size()," SPAWNS ",fx.emitted," PLAYER ",fx.cursor," AI ",fx.traffic_cursor)
	g.cfg.options.map=1
	g.cfg.options.assist=0
	g.start_race(true)
	var bay=g.shop
	v.pos=bay.frame.xform(Vector3(0,0,4))
	v.yaw=v.Port.BAY
	v.suspension(0,0,true)
	tick(560)
	check(bay.editing() and not fx.visible and v.burn==0,"A1 cold")
	g.command("back")
	tick(480)
	check(not bay.locked() and fx.visible and v.burn==0,"A1 idle")
	g.hud.held[1]="gas"
	tick(14)
	yield(capture("return"),"completed")
	check(v.burn>.2 and mesh.visible_instance_count==2 and fx.is_visible_in_tree(),"A1 return")
	print("P38 FX FAILURES ",failures)
	quit(1 if failures else 0)
