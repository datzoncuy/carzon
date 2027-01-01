extends SceneTree
var checks=0
var failed=0
func _init():call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		failed+=1
		print("P41 CAR FAIL ",label)
func run():
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.hud.animate_tick(.5)
	for dir in [1,-1]:
		for i in range(7):
			var old=g.cfg.car
			var target=posmod(old+dir,7)
			g.command("next_car" if dir==1 else "prev_car")
			check(g.carousel.active and g.cfg.car==old,"original lock")
			for _k in range(25):g.refresh(.05)
			check(g.cfg.car==target and not g.carousel.active,"target and no extra wait")
			g.hud.animate_tick(.06)
			check(g.hud.info_new==target and g.hud.info_old==old,"correct animation endpoints")
			g.hud.animate_tick(.6)
			check(g.hud.info_age==.42 and g.hud.info_number(old,target,1)==target,"exact final index")
	print("P41 CAR CHECKS ",checks," FAILURES ",failed)
	quit(1 if failed else 0)
