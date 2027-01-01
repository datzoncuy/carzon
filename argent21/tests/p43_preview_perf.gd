extends SceneTree
# Same real visible boot and user input, run against exact P42 and P43.
var g
var old=false
var rows=[]
var frame_ms=[]
var last=0
var errors=0
func _init(): call_deferred("run")
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var now=OS.get_ticks_usec()
	if last>0: frame_ms.append((now-last)*.001)
	last=now
func stats():
	var result={"static":Performance.get_monitor(Performance.MEMORY_STATIC),"nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)}
	var out=[]
	if OS.execute("cat",["/proc/%d/status"%OS.get_process_id()],true,out)==0:
		for line in out[0].split("\n"):
			if line.begins_with("VmRSS:") or line.begins_with("VmHWM:"):
				result[line.get_slice(":",0)+"_kib"]=int(line.get_slice(":",1).strip_edges().split(" ")[0])
	return result
func tap(key):
	if not g.hud.zones.has(key):
		errors+=1
		return
	var rect=g.hud.zones[key]
	var p=g.hud.rect_position+(rect.position+rect.size*.5)*g.hud.k
	for down in [true,false]:
		var event=InputEventScreenTouch.new()
		event.index=62
		event.position=p
		event.pressed=down
		g._input(event)
func run():
	old=OS.get_environment("P43_BASELINE")=="1"
	for repeat in range(2):
		var boot_scene=preload("res://boot.tscn").instance()
		var began=OS.get_ticks_usec()
		last=began
		frame_ms=[]
		get_root().add_child(boot_scene)
		var boot=boot_scene.get_node("Overlay/Boot")
		var until=OS.get_ticks_msec()+90000
		while OS.get_ticks_msec()<until:
			yield(frame(),"completed")
			if boot.app and not boot.app.initializing and boot.app.arrival>=1 and not boot.visible: break
		g=boot.app
		if not g or g.initializing or boot.visible:
			print("P43 PERF FAIL boot")
			quit(1)
			return
		rows.append({"boot":repeat,"ms":(OS.get_ticks_usec()-began)*.001,"frame_ms":frame_ms.duplicate(),"logo":boot.logo_summary,"startup":boot.summary,"memory":stats(),"prewarm":null if old else g.get("prewarm_trace")})
		g.cfg.adaptive=false
		g.set_quality(3)
		g.cfg.car=4
		g.cfg.options.weather=0
		g.cfg.options.climate=0
		g.set_time(1)
		g.open_garage()
		g.command("quick")
		yield(frame(),"completed")
		for cycle in range(6):
			var before=g.cfg.options.map
			began=OS.get_ticks_usec()
			last=began
			frame_ms=[]
			tap("map")
			var callback_ms=(OS.get_ticks_usec()-began)*.001
			var had_loader=g.transition_busy
			yield(frame(),"completed")
			until=OS.get_ticks_msec()+60000
			while (g.transition_busy or (not old and g.get("preview_busy"))) and OS.get_ticks_msec()<until:
				yield(frame(),"completed")
				had_loader=had_loader or g.transition_busy
			if g.cfg.options.map!=(before+1)%3 or g.valley.map_id!=g.cfg.options.map: errors+=1
			var row={"repeat":repeat,"cycle":cycle,"map":g.cfg.options.map,"callback_ms":callback_ms,"ready_ms":(OS.get_ticks_usec()-began)*.001,"frame_ms":frame_ms.duplicate(),"fullscreen":had_loader,"memory":stats()}
			if not old and had_loader: errors+=1
			rows.append(row)
			print("P43 PREVIEW PERF ",JSON.print(row))
		g.save()
		g.queue_free()
		boot_scene.queue_free()
		yield(self,"idle_frame")
	var out=File.new()
	if out.open(OS.get_environment("P43_PREVIEW_OUT"),File.WRITE)!=OK:
		quit(1)
		return
	out.store_string(JSON.print({"baseline":old,"rows":rows,"errors":errors},"  "))
	out.close()
	print("P43 PREVIEW PERF FAILURES ",errors)
	quit(1 if errors else 0)
