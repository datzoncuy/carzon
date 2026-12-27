extends SceneTree
func _init():
	var im=Image.new()
	print("PNG buffer ",im.has_method("save_png_to_buffer")," png ",im.has_method("save_png"))
	for p in get_root().get_property_list():
		if "fxaa" in p.name: print(p.name)
	quit()
