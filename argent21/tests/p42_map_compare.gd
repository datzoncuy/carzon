extends SceneTree
func _init():call_deferred("run")
func run():
	var old=OS.get_environment("P42_BASELINE")=="1"
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.cfg.adaptive=false
	g.cfg.options.map=0
	g.cfg.options.weather=0
	g.cfg.options.climate=0
	g.cfg.car=4
	g.set_time(1)
	g.set_quality(3)
	g.open_garage()
	g.testing=false
	g.command("quick")
	var rows=[]
	for cycle in range(6):
		var begin=OS.get_ticks_usec()
		g.command("map")
		var frames=[]
		var last=begin
		var timeout=OS.get_ticks_msec()+60000
		while true:
			yield(self,"idle_frame")
			yield(VisualServer,"frame_post_draw")
			var now=OS.get_ticks_usec()
			frames.append((now-last)*.001)
			last=now
			if old or not g.get("transition_busy"):break
			if OS.get_ticks_msec()>=timeout:break
		var row={"map":g.cfg.options.map,"cycle":cycle,"duration_ms":(last-begin)*.001,"frame_ms":frames,"memory_static":Performance.get_monitor(Performance.MEMORY_STATIC),"nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)}
		rows.append(row)
		print("P42 MAP ",old," ",row.map," ",row.duration_ms," max=",frames.max()," node=",row.nodes)
	var f=File.new()
	f.open(OS.get_environment("P42_MAP_OUT"),File.WRITE)
	f.store_string(JSON.print(rows,"  "))
	f.close()
	quit(0 if rows.size()==6 else 1)
