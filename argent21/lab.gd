extends Reference
const UI=preload("res://lab_ui.gd")
const MODES=["Quick Benchmark","Graphics Comparison","Stress Test","Endurance Test","Physics & Gameplay","Visual Inspection"]
const TIMES=[[20,40,60],[30,60,90],[60,120,180],[300,600,1200,1800],[60,90,120],[15,30,60]]
const NA="unavailable"
var g
var store=preload("res://lab_store.gd").new()
var bridge
var selection=0
var duration_index=0
var car=0
var tier=2
var page=-1
var report={}
var row={}
var next_sensor=0
var next_save=0
var next_memory=0
var last_n=0
var last_us=0
var last_ai=0
var elapsed=0.0
var note=""
var ready=false
var total=1
var seconds=0
var preview=false
const CHECKS=["STANDAR","ADAPTIF","AA MATI","FXAA","PSS MIN","MANUAL","MANUAL ADAPTIF"]
var choice=0
var manual=false
var previous_frame=0
var sampled=false
var persisted=false

func resized():
	if row.render==str(g.world.size): return
	row.adaptive_changes+=1
	row.render=str(g.world.size)
	row.scale=g.world.size.y/g.screen.y
	row.min_scale=min(row.min_scale,row.scale)
	row.resolution_log.append([stepify(elapsed,.01),row.render])

func log_job(name,start):
	# Wall cost on the game thread. Do not subtract this from benchmark time.
	var ms=(OS.get_ticks_usec()-start)/1000.0
	row[name+"_ms"]+=ms
	row[name+"_max_ms"]=max(row[name+"_max_ms"],ms)
	if g.metrics.previous>0:
		if name=="sensor": sampled=true
		if name=="store": persisted=true


func open():
	if not ready:
		if Engine.has_singleton("CarzonLab"): bridge=Engine.get_singleton("CarzonLab")
		if g.testing: store.prefix="user://test-history-"
		store.load_history()
		ready=true
	tier=g.cfg.quality
	car=g.cfg.car
	page=-1
	note=""
	g.change("lab")

func command(key):
	if g.qa=="lab":
		if key=="stop" or key=="pause": finish("STOPPED")
		elif manual and key=="cam": g.mode=1-g.mode
		elif manual and key=="reset":
			g.race.restore(0)
			row.resets+=1
			g.refresh(1.0)
		return
	note=""
	match key:
		"exit":
			if page>=0: page=-1
			else: g.open_garage()
		"history":
			if not store.history.empty(): page=(page+1)%store.history.size()
			else: note="Belum ada laporan"
		"car": car=(car+1)%g.cars.size()
		"check":
			choice=(choice+1)%CHECKS.size()
			if choice==3 and g.driver!="GLES3": choice=4
		"tier": tier=(tier+1)%5
		"time": duration_index=(duration_index+1)%TIMES[selection].size()
		"run": start()
		"copy","share":
			var d=store.history[page]
			if key=="share" and bridge: bridge.shareText(store.summary(d)+"\n"+JSON.print(d))
			else:
				OS.clipboard=store.summary(d) if key=="copy" else store.summary(d)+"\n"+JSON.print(d)
				note="Laporan disalin"
		"txt","csv","json","png":
			var path=store.export_report(store.history[page],key)
			if path=="": note="Berkas tidak tersedia"
			elif bridge: bridge.saveFile(ProjectSettings.globalize_path(path))
			else: note="Disimpan di user://"
		_:
			if key.begins_with("mode"):
				selection=int(key.substr(4))
				choice=0
				duration_index=0
	g.hud.zones.clear()
	g.hud.update()

func start():
	seconds=TIMES[selection][duration_index]
	total=5 if selection==1 else 1
	g.queue=[0,1,2,3,4] if total==5 else [tier]
	g.saved=[g.cfg.quality,g.cfg.car,g.cfg.adaptive]
	if selection!=0: choice=0
	manual=choice in [5,6]
	g.cfg.adaptive=choice in [1,6]
	g.cfg.car=car
	g.auto_drive=not manual
	g.qa="lab"
	report={"id":"%d-%d"%[OS.get_unix_time(),store.generation+1],"version":"0.4.0-p30 (8)",
		"os":OS.get_name(),"api":bridge.sdk() if bridge else NA,"engine":Engine.get_version_info().string,
		"gpu":VisualServer.get_video_adapter_name(),"muted":g.cfg.muted,"adaptive":g.cfg.adaptive,"manual":manual,"diagnostic":CHECKS[choice],"cores":OS.get_processor_count(),"screen":str(g.screen),"renderer":g.driver,
		"car":g.hud.MODELS[car],"scenario":MODES[selection],"requested_s":seconds,"warmup_s":5,
		"route":"Lake Argent / 60 Hz / "+("manual" if manual else "test_inputs v1"),"status":"PARTIAL","rows":[],"partial":{},
		"method":"Monotonic process intervals. FPS=n/s, min/max reciprocal extrema, nearest rank p95/p99, low1 reciprocal mean slowest ceil(1%). Stalls >50ms. See adaptive and resolution_log. Manual input does not measure physical touch latency. Battery is not CPU/GPU. PSS KiB separate from engine bytes. Includes sampling overhead.",
		"advice":"Belum ada hasil valid","screenshot":false}
	if not store.add(report):
		finish("STORAGE ERROR")
		return
	begin_row()

func begin_row():
	g.mode=0
	g.metrics.duration=seconds*1000000
	g.next_test()
	g.shot=selection!=5
	if selection==2: Engine.target_fps=120
	if choice in [2,3]:
		g.world.msaa=Viewport.MSAA_DISABLED
		g.world.fxaa=choice==3
	previous_frame=0
	sampled=false
	persisted=false
	var size=g.world.size
	row={"profile":g.hud.LEVELS[g.cfg.quality],"render":str(size),"scale":size.y/g.screen.y,
		"cap":Engine.target_fps,"fxaa":g.world.fxaa,"msaa":g.world.msaa,"adaptive_changes":0,
		"min_scale":size.y/g.screen.y,"resolution_log":[[0,str(size)]],
		"sensor_ms":0.0,"sensor_max_ms":0.0,"store_ms":0.0,"store_max_ms":0.0,
		"post_sensor_stalls":0,"post_store_stalls":0,
		"resets":0,"sensors":[],"physics":{},"thermal_max":NA,"battery_max_c":NA,
		"engine_peak_bytes":NA,"pss_peak_kib":NA,"n":0,"seconds":0.0,"ai_gates":0}
	report.partial=row
	last_ai=0
	next_memory=0
	last_n=0
	last_us=0
	elapsed=0
	next_sensor=0
	next_save=15000000
	if selection==4: row.physics=probe()
	store.persist()

# Independent fixture using the shipping vehicle and race classes before timing.
func probe():
	var r=preload("res://race.gd").new()
	r.begin(car)
	var v=r.player
	for _i in range(120): v.step(1,0,0)
	var speed=v.speed
	var brakes=0
	while v.speed>0.05 and brakes<180:
		v.step(0,1,0)
		brakes+=1
	v.reset()
	v.speed=46
	v.yaw+=1.22
	for _i in range(25): v.step(1,0,0)
	var rail=v.hits
	r.begin(car)
	r.player.pos=r.cpu.pos+Vector3.RIGHT*1.5
	r.step(Vector3.ZERO)
	return {"speed_2s":speed,"brake_ticks":brakes,"rail_hits":rail,"contacts":r.touches,
		"fixture_ok":speed>10 and brakes>30 and brakes<150 and rail>0 and r.touches==1}

func before_step():
	var r=g.race
	if r.ticks==0: last_ai=0
	row.ai_gates+=max(0,r.gates[1]-last_ai)
	last_ai=r.gates[1]
	if selection==4 and r.gates[0]==3 and row.resets==0:
		r.restore(0)
		row.resets=1
		row.physics.reset_ok=r.penalty==2 and r.gates[0]==3
		g.mode=1
	if selection==2 and r.ticks%480==0: g.mode=1-g.mode

func peak(key,value):
	if row[key] is String or value>row[key]: row[key]=value

func sensors(now,full):
	var thermal=bridge.thermal() if bridge else -1
	var battery=bridge.battery() if bridge else -999
	if thermal>=0: peak("thermal_max",thermal)
	if battery!=-999: peak("battery_max_c",battery/10.0)
	var unsafe=thermal>=3 or battery>=450
	if full or unsafe:
		var pss=bridge.pss() if bridge and (choice!=4 or row.sensors.empty() or not g.metrics.active or unsafe) else -1
		var mem=OS.get_static_memory_usage()
		if mem>0: peak("engine_peak_bytes",mem)
		if pss>0: peak("pss_peak_kib",pss)
		var delta_us=g.metrics.elapsed-last_us
		var delta_n=g.metrics.samples.size()-last_n
		last_us=g.metrics.elapsed
		last_n=g.metrics.samples.size()
		row.sensors.append({"window_s":delta_us/1000000.0,"window_fps":delta_n*1000000.0/delta_us if delta_us>0 else NA,"t_s":(now-g.metrics.started)/1000000.0,"thermal":thermal if thermal>=0 else NA,
			"battery_c":battery/10.0 if battery!=-999 else NA,"engine_bytes":mem if mem>0 else NA,"pss_kib":pss if pss>0 else NA})
	return unsafe

func snapshot():
	row.n=g.metrics.samples.size()
	row.seconds=g.metrics.elapsed/1000000.0
	row.laps=g.laps
	row.checkpoints=g.laps*7+min(7,g.race.gates[0])
	row.hits=g.impacts+g.race.player.hits
	row.contacts=g.contacts+g.race.touches

func tick():
	var now=OS.get_ticks_usec()
	elapsed=(now-g.metrics.started)/1000000.0
	# Both jobs can share one slow interval. These counters are not additive.
	if now-previous_frame>50000:
		if sampled: row.post_sensor_stalls+=1
		if persisted: row.post_store_stalls+=1
	sampled=false
	persisted=false
	previous_frame=now
	if g.lock_pose:
		if not preview:
			preview=true
			return
		# Previous draw completed with camera and simulation frozen at tick 150.
		var img=g.world.get_texture().get_data()
		report.screenshot=img.save_png(store.filename(report,"png"))==OK
		g.shot=true
		g.lock_pose=false
		preview=false
	if now>=next_sensor:
		next_sensor=now+2000000
		var full=now>=next_memory
		if full: next_memory=now+15000000
		var start=OS.get_ticks_usec()
		var unsafe=sensors(now,full)
		log_job("sensor",start)
		if unsafe:
			finish("THERMAL STOP")
			return
	if now-g.metrics.started>=next_save:
		snapshot()
		var save_start=OS.get_ticks_usec()
		store.persist()
		log_job("store",save_start)
		next_save+=15000000
	g.metrics.tick(now)
	if g.metrics.active: return
	if g.metrics.result.empty():
		finish("INVALID")
		return
	snapshot()
	if sensors(now,true):
		finish("THERMAL STOP")
		return
	for k in g.metrics.result: row[k]=g.metrics.result[k]
	report.rows.append(row)
	report.partial={}
	if not g.queue.empty(): begin_row()
	else:
		var status="COMPLETE"
		if selection==4 and not (row.physics.fixture_ok and row.physics.get("reset_ok",false) and row.laps>0 and row.ai_gates>0): status="PHYSICS FAILED"
		if selection==5 and not report.screenshot: status="PNG FAILED"
		finish(status)

func advice():
	if choice!=0 or report.status!="COMPLETE" or selection in [4,5]: return "Tidak dinilai"
	var pick="Coba profil lebih rendah atau ulangi setelah dingin"
	for r in report.rows:
		var target=min(60,r.cap)
		if r.fps<target*0.92 or r.p95_ms>1250.0/target or r.p99_ms>2000.0/target or r.scale<0.5: continue
		if not r.thermal_max is String and r.thermal_max>=2: continue
		if not r.battery_max_c is String and r.battery_max_c>=42: continue
		pick=r.profile+" / "+str(target)+" FPS"
		if r.thermal_max is String or r.battery_max_c is String: pick+=" (sensor terbatas)"
	return pick

func finish(status):
	if g.qa!="lab": return
	if not report.partial.empty():
		snapshot()
		if g.metrics.samples.size()>0:
			var partial=g.metrics.summarize(g.metrics.samples.duplicate(),g.metrics.elapsed,g.metrics.slow)
			for k in partial: row[k]=partial[k]
	g.metrics.interrupt(status)
	report.status=status
	report.advice=advice()
	store.persist()
	preview=false
	manual=false
	g.lock_pose=false
	g.qa=""
	g.cfg.car=g.saved[1]
	g.cfg.adaptive=g.saved[2]
	g.set_quality(g.saved[0])
	g.open_garage()
	g.change("lab")
	page=0

func draw(h):
	UI.render(self,h)
