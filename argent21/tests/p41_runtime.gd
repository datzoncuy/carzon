extends SceneTree
var g
var failures=0
var checks=0
func _init(): call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		print("P41 RUNTIME FAIL ",label)
func frame():
	g.hud.update()
	yield(self,"idle_frame")
	yield(self,"idle_frame")
func point(key):
	if not g.hud.zones.has(key):
		check(false,"missing "+key)
		return Vector2.ZERO
	var r=g.hud.zones[key]
	return g.hud.rect_position+(r.position+r.size*.5)*g.hud.k
func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	yield(frame(),"completed")
	var h=g.hud
	var pos=point("options")
	h.touch(11,pos,true)
	check(g.state=="garage","menu down remains garage")
	h.touch(11,pos,true,true)
	check(g.state=="garage","menu hold remains garage")
	h.touch(11,Vector2.ZERO,true,true)
	h.touch(11,pos,false)
	check(g.state=="garage","outside and reentry cancels")
	h.touch(12,pos,true)
	h.touch(12,pos,false)
	check(g.state=="options","inside release routes")
	yield(frame(),"completed")
	g.command("controller")
	yield(frame(),"completed")
	var pad=h.pad
	var old=pad.draft.duplicate(true)
	pad.selected="gas"
	pad.set_opacity(40)
	check(pad.dirty(),"opacity dirty")
	pad.request_exit(h)
	check(pad.modal,"dirty exit modal")
	pad.handle_action(h,"continue_edit")
	pad.tick(h,.18)
	check(pad.editing and not pad.modal and pad.dirty(),"continue exact draft")
	pad.request_exit(h)
	pad.handle_action(h,"discard")
	pad.tick(h,.18)
	check(not pad.editing and pad.same(g.cfg.touch_layouts.get("0-0-0",{}),old),"discard preserves committed")
	g.command("controller")
	pad.set_opacity(55)
	pad.request_exit(h)
	pad.handle_action(h,"save_exit")
	pad.tick(h,.18)
	check(not pad.editing and abs(pad.opacity("gas",g.cfg.touch_layouts.get("0-0-0",{}))-.55)<.001,"save exit")
	g.open_garage()
	yield(frame(),"completed")
	g.command("photo")
	check(g.state=="photo","photo icon path")
	for i in range(12):g.refresh(.04)
	g.command("back")
	for i in range(12):g.refresh(.04)
	yield(frame(),"completed")
	var view=h.rect_position+Vector2(h.width*.70,290)*h.k
	h.touch(31,view,true)
	h.touch(31,view+Vector2(65,20),true,true)
	check(g.state=="photo" and g.photo.finger==31,"drag same photo state")
	g.photo.touch(h,31,Vector2.ZERO,false,false)
	g.command("back")
	check(g.state=="garage","return garage")
	g.command("custom")
	yield(frame(),"completed")
	var rim=g.cfg.kits[g.cfg.car].get("wheel",0)
	var wheel_point=point("wheel")
	h.touch(71,wheel_point,true)
	check(h.category!="wheel" and g.cfg.kits[g.cfg.car].get("wheel",0)==rim,"menu wheel arms only")
	h.touch(71,wheel_point,false)
	check(h.category=="wheel" and g.cfg.kits[g.cfg.car].get("wheel",0)==rim,"menu wheel category not driving wheel")
	g.cfg.options.map=2
	g.open_garage()
	var herd=g.valley.vale.herd
	check(herd.animals.size()>=3,"cattle imported and placed")
	for a in herd.animals:
		check(a[2]!=null and a[3]!=null and a[4].size()==4 and a[4][0]!=null,"animated rig")
		check(abs(a[0].translation.y-herd.height(a[0].translation))<.1,"terrain align")
		check(abs(g.R.lateral(a[0].translation))>16,"away from road")
	g.cfg.options.racers=6
	g.start_race(true)
	check(g.race.count==6,"six cars")
	g.refresh(.1)
	yield(frame(),"completed")
	h.touch(91,point("gas"),true)
	h.touch(92,point("left"),true)
	check(h.axes().x==1 and h.axes().z==1,"continuous gas steer")
	h.touch(91,Vector2.ZERO,false)
	h.touch(92,Vector2.ZERO,false)
	check(h.axes()==Vector3.ZERO,"continuous releases")
	print("P41 RUNTIME CHECKS ",checks," FAILURES ",failures)
	quit(1 if failures else 0)
