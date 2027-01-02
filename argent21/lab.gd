extends Reference
const UI=preload("res://lab_ui.gd")
const MODES=["Quick Benchmark","Graphics Comparison","Stress Test","Endurance Test","Physics & Gameplay","Visual Inspection","Lighthouse","Multi-Racer","Overtake & Retry","Weather Transition","Free Drive","Camera Tour","Customization & Save"]
const TIMES=[[20,40,60],[30,60,90],[60,120,180],[300,600,1200,1800],[60,90,120],[15,30,60],[45,60],[30,60],[30,60],[35,60,90],[30,60],[20,40],[20,40]]
const NA="unavailable"
var g
var store=preload("res://lab_store.gd").new()
var bridge
var selection=0
var racers=6
var role=-1
var number=32
var advanced=false
var bank=0
var settings={}
var previous_free=false
var last_camera=-1
var next_render=0
var runs=[]
var prior_weather=[]
var prior_events=0

static func rival_inputs(r,axes):
	return Vector3(0,.56,axes.z) if r.ticks>240 and r.ticks%600<95 else axes

func kit_summary(d):
	var visible=d.duplicate()
	if visible.has("plate"): visible.plate="custom"
	if visible.has("paint"): visible.paint=visible.paint.to_html(false)
	return visible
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
const CHECKS=["STANDAR","ADAPTIF","AA MATI","FXAA","PSS MIN","MANUAL","MANUAL ADAPTIF","MSAA 2X","TANPA INTERPOLASI"]
const VIEWS=["JALAN","CP 02 • DERMAGA","CP 06 • MERCUSUAR"]
var vista=0
func vista_label(map):
	return [VIEWS,["JALAN","TERMINAL","JEMBATAN"],["JALAN","SUNGAI","PERBUKITAN"]][map][vista]
var daytime=1
var passed=false
var overview=false
var choice=0
var manual=false
var previous_frame=0
var sampled=false
var persisted=false
var request_id=0
var waiting=false
var request_at=0
var next_poll=0
var full_sample=false
var last_reply=0
var closing=false
var last_tick=0
var last_lap=0
var previous_size=false

# Only a running Quick/Endurance MAX test connects this signal. Keep the
# per-frame columns outside partial snapshots to avoid rewriting them at 15 s.
var trace_draw_us=0
var trace_physics=0
var trace_cost_us=0
var trace_offsets=[]
var trace_steps=[]

func trace_post_draw():
	trace_draw_us=OS.get_ticks_usec()

func trace_interval(now):
	var start=OS.get_ticks_usec()
	var tick_count=Engine.get_physics_frames()
	var prev=g.metrics.previous
	if prev==0:
		row.first_process_us=now
	elif now>prev and trace_steps.size()<g.metrics.MAX_SAMPLES:
		trace_steps.append(tick_count-trace_physics)
		# Last engine draw signal observed within this interval, if observed.
		trace_offsets.append(trace_draw_us-prev if trace_draw_us>=prev and trace_draw_us<now else null)
	trace_physics=tick_count
	trace_draw_us=0
	trace_cost_us+=OS.get_ticks_usec()-start

func end_trace():
	if VisualServer.is_connected("frame_post_draw",self,"trace_post_draw"):
		VisualServer.disconnect("frame_post_draw",self,"trace_post_draw")
	trace_offsets=[]
	trace_steps=[]


func resized(pressure,ratio,started):
	if row.render==str(g.world.size): return
	var ms=(OS.get_ticks_usec()-started)/1000.0
	row.resize_max_ms=max(ms,row.resize_max_ms)
	row.resize_events.append({"t_s":(started-g.metrics.started)/1000000.0,"reason":"pressure" if pressure else "recovery","fps_ratio":ratio,"old":row.render,"new":str(g.world.size),"submit_ms":ms})
	previous_size=g.metrics.previous>0
	row.adaptive_changes+=1
	row.render=str(g.world.size)
	row.scale=g.world.size.y/g.screen.y
	row.min_scale=min(row.min_scale,row.scale)
	row.resolution_log.append([stepify((started-g.metrics.started)/1000000.0,.01),row.render])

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
	settings=g.cfg.options.duplicate()
	advanced=false
	daytime=g.cfg.daytime
	tier=g.cfg.quality
	car=g.cfg.car
	page=-1
	note=""
	g.change("lab")

func command(key):
	if g.qa=="lab":
		if key=="stop" or key=="pause": finish("STOPPED")
		elif manual and key=="cam": g.mode=(g.mode+1)%4
		elif manual and key=="reset":
			g.race.restore(0)
			g.cut_motion()
			row.resets+=1
			g.refresh(1.0)
		return
	note=""
	if key in settings:
		settings[key]=(settings[key]+1)%(g.cfg.CAPS[key]+1)
		return
	match key:
		"advanced": advanced=not advanced
		"bank":
			bank=1-bank
			selection=7*bank
			duration_index=0
			choice=0
		"grid": racers=racers%6+1
		"role": role=(role+2)%6-1
		"seed": number=32 if number>=37 else number+1
		"exit":
			if advanced:
				advanced=false
				return
			if page>=0: page=-1
			else: g.open_garage()
		"history":
			if not store.history.empty(): page=(page+1)%store.history.size()
			else: note="Belum ada laporan"
		"hour": daytime=(daytime+1)%4
		"vista": vista=(vista+1)%VIEWS.size()
		"car": car=(car+1)%g.cars.size()
		"check":
			choice=(choice+1)%CHECKS.size()
			if choice==3 and g.driver!="GLES3": choice=4
		"tier": tier=(tier+1)%g.Quality.COUNT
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
				var target=int(key.substr(4))
				if target==selection: return
				selection=target
				choice=0
				duration_index=0
	g.hud.zones.clear()
	g.hud.update()

func start():
	seconds=TIMES[selection][duration_index]
	total=g.Quality.COUNT if selection==1 else 1
	g.queue=g.Quality.TIERS.duplicate() if selection==1 else [tier]
	g.saved=[g.cfg.quality,g.cfg.car,g.cfg.adaptive,g.cfg.daytime,g.cfg.options]
	previous_free=g.free
	g.cfg.options=settings.duplicate()
	var o=g.cfg.options
	if selection==6: o.map=0
	if selection==9: o.climate=2
	if selection==10 and o.map!=2: o.map=1
	if selection==4 and o.map: seconds=max(seconds,300 if o.map==2 else 180)
	if selection==6: seconds=max(seconds,60)
	g.set_time(daytime)
	if selection!=0: choice=0
	manual=choice in [5,6]
	g.cfg.adaptive=choice in [1,6]
	g.cfg.car=car
	g.auto_drive=not manual
	g.qa="lab"
	report={"id":"%d-%d"%[OS.get_unix_time(),store.generation+1],"version":"0.18.0-p46 (25)","source_commit":g.studio.metadata_version().source_commit,
		"map":g.MAPS[o.map],"weather":g.race.weather.NAMES[o.weather],"weather_mode":g.race.weather.MODES[o.climate],
		"camera":g.CAMERAS[o.camera],"controls":g.CONTROLS[o.control] if manual else "INTERNAL",
		"transmission":"MANUAL" if manual and o.manual else "AUTO","seed":number,
		"configuration":kit_summary(g.cfg.kits[car]),"difficulty":g.race.Brain.LEVELS[o.difficulty],
		"racers":6 if selection in [6,7,8] else racers,
		"os":OS.get_name(),"api":bridge.sdk() if bridge else NA,"engine":Engine.get_version_info().string,
		"gpu":VisualServer.get_video_adapter_name(),"muted":g.cfg.muted,"adaptive":g.cfg.adaptive,"manual":manual,"diagnostic":CHECKS[choice],"cores":OS.get_processor_count(),"screen":str(g.screen),"renderer":g.driver,
		"daytime":g.HOURS[daytime],"view":vista_label(o.map) if selection==5 else g.CAMERAS[o.camera],
		"car":g.hud.MODELS[car],"scenario":MODES[selection],"requested_s":seconds,"warmup_s":5,
		"route":g.MAPS[o.map]+" / 60 Hz / "+("manual" if manual else ("test_inputs + yield at 4.37 rad" if selection==6 else "test_inputs v2")),"status":"PARTIAL","rows":[],"partial":{},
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
	if selection==2: g.apply_cap(120)
	if choice==7:
		g.world.msaa=Viewport.MSAA_2X
		g.world.fxaa=false
		g.valley.environment.glow_enabled=g.driver=="GLES3"
	g.interpolation=choice!=8
	if choice in [2,3]:
		g.world.msaa=Viewport.MSAA_DISABLED
		g.world.fxaa=choice==3
	waiting=false
	next_poll=0
	last_reply=g.metrics.started
	closing=false
	previous_size=false
	last_tick=0
	last_lap=0
	previous_frame=0
	sampled=false
	persisted=false
	passed=false
	overview=false
	runs=[]
	prior_weather=[]
	prior_events=0
	next_render=0
	last_camera=-1
	var size=g.world.size
	row={"profile":g.hud.LEVELS[g.cfg.quality],"render":str(size),"scale":size.y/g.screen.y,"render_diagnostics":g.render_diagnostics(),
		"cap":Engine.target_fps,"cap_policy":"stress" if selection==2 else ("custom" if g.cfg.options.fps else "profile"),
		"display_hz":NA,"physics_hz":Engine.iterations_per_second,"assist_pct":[0,60,82,100][g.cfg.options.assist] if manual else 0,
		"drift_peak_deg":0.0,"fxaa":g.world.fxaa,"msaa":g.world.msaa,"adaptive_changes":0,
		"min_scale":size.y/g.screen.y,"resolution_log":[[0,str(size)]],
		"sensor_ms":0.0,"sensor_max_ms":0.0,"store_ms":0.0,"store_max_ms":0.0,
		"sensor_source":"android_async" if bridge else NA,"worker_max_ms":NA,"pss_max_ms":NA,
		"sensor_age_max_ms":NA,"sensor_replies":0,"resize_events":[],"resize_max_ms":0.0,
		"post_resize_stalls":0,"interpolation":g.interpolation,"ticks_zero":0,"ticks_multiple":0,
		"vsync_requested":OS.vsync_enabled,"glow":g.valley.environment.glow_enabled,
		"lighting":{"sun":str(g.valley.sunlight.rotation_degrees),"directional":g.valley.sunlight.visible,
		"shadows":g.valley.sunlight.shadow_enabled,"range_m":g.valley.sunlight.directional_shadow_max_distance,
		"fog":g.valley.environment.fog_enabled,"headlights":daytime>=2,"beacon":g.valley.beacon.active and not g.race.port and not g.race.vale},
		"tracking":{"player":0,"cpu":0,"off":0,"handoffs":0,"exits":0,"last":-1,"errors":0,"events":[]},
		"puffs_peak":0,"outlets_peak":0,"districts_peak":NA,"street_groups_peak":NA,
		"rear_slip_mps_peak":0.0,"objects_peak":NA,"draw_calls_peak":NA,"vertices_peak":NA,"cameras":[],"rivals":[],"prior_grids":[],
		"transitions":[],"stall_trace":[],"post_sensor_stalls":0,"post_store_stalls":0,
		"resets":0,"sensors":[],"physics":{},"thermal_max":NA,"battery_max_c":NA,
		"engine_peak_bytes":NA,"pss_peak_kib":NA,"n":0,"seconds":0.0,"ai_gates":0}
	# Trace collection is opt-in through launching Quick / Endurance MAX.
	# Existing timed samples are reused; no Player gameplay overhead.
	if (selection==0 or selection==3) and g.cfg.quality==g.Quality.MAX:
		row.render_trace=[]
		row.trace_method="1 Hz engine process/physics monitor; render counters, not GPU time or presentation"
		trace_draw_us=0
		trace_cost_us=0
		row.started_us=g.metrics.started
		row.clock="OS.get_ticks_usec. Endpoints = first_process_us + cumulative frame_intervals_us."
		row.offset_method="Last frame_post_draw offset from interval start or null. Engine signal only. Physics steps per process interval. trace_collect_us times column collection only."
		row.gpu_ms=null
		row.egl_swap_us=null
		row.render_thread_us=null
		VisualServer.connect("frame_post_draw",self,"trace_post_draw")
		row.presentation_ms=null
	report.partial=row
	last_ai=0
	next_memory=0
	last_n=0
	last_us=0
	elapsed=0
	next_sensor=0
	next_save=15000000
	if selection==4: row.physics=probe()
	if selection==12: row.physics=save_probe()
	store.persist()

# Independent fixture using the shipping vehicle and race classes before timing.
func probe():
	var r=preload("res://race.gd").new()
	var course=2 if g.race.vale else 0
	r.begin(car,course)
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
	r.begin(car,course)
	r.player.pos=r.cpu.pos+(r.R.normal(0) if r.vale else Vector3.RIGHT)*1.5
	r.step(Vector3.ZERO)
	return {"speed_2s":speed,"brake_ticks":brakes,"rail_hits":rail,"contacts":r.touches,
		"fixture_ok":speed>10 and brakes>30 and brakes<150 and rail>0 and r.touches==1}

# Only the Lighthouse exercise modifies throttle. The timing gates and AI
# receive normal race inputs and are never moved to force an overtake.
func lighthouse_inputs(r,axes):
	if r.ticks==0: passed=false
	if r.current[0]>4.37 and not passed:
		if not r.leading(): passed=true
		else:
			axes.x=0
			axes.y=.88
	return axes

func track_beacon():
	var r=g.race
	var t=row.tracking
	var actual=g.valley.beacon.target
	var lead=r.leader()
	var inside=wrapf(r.current[lead],0,TAU)>=4.18 and wrapf(r.current[lead],0,TAU)<=5.53 and r.times[lead]==0 and not r.invalid and not r.port and not r.vale
	if actual!=(lead if inside and daytime>=2 else -1): t.errors+=1
	if actual==-1: t.off+=1
	elif actual==0: t.player+=1
	else: t.cpu+=1
	if actual!=t.last:
		if t.last>=0:
			if actual==-1: t.exits+=1
			else: t.handoffs+=1
		t.last=actual
		if t.events.size()<32: t.events.append([g.laps,r.ticks,actual,r.current[0],r.current[lead]])
	if selection!=6: return
	var need_view=r.current[0]>3.98 and r.current[0]<5.6
	if need_view: tower_view()
	elif overview: g.snap_camera=true
	overview=need_view

func tower_view():
	# Fly above the racing ribbon. The forest rises just inside the curve.
	var r=g.race
	var pos=g.cars[g.cfg.car].translation
	var tower=g.valley.beacon.origin
	var station=clamp(wrapf(g.R.angle(pos),0,TAU)-.100,3.65,5.55)
	var cam=g.camera
	cam.translation=g.R.at(station,-6.7,37.0)
	var rider=g.views[r.leader()].pos
	var center=pos.linear_interpolate(rider,.54).linear_interpolate(tower,.34)
	cam.look_at(center,Vector3.UP)
	cam.fov=64

func inspection_view():
	if vista==0: return
	if g.race.vale:
		var t=TAU*(256 if vista==1 else 1792)/2048
		g.camera.translation=g.R.at(t-.021,26,10) if vista==1 else g.R.at(t,-34,53)
		g.camera.look_at(g.R.at(t,0,-.8) if vista==1 else g.R.at(t+.103,0,1),Vector3.UP)
		g.camera.fov=54
		return
	if g.race.port:
		var t=.91 if vista==1 else 3.28
		g.camera.translation=g.R.at(t,5,13)
		g.camera.look_at(g.R.at(t+.102,0,2),Vector3.UP)
		g.camera.fov=58
		return
	g.camera.translation=Vector3(-5,13,-111) if vista==1 else Vector3(-30,14,100)
	g.camera.look_at(Vector3(-27,2.5,-115) if vista==1 else Vector3(5,10,129),Vector3.UP)
	g.camera.fov=43 if vista==1 else 37

func before_step():
	var r=g.race
	if r.ticks==0: last_ai=0
	var ai_total=0
	for i in range(1,r.count): ai_total+=r.gates[i]
	row.ai_gates+=max(0,ai_total-last_ai)
	last_ai=ai_total
	if selection==4 and r.gates[0]==3 and row.resets==0:
		r.restore(0)
		g.cut_motion()
		row.resets=1
		row.physics.reset_ok=r.penalty==2 and r.gates[0]==3
		g.mode=1
	if selection in [2,11] and r.ticks>0 and r.ticks%(480 if selection==2 else 210)==0: g.mode=(g.mode+1)%4
	if g.mode!=last_camera:
		if row.cameras.size()<128: row.cameras.append([g.laps,r.ticks,g.CAMERAS[g.mode]])
		last_camera=g.mode

func peak(key,value):
	if row[key] is String or value>row[key]: row[key]=value

# All timestamps are monotonic. Device boot ticks and Godot ticks have
# unrelated origins. Compute age using the offset from this request.
func poll_sensors(now):
	var near_end=now-g.metrics.started>=g.metrics.duration+4000000 and not closing
	if not waiting and (now>=next_sensor or near_end):
		request_id+=1
		full_sample=now>=next_memory or near_end
		var memory=full_sample and (choice!=4 or row.sensor_replies==0 or near_end)
		if bridge and bridge.sample(request_id,int(memory))!=request_id:
			next_poll=now+100000
			return ""
		request_at=now
		next_sensor=now+2000000
		if full_sample: next_memory=now+15000000
		if near_end: closing=true
		waiting=bridge!=null
		if not waiting:
			if full_sample: window_sample(now,NA,NA,NA,{})
			return ""
	if not waiting: return ""
	next_poll=now+100000
	var parts=bridge.snapshot().split(",")
	if parts.size()!=8 or int(parts[0])!=request_id: return ""
	waiting=false
	last_reply=now
	var heat=int(parts[1])
	var temp=int(parts[2])
	var pss=int(parts[3])
	var age=max(0,now-request_at-int(parts[5]))/1000.0
	var job=int(parts[6])/1000.0
	peak("worker_max_ms",job)
	peak("sensor_age_max_ms",age)
	if heat>=0: peak("thermal_max",heat)
	if temp!=-999: peak("battery_max_c",temp/10.0)
	if pss>0:
		peak("pss_peak_kib",pss)
		peak("pss_max_ms",int(parts[7])/1000.0)
	row.sensor_replies+=1
	var unsafe=heat>=3 or temp>=450
	if full_sample or unsafe:
		window_sample(now,heat if heat>=0 else NA,temp/10.0 if temp!=-999 else NA,pss if pss>0 else NA,
			{"device_probe_us":int(parts[4]),"age_ms":age,"worker_ms":job,"probe_offset_us":int(parts[5]),"pss_ms":int(parts[7])/1000.0 if pss>0 else NA})
	return "THERMAL STOP" if unsafe else ""

func window_sample(now,heat,temp,pss,timing):
	var mem=OS.get_static_memory_usage()
	if mem>0: peak("engine_peak_bytes",mem)
	var delta_us=g.metrics.elapsed-last_us
	var delta_n=g.metrics.samples.size()-last_n
	last_us=g.metrics.elapsed
	last_n=g.metrics.samples.size()
	row.sensors.append({"window_s":delta_us/1000000.0,"window_fps":delta_n*1000000.0/delta_us if delta_us>0 else NA,
		"t_s":(now-g.metrics.started)/1000000.0,"thermal":heat,"battery_c":temp,"engine_bytes":mem if mem>0 else NA,"pss_kib":pss,"timing":timing})

func lap_done():
	if runs.size()<12:
		runs.append(g.race.telemetry())
		prior_weather.append(g.race.weather.events.duplicate())
	prior_events+=g.race.weather.events.size()-1

func save_probe():
	var sample=preload("res://profile.gd").new()
	sample.path="user://harbor-qa-save.cfg"
	sample.kits=g.cfg.kits.duplicate(true)
	sample.car=car
	sample.options=g.cfg.options.duplicate()
	sample.best[car]=57.25
	var ok=sample.store()
	var check=preload("res://profile.gd").new()
	check.path=sample.path
	check.load_settings()
	return {"round_trip":ok and check.car==car and check.best[car]==57.25 and str(check.kits[car])==str(sample.kits[car]) and check.options.camera==sample.options.camera,"apk_update":"pending owner device","applied":kit_summary(g.cars[car].kit)}

func snapshot():
	row.rivals=g.race.telemetry()
	row.prior_grids=runs
	row.archived_weather=prior_weather
	row.weather_changes=prior_events+g.race.weather.events.size()-1
	row.lighting.headlights=g.valley.asphalt.get_shader_param("low_beams")
	row.transitions=g.race.weather.events.duplicate()
	row.grip=g.race.weather.values[4]
	row.n=g.metrics.samples.size()
	row.seconds=g.metrics.elapsed/1000000.0
	row.laps=g.laps
	row.checkpoints=g.laps*(g.race.SECTORS-1)+min(g.race.SECTORS-1,g.race.gates[0])
	row.hits=g.impacts+g.race.player.hits
	row.contacts=g.contacts+g.race.touches

func tick():
	var now=OS.get_ticks_usec()
	elapsed=(now-g.metrics.started)/1000000.0
	row.rear_slip_mps_peak=max(row.rear_slip_mps_peak,abs(g.race.player.rear_slip))
	if manual and g.race.player.slide>0: row.drift_peak_deg=max(row.drift_peak_deg,abs(rad2deg(g.race.player.drift)))
	if elapsed>=next_render:
		if not g.testing and Engine.has_singleton("CarzonLab"):
			var hz=Engine.get_singleton("CarzonLab").displayHz()
			if hz>0: row.display_hz=hz/1000.0
		next_render=elapsed+1
		var calls=Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME)
		var vertices=Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME)
		var objects=Performance.get_monitor(Performance.RENDER_OBJECTS_IN_FRAME)
		if row.has("render_trace"):
			var active_spots=0
			for spot in g.valley.dynamic_lights:
				if spot.visible: active_spots+=1
			row.render_trace.append({"t_s":elapsed,"ticks_us":now,"physics_frame":Engine.get_physics_frames(),"display_hz":row.display_hz,"world":[int(g.world.size.x),int(g.world.size.y)],
				"process_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000.0,
				"physics_process_ms":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0,
				"draw_calls":calls,"vertices":vertices,"objects":objects,"selected_spots":active_spots,
				"directional_shadow":g.valley.sunlight.shadow_enabled})
		if objects>0: peak("objects_peak",objects)
		peak("puffs_peak",g.effects.peak)
		peak("outlets_peak",g.effects.jets.multimesh.visible_instance_count)
		if g.race.port:
			peak("districts_peak",g.valley.port.active_districts)
			peak("street_groups_peak",g.valley.port.active_details)
		if calls>0: peak("draw_calls_peak",calls)
		if vertices>0: peak("vertices_peak",vertices)
	# Both jobs can share one slow interval. These counters are not additive.
	var measured=g.metrics.previous>0
	if measured and last_lap==g.laps:
		var steps=g.race.ticks-last_tick
		if steps==0: row.ticks_zero+=1
		elif steps>1: row.ticks_multiple+=1
	last_tick=g.race.ticks
	last_lap=g.laps
	if measured and now-g.metrics.previous>50000:
		if previous_size: row.post_resize_stalls+=1
		if row.stall_trace.size()<24:
			row.stall_trace.append([stepify(elapsed,.001),(now-g.metrics.previous)/1000.0,g.race.ticks,g.race.gates[0],sampled,persisted,previous_size])
	previous_size=false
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
		g.snap_camera=true
		preview=false
	if now>=next_poll and (waiting or now>=next_sensor or (not closing and elapsed>=seconds+4)):
		var start=OS.get_ticks_usec()
		var error=poll_sensors(now)
		log_job("sensor",start)
		if error!="":
			finish(error)
			return
	if bridge and now-last_reply>6000000:
		finish("SENSOR TIMEOUT")
		return
	if now-g.metrics.started>=next_save:
		snapshot()
		var save_start=OS.get_ticks_usec()
		store.persist()
		log_job("store",save_start)
		next_save+=15000000
	if row.has("render_trace") and now-g.metrics.started>=g.metrics.WARMUP_US:
		trace_interval(now)
	g.metrics.tick(now)
	if g.metrics.active: return
	if g.metrics.result.empty():
		finish("INVALID")
		return
	snapshot()
	row.sensor_pending=waiting
	window_sample(now,NA,NA,NA,{})
	for k in g.metrics.result: row[k]=g.metrics.result[k]
	if row.has("render_trace"):
		# Same sample order and bound as Metrics. Transfer arrays after timing.
		row.physics_steps=trace_steps
		row.post_draw_offset_us=trace_offsets
		row.trace_collect_us=trace_cost_us
		end_trace()
		row.frame_intervals_us=g.metrics.samples.duplicate()
	report.rows.append(row)
	report.partial={}
	if not g.queue.empty(): begin_row()
	else:
		var status="COMPLETE"
		if selection==4 and not (row.physics.fixture_ok and row.physics.get("reset_ok",false) and row.laps>0 and (row.ai_gates>0 or racers==1)): status="PHYSICS FAILED"
		if selection==6:
			var t=row.tracking
			var ok=t.errors==0 and row.laps>0
			if daytime>=2: ok=ok and t.player>0 and t.cpu>0 and t.handoffs>0 and t.exits>0
			else: ok=ok and t.player==0 and t.cpu==0 and t.off>0
			if not ok: status="TRACK INCOMPLETE"
		if selection==12 and not row.physics.round_trip: status="SAVE FAILED"
		if selection==11 and row.cameras.size()<4: status="TOUR INCOMPLETE"
		if selection==10 and g.race.player.distance<80: status="DRIVE INCOMPLETE"
		if selection==9 and row.weather_changes<1: status="TRANSITION INCOMPLETE"
		if selection==5 and not report.screenshot: status="PNG FAILED"
		finish(status)

static func qualifies(r,target):
	return r.fps>=target-.5 and r.p95_ms<=1080.0/target and r.p99_ms<=1320.0/target and r.low1_fps>=target*5.0/6.0 and r.stalls==0 and r.min_scale>=.50

func advice():
	if choice!=0 or report.status!="COMPLETE" or selection>=4: return "Tidak dinilai"
	var pick="Coba profil lebih rendah atau ulangi setelah dingin"
	for r in report.rows:
		var target=r.cap
		if not qualifies(r,target): continue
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
	end_trace()
	g.metrics.interrupt(status)
	report.status=status
	report.advice=advice()
	store.persist()
	preview=false
	manual=false
	g.interpolation=true
	g.lock_pose=false
	g.qa=""
	g.free=previous_free
	g.cfg.options=g.saved[4]
	g.cfg.car=g.saved[1]
	g.cfg.adaptive=g.saved[2]
	g.set_time(g.saved[3])
	g.set_quality(g.saved[0])
	g.open_garage()
	g.change("lab")
	page=0

func draw(h):
	UI.render(self,h)

# Turn through the centre access into the service road with normal inputs.
func free_inputs(r,axes):
	if r.vale: return axes
	var t=r.current[0]
	if t<.027: return axes
	if t>.55: return Vector3(0,.55 if r.player.speed>1 else 0,0)
	var v=r.player
	var aim
	var speed=7
	if t<.082 and r.R.lateral(v.pos)>-15:
		aim=r.R.at(.08,-19)
	elif r.R.lateral(v.pos)>-36 and t<.105:
		aim=r.R.at(.084,-42)
	else:
		var u=t+.019
		v.lane=r.R.PLAN.offset(u)
		aim=r.R.at(u,v.lane)
		speed=8 if t<.132 else (11 if t<.55 else 0)
	var delta=aim-v.pos
	var error=wrapf(atan2(-delta.x,-delta.z)-v.yaw,-PI,PI)
	return Vector3(clamp((speed-v.speed)*.7,0,1),clamp((v.speed-speed)*.7,0,1),clamp(error*3,-1,1))
