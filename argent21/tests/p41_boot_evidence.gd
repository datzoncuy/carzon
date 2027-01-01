extends SceneTree
var errors=0
func _init(): call_deferred("run")
func run():
	var root=preload("res://boot.tscn").instance()
	get_root().add_child(root)
	var boot=root.get_node("Overlay/Boot")
	var out=ProjectSettings.globalize_path("res://../build/p41-evidence/boot")
	Directory.new().make_dir_recursive(out)
	var start=OS.get_ticks_msec()
	var next=0
	var frames=0
	while OS.get_ticks_msec()-start<45000:
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
		var dt=OS.get_ticks_msec()-start
		if dt>=next:
			var img=get_root().get_texture().get_data()
			if img and not img.is_empty():
				img.flip_y()
				img.resize(960,432,Image.INTERPOLATE_BILINEAR)
				img.convert(Image.FORMAT_RGB8)
				if img.save_png(out+"/%03d.png"%frames)!=OK: errors+=1
				frames+=1
			next=dt+83
		if boot.app and not boot.app.initializing and boot.app.arrival>=1.0 and boot.done:
			print("P41 BOOT READY actual ms=",dt," media=",boot.deck.size()," frames=",frames)
			if boot.deck.size()!=7 or frames<3: errors+=1
			print("P41 BOOT FAILURES ",errors)
			quit(1 if errors else 0)
			return
	print("P41 BOOT FAILURES 1 timeout")
	quit(1)
