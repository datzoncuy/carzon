extends SceneTree
var g
var out
var failed=0
func _init():call_deferred("run")
func check(ok,label):
	if not ok:
		failed+=1
		print("P41 UI FAIL ",label)
func frame():
	g.hud.update()
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
func capture(name):
	yield(frame(),"completed")
	var img=get_root().get_texture().get_data()
	check(img!=null and not img.is_empty(),"viewport "+name)
	if img and not img.is_empty():
		img.flip_y()
		img.convert(Image.FORMAT_RGB8)
		check(img.save_png(out+"/"+name+".png")==OK,"save "+name)
func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	out=ProjectSettings.globalize_path("res://../build/p41-evidence/ui-"+g.driver)
	Directory.new().make_dir_recursive(out)
	g.command("studio")
	g.studio.map_id=2
	yield(capture("studio-rest"),"completed")
	var rect=g.hud.zones.get("ds_map",Rect2())
	var p=rect.position+rect.size*.5
	g.studio.touch(7,p,true)
	g.hud.animate_tick(.15)
	yield(capture("studio-held"),"completed")
	check(g.studio.map_id==2,"press no map change")
	g.studio.touch(7,p+Vector2(0,180),true,true)
	g.studio.touch(7,p,false)
	check(g.studio.map_id==2,"drag cancel")
	g.studio.touch(8,p,true)
	g.studio.touch(8,p,false)
	check(g.studio.map_id==0,"release exactly once")
	g.studio.leave()
	g.command("options")
	g.command("controller")
	yield(capture("opacity-default"),"completed")
	g.hud.pad.set_opacity(40)
	g.hud.pad.request_exit(g.hud)
	yield(create_timer(.20),"timeout")
	yield(capture("modal-open"),"completed")
	g.hud.pad.handle_action(g.hud,"continue_edit")
	g.hud.pad.tick(g.hud,.09)
	yield(capture("modal-closing"),"completed")
	g.hud.pad.tick(g.hud,.09)
	check(g.hud.pad.editing and not g.hud.pad.modal and g.hud.pad.dirty(),"continue preserves draft")
	yield(capture("opacity-preview"),"completed")
	g.hud.pad.request_exit(g.hud)
	g.hud.pad.handle_action(g.hud,"save_exit")
	g.hud.pad.tick(g.hud,.18)
	check(not g.hud.pad.editing,"save exit")
	g.open_garage()
	g.command("photo")
	for i in range(8):g.refresh(.05)
	yield(capture("photo-common"),"completed")
	g.command("back")
	for i in range(8):g.refresh(.05)
	g.open_garage()
	yield(frame(),"completed")
	var q=g.hud.rect_position+Vector2(g.hud.width*.72,290)*g.hud.k
	g.hud.touch(9,q,true)
	g.hud.touch(9,q+Vector2(80,15),true,true)
	check(g.state=="photo","drag photo")
	for i in range(8):g.refresh(.05)
	yield(capture("photo-drag"),"completed")
	g.command("back")
	print("P41 UI FAILURES ",failed)
	quit(1 if failed else 0)
