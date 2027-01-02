extends SceneTree
# Actual Player Performance Lab quick run, no synthetic samples, unchanged MAX.
var g
var problems=0
var checks=0
func _init(): call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		problems+=1
		print("P45 LAB FAIL ",label)
func draw_frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
func shot(dir,name):
	yield(draw_frame(),"completed")
	var img=get_root().get_texture().get_data()
	check(img!=null and not img.is_empty(),name+" actual screenshot")
	if img!=null and not img.is_empty():
		img.flip_y()
		check(img.save_png(dir+"/"+name+".png")==OK,name+" PNG")
func run():
	var out=OS.get_environment("P45_LAB_OUT")
	Directory.new().make_dir_recursive(out)
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	var saved=[g.cfg.car,g.cfg.quality,g.cfg.adaptive,g.cfg.daytime,g.cfg.options.duplicate()]
	g.command("lab")
	var l=g.lab
	l.selection=0
	l.choice=0
	l.tier=5
	l.car=4
	l.daytime=3
	l.settings.map=1
	l.settings.weather=0
	l.settings.climate=0
	l.settings.fps=4
	l.duration_index=0
	yield(shot(out,"menu"),"completed")
	l.command("run")
	check(g.qa=="lab" and not g.cfg.adaptive and g.cfg.quality==5 and Engine.target_fps==120,"actual MAX fixed, 120 requested")
	var expected=g.world.size
	var deadline=OS.get_ticks_msec()+85000
	var captured=false
	while g.qa=="lab" and OS.get_ticks_msec()<deadline:
		yield(self,"idle_frame")
		if l.elapsed>7 and not captured:
			yield(shot(out,"running"),"completed")
			captured=true
	check(g.qa!="lab" and l.report.status=="COMPLETE" and l.report.rows.size()==1,"actual completion")
	if l.report.rows.size()!=1:
		print("P45 LAB CHECKS ",checks," FAILURES ",problems)
		quit(1)
		return
	var row=l.report.rows[0]
	check(row.has("frame_intervals_us") and row.frame_intervals_us.size()==row.n,"one raw interval per actual sample")
	check(row.has("render_trace") and row.render_trace.size()>10,"real clock monitor windows")
	check(row.physics_steps.size()==row.n and row.post_draw_offset_us.size()==row.n,"aligned timing columns")
	check(row.first_process_us-row.started_us>=5000000 and row.trace_collect_us>=0,"clock origin and overhead")
	check(not VisualServer.is_connected("frame_post_draw",l,"trace_post_draw"),"no residual signal")
	for i in range(row.n):
		var offset=row.post_draw_offset_us[i]
		check(row.physics_steps[i]>=0 and (offset==null or (offset>=0 and offset<row.frame_intervals_us[i])),"draw offset inside interval")
	var elapsed_us=0
	var stalls=0
	for n in row.get("frame_intervals_us",[]):
		check(n>0,"positive monotonic interval")
		elapsed_us+=n
		if n>50000: stalls+=1
	check(abs(elapsed_us*.000001-row.seconds)<.0001,"raw interval sum matches seconds")
	check(stalls==row.stalls,"raw stall count")
	check(abs(row.n/row.seconds-row.fps)<.001,"actual FPS computed, independent of cap")
	var fixed=true
	for sample in row.get("render_trace",[]):
		fixed=fixed and sample.world==[int(expected.x),int(expected.y)]
	check(fixed and row.adaptive_changes==0,"fixed qualified target")
	check(row.gpu_ms==null and row.presentation_ms==null,"unavailable GPU and display presentation honest")
	check(g.cfg.car==saved[0] and g.cfg.quality==saved[1] and g.cfg.adaptive==saved[2] and g.cfg.daytime==saved[3] and str(g.cfg.options)==str(saved[4]),"settings restored")
	var s=l.store
	s.load_history()
	check(not s.history.empty() and s.history[0].status=="COMPLETE","private history reload")
	if not s.history.empty():
		var path=s.export_report(s.history[0],"json")
		var f=File.new()
		check(f.open(path,File.READ)==OK,"JSON export exists")
		var data=JSON.parse(f.get_as_text())
		f.close()
		check(data.error==OK and data.result.rows[0].frame_intervals_us.size()==row.n,"JSON trace readback")
		check(Directory.new().copy(path,out+"/actual-lab-report.json")==OK,"archive exported report")
	yield(shot(out,"result"),"completed")
	print("P45 LAB CHECKS ",checks," FAILURES ",problems)
	quit(1 if problems else 0)
