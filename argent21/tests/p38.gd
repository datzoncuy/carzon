extends SceneTree
# Exercise the real entry gate with pedal inputs, without resetting position
# between visits. The saved profile is isolated from the user's cars.
var g
var failed=0
var visits=0
func check(ok,msg):
	if not ok:
		if failed<15: print("FAIL ",msg)
		failed+=1

func _init(): call_deferred("run")
func step(): g._physics_process(1.0/60)
func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.cfg.options.map=1
	g.cfg.adaptive=false
	g.cfg.options.traffic=0
	g.cfg.path="user://bay38-"+str(OS.get_ticks_usec())+".cfg"
	g.free=true
	var s=g.shop
	for m in [4,6,0,1,2,3,5]:
		g.cfg.car=m
		g.cfg.options.assist=m%4
		g.cfg.options.camera=m%4
		g.start_race(true)
		var car=g.race.player
		var id=car.get_instance_id()
		car.pos=s.frame.xform(Vector3(0,0,8))
		car.speed=0
		car.yaw=s.P.BAY
		car.suspension(0,0,true)
		g.refresh(1)
		var n=10 if m in [4,6] else 2
		for cycle in range(n):
			var first=-1
			var capture=-1
			var hands=false
			for i in range(750):
				if s.locked(): hands=true
				if not hands and car.speed<3.75: g.hud.held[8]="gas"
				else: g.hud.held.erase(8)
				step()
				if first<0 and s.door>0: first=i
				if capture<0 and s.state=="capture": capture=i
				if abs(s.frame.xform_inv(car.pos).z)<3: check(s.door==1,"aperture")
				if s.editing():break
			check(first>=0 and first<24 and s.editing() and capture>first and s.door==0,"entry "+str([m,cycle,first,capture,s.state,s.frame.xform_inv(car.pos),car.speed]))
			if not s.editing():break
			g.hud.held.clear()
			if cycle==0:
				g.command("wheel")
				check(g.cfg.store(),"write kit")
			var stored=preload("res://profile.gd").new()
			stored.path=g.cfg.path
			stored.load_settings()
			check(stored.kits[m].get("wheel",0)==g.cfg.kits[m].get("wheel",-1),"saved wheel")
			g.command("back")
			g.command("back")
			for i in range(500):
				step()
				if not s.locked():break
			check(s.state=="outside" and s.door==0 and s.inhibit and g.mode==m%4 and id==car.get_instance_id(),"handoff")
			check(s.frame.xform_inv(car.pos).z>s.CLEARED,"outside")
			check(g.hud.held.empty() and car.hits==0,"held pedal or collision")
			visits+=1
			print("VISIT ",m," ",cycle," open ",first," capture ",capture," handoff ",s.state)
		for i in range(40):step()
		check(s.state=="outside" and abs(car.speed)<.01,"uncommanded motion")
		g.hud.held[8]="brake"
		for i in range(56):step()
		check(car.speed<0 and s.door==0 and not s.locked(),"reverse interlock")
		g.hud.held.clear()
		yield(self,"idle_frame")
	check(visits==30,"repeat count")
	print("P38 FAILURES ",failed)
	quit(1 if failed else 0)
