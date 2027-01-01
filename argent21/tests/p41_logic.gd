extends SceneTree
const Press=preload("res://action_press.gd")
const Pad=preload("res://touch_layout.gd")
const Profile=preload("res://profile.gd")
const Road=preload("res://vale_route.tres")
var errors=0
var checks=0
class HitMap:
	var zones={"a":Rect2(0,0,15,15),"b":Rect2(20,0,15,15)}
	func hit(key,p):
		return zones[key].has_point(p)
func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("P41 FAIL ",label)
func _init():
	var hit=HitMap.new()
	var a=Press.new()
	var p=Vector2(5,5)
	var q=Vector2(25,5)
	check(a.consume(hit,1,p,true,false,"menu")==[true,""],"down arms only")
	check(a.armed("a"),"held feedback")
	check(a.consume(hit,1,p,true,true,"menu")==[true,""],"hold")
	check(a.consume(hit,1,p,false,false,"menu")==[true,"a"],"release once")
	check(a.consume(hit,1,p,false,false,"menu")==[false,""],"duplicate release")
	a.consume(hit,2,p,true,false,"menu")
	a.consume(hit,2,q,true,true,"menu")
	check(not a.armed("a"),"drag outside cancels")
	check(a.consume(hit,2,p,false,false,"menu")==[true,""],"reentry cancelled")
	a.consume(hit,3,p,true,false,"menu")
	check(a.consume(hit,3,q,false,false,"menu")==[true,""],"other button release")
	a.consume(hit,4,p,true,false,"menu")
	check(a.consume(hit,4,p,false,false,"other")==[true,""],"context change")
	a.consume(hit,5,p,true,false,"menu")
	a.consume(hit,6,p,true,false,"menu")
	check(a.consume(hit,6,p,false,false,"menu")==[true,""],"duplicate finger")
	a.clear()
	check(not a.armed("a"),"focus cancel")
	hit.zones.erase("a")
	check(a.consume(hit,1,p,true,false,"menu")==[false,""],"disabled")
	var pad=Pad.new()
	var legacy={"gas":Vector3(.8,.7,1.2)}
	pad.committed=legacy.duplicate(true)
	pad.draft=legacy.duplicate(true)
	check(not pad.dirty() and pad.opacity("gas",legacy)==1.0,"legacy opacity")
	pad.selected="gas"
	pad.set_opacity(36)
	check(pad.dirty() and is_equal_approx(pad.opacity("gas",pad.draft),.36) and pad.draft.gas==legacy.gas,"per-control opacity and legacy position")
	check(pad.opacity("brake",pad.draft)==1.0,"untouched control")
	pad.set_opacity(100)
	check(not pad.dirty(),"revert clears dirty")
	pad.set_opacity(1)
	check(is_equal_approx(pad.opacity("gas",pad.draft),.15),"clamp opacity")
	var cfg=Profile.new()
	cfg.path="user://p41-isolated-"+str(OS.get_ticks_usec())+".cfg"
	cfg.touch_layouts["0-0-0"]=pad.draft.duplicate(true)
	cfg.car=4
	cfg.kits[4]={"paint":9}
	check(cfg.store(),"atomic save")
	var restored=Profile.new()
	restored.path=cfg.path
	restored.load_settings()
	check(pad.same(restored.touch_layouts,cfg.touch_layouts) and restored.car==4,"restore opacity and car")
	check(Road.SECTORS==16 and Road.length>5400 and Road.length<5420,"unchanged route")
	var base=Road.pts[256]
	var stream=Road.normal(256*TAU/Road.N)
	var across=stream.cross(Vector3.UP)
	for side in [-1,1]:
		var point=base+across*side*9
		print("P41 BRIDGE return top ",base.y," road ",Road.floor_at(point)," delta ",base.y-Road.floor_at(point))
	for point in [Vector3(-329,0,-168),Vector3(-314,0,-190),Vector3(-302,0,-206),Vector3(-291,0,-214),Vector3(-341,0,-181)]:
		print("P41 PASTURE candidate ",point," lateral ",Road.lateral(point)," station ",Road.angle(point)*Road.N/TAU)
	print("P41 LOGIC CHECKS ",checks," FAILURES ",errors)
	quit(errors)
