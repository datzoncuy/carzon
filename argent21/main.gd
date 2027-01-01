extends Node
var R=preload("res://road.gd")
const Coach=preload("res://coach.gd")
var cfg=preload("res://profile.gd").new()
var aid=preload("res://driver.gd").new()
var skid=preload("res://skids.gd").new()
const FPS=[0,30,60,90,120]
var race=preload("res://race.gd").new()
var valley=preload("res://valley.gd").new()
var markers=preload("res://markers.gd").new()
var hud=preload("res://hud.gd").new()
var sounds=preload("res://sounds.gd").new()
var metrics=preload("res://metrics.gd").new()
var lab=preload("res://lab.gd").new()
var studio=preload("res://studio.gd").new()
var camera=Camera.new()
var world=Viewport.new()
var output=TextureRect.new()
var cars=[]
var poses=[]
var views=[]
var free=false
var orb=preload("res://orbit.gd").new()
var shop=preload("res://workshop.gd").new()
var wheel_input=0.0
var tilt_zero=0.0
var tilt_value=0.0
var tilt_ok=false
var selection_seed=32
var preview_neon=false
var plate_entry=LineEdit.new()
var picker_touch=-1
const CAMERAS=["CHASE","COCKPIT","HOOD","BUMPER"]
const MAPS=["LAKE ARGENT","PORT VELORA","VERDANT VALE"]
const CONTROLS=["TOMBOL","SETIR","TILT"]
var driver=""
var screen=Vector2.ZERO
var state="garage"
var carousel=preload("res://carousel.gd").new()
var photo=preload("res://photo.gd").new()
var finish_rank=0
var coast_ticks=0
var prev="play"
var message=""
var countdown=0
var record=false
var mode=0
var timer=0
var zoom=1.0
var frames=0
var window=0.0
var orbit=0.0
var effects=preload("res://effects.gd").new()
var testing=false
var startup_host=null
var initializing=false
var transition_loader=null
var transition_busy=false
var transition_kind=""
var transition_previous=""
var preview_busy=false
var preview_queued=""
var preview_generation=0
var preview_switches=0
var preview_error=false
var prewarm_ready=false
var prewarm_trace=[]
var intro_age=0.0
var intro_shot=-1
var intro_last_ms=0
const P42_INTRO_DURATION=4.6
var arrival=1.0
var arrival_pos=Vector3.ZERO
var arrival_length=7.0
var arrival_age=0.0
func ensure_car(i):
	if cars[i]!=null: return
	var model=Coach.new()
	cars[i]=model
	world.add_child(model)
	model.build(i,cfg.kits[i])
	model.road=R
	model.set_time(cfg.daytime,valley.tint,valley.sun_dir)
	model.visible=false

var qa=""
var saved=[]
var queue=[]
var reports=[]
var auto_drive=false
var shot=false
var laps=0
var contacts=0
var impacts=0
var dropped=false
var lock_pose=false
var cut=0.0
var recording=false
var film=File.new()
var trace=File.new()
var film_index=0
var end_frames=0
var previous_cue=0.0
var focus=true
var capture_started=0
const Pose=preload("res://visual_pose.gd")
const Quality=preload("res://quality_policy.gd")
var render_policy={}
var resolution_reason="startup"
var resolution_changes=0
var feature_quality=2
var player_pose=Pose.new()
var cpu_pose=Pose.new()
var snap_camera=true
const HOURS=["PAGI","SIANG","SORE","MALAM"]
var previous_mode=-1
var stable_windows=0
var slow_frames=0
var cooldown=0.0
var interpolation=true
var blend=1.0

func cut_motion():
	player_pose.ready=false
	cpu_pose.ready=false
	for pose in poses: pose.ready=false
	wheel_input=0.0
	snap_camera=true



func _ready():
	initializing=true
	if startup_host:
		set_process(false)
		set_physics_process(false)
		startup_host.stage("MEMBACA PROFIL",.41)
		yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
	get_tree().set_quit_on_go_back(false)
	driver=OS.get_video_driver_name(OS.get_current_video_driver())
	if not testing: cfg.load_settings()
	world.own_world=true
	world.hdr=false
	world.render_target_v_flip=true
	world.render_target_update_mode=Viewport.UPDATE_DISABLED if startup_host else Viewport.UPDATE_ALWAYS
	add_child(world)
	valley.parking_seed=32 if testing else int(OS.get_ticks_usec()%1000000)
	valley.defer_base=startup_host!=null
	world.add_child(valley)
	if startup_host:
		startup_host.stage("MEMBANGUN LINGKUNGAN DASAR",.48)
		var base_work=valley.build_base(true,startup_host)
		if base_work is GDScriptFunctionState: yield(base_work,"completed")
	world.add_child(markers)
	if startup_host:
		startup_host.stage("LINGKUNGAN DASAR SIAP",.66)
		yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
	cars.resize(7)
	if startup_host:
		for i in range(7):
			var begin=OS.get_ticks_usec()
			ensure_car(i)
			startup_host.stage("MENYIAPKAN KENDARAAN %d/7"%(i+1),.66+.12*float(i+1)/7)
			prewarm_trace.append({"car":i,"ms":(OS.get_ticks_usec()-begin)*.001,"static":Performance.get_monitor(Performance.MEMORY_STATIC)})
			yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
	else:
		# Existing isolated test harnesses keep their predictable warm cache.
		for i in range(7): ensure_car(i)
	poses=[player_pose,cpu_pose,Pose.new(),Pose.new(),Pose.new(),Pose.new()]
	views=race.grid.duplicate()
	world.add_child(camera)
	world.add_child(skid)
	camera.current=true
	camera.near=0.12
	camera.far=765
	output.texture=world.get_texture()
	output.expand=true
	output.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(output)
	lab.g=self
	hud.g=self
	add_child(hud)
	var loader_layer=CanvasLayer.new()
	loader_layer.layer=12
	add_child(loader_layer)
	transition_loader=preload("res://p42_loading.gd").new()
	loader_layer.add_child(transition_loader)
	transition_loader.connect("retry_requested",self,"retry_transition")
	studio.g=self
	add_child(studio)
	hud.add_child(plate_entry)
	plate_entry.max_length=7
	plate_entry.add_font_override("font",hud.face(11,false))
	plate_entry.rect_size=Vector2(166,48)
	plate_entry.connect("text_entered",self,"set_plate")
	plate_entry.connect("focus_exited",self,"close_plate")
	plate_entry.hide()
	add_child(sounds)
	if startup_host: yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
	pool_dust()
	set_time(cfg.daytime)
	set_quality(cfg.quality)
	if startup_host:
		startup_host.stage("MENYIAPKAN PRATINJAU SEMUA SIRKUIT",.79)
		yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
	if startup_host:
		var selected=cfg.options.map
		var order=[0,1,2]
		order.erase(selected)
		order.append(selected)
		for i in range(3):
			var id=order[i]
			hud.route.prepare_selected(id)
			var begin=OS.get_ticks_usec()
			# Full geometry only when safe under the existing bounded cache budget;
			# selected world is always prepared; lightweight route/atlas remains.
			if id==selected or Performance.get_monitor(Performance.MEMORY_STATIC)<valley.MAP_CACHE_LIMIT*.95:
				var work=valley.select_map(id,true,startup_host,.80+.052*i,.85+.052*i)
				if work is GDScriptFunctionState: yield(work,"completed")
			startup_host.stage("PRATINJAU "+MAPS[id],.85+.05*i)
			prewarm_trace.append({"map":id,"geometry":valley.map_ready(id),"route":hud.route.preview_routes.has(id),"ms":(OS.get_ticks_usec()-begin)*.001,"static":Performance.get_monitor(Performance.MEMORY_STATIC)})
			yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
		for id in [1,2]:
			if id!=selected and Performance.get_monitor(Performance.MEMORY_STATIC)>valley.MAP_CACHE_LIMIT:
				valley.drop_extra(id)
				yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
		prewarm_ready=hud.route.preview_routes.size()==3 and hud.route.atlas!=null and valley.map_ready(selected)
		for i in range(7): prewarm_ready=prewarm_ready and is_instance_valid(cars[i])
		print("P43 PREWARM ",JSON.print(prewarm_trace)," ready=",prewarm_ready)
		if not prewarm_ready:
			startup_host.show_failure("PRATINJAU BELUM SIAP")
			return
	if startup_host: yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
	open_garage()
	initializing=false
	if startup_host:
		arrival_pos=race.player.pos
		arrival_age=0
		arrival=0
		advance_arrival(0)
		refresh(0)
		# Submit the first real world frame only outside the photo dip.
		yield(Quality.staged_frame(get_tree(),startup_host,.35),"completed")
		world.render_target_update_mode=Viewport.UPDATE_ALWAYS
		yield(VisualServer,"frame_post_draw")
		world.render_target_update_mode=Viewport.UPDATE_DISABLED
		var ready_work=startup_host.ready_lobby()
		if ready_work is GDScriptFunctionState: yield(ready_work,"completed")
		world.render_target_update_mode=Viewport.UPDATE_ALWAYS
		set_process(true)
		set_physics_process(true)
	print("CARZON_P21 READY ",driver," ",screen," ",world.size)

func set_time(hour):
	cfg.daytime=int(clamp(hour,0,3))
	valley.set_time(cfg.daytime)
	valley.configure(driver,feature_quality)
	markers.cloth.set_shader_param("tint",valley.tint)
	for model in cars:
		if model: model.set_time(cfg.daytime,valley.tint,valley.sun_dir)
	hud.update()

func apply_cap(limit):
	Engine.target_fps=limit
	if Engine.has_singleton("CarzonLab"):
		Engine.get_singleton("CarzonLab").requestRefresh(limit)

func reset_scale(reason):
	zoom=1.0
	frames=0
	window=0
	stable_windows=0
	slow_frames=0
	cooldown=0.0
	resolution_reason=reason

func set_quality(level):
	cfg.quality=Quality.normalize(level)
	feature_quality=Quality.features(cfg.quality)
	apply_cap(FPS[cfg.options.fps] if cfg.options.fps else Quality.CAPS[cfg.quality])
	reset_scale("profile")
	resize("profile",true)
	markers.quality(feature_quality)
	valley.configure(driver,feature_quality)

func resize(reason="display",apply_aa=false):
	var current=get_viewport().size
	if current.x<1 or current.y<1: return
	var display_changed=current!=screen
	screen=current
	if not cfg.adaptive: zoom=1.0
	render_policy=Quality.effective(screen,cfg.quality,driver,OS.get_name(),cfg.adaptive,zoom)
	var desired=render_policy.size
	if apply_aa or (display_changed and qa!="lab" and state!="photo"):
		var aa=Quality.aa(driver,cfg.quality,state in ["inspect","photo"],render_policy.fixed_size,render_policy.supersample)
		world.msaa=aa.msaa
		world.fxaa=aa.fxaa
	if output.texture.flags!=Texture.FLAG_FILTER: output.texture.flags=Texture.FLAG_FILTER
	if desired!=world.size:
		world.size=desired
		resolution_changes+=1
		resolution_reason=reason
	# Adaptive changes affect only the 3D target, not touch/UI layout.
	if display_changed or output.rect_size!=screen:
		output.rect_size=screen
		hud.layout()
	hud.update()

func render_diagnostics():
	return {"profile":Quality.NAMES[cfg.quality],"feature_tier":feature_quality,"system_screen":[int(OS.get_screen_size().x),int(OS.get_screen_size().y)],"root":[int(screen.x),int(screen.y)],"world":[int(world.size.x),int(world.size.y)],"qualified":[int(render_policy.get("fixed_size",world.size).x),int(render_policy.get("fixed_size",world.size).y)],"scale":world.size.y/max(1.0,screen.y),"status":render_policy.get("status","MENUNGGU LAYAR"),"adaptive":cfg.adaptive,"adaptive_scale":zoom,"reason":resolution_reason,"changes":resolution_changes,"msaa":world.msaa,"fxaa":world.fxaa,"renderer":driver,"target_fps":Engine.target_fps,"measured_fps":Engine.get_frames_per_second()}

func pool_dust():
	world.add_child(effects)

func update_dust(dt):
	effects.render(dt,race,cars,camera,cfg.daytime==3)

func change(next):
	var screen_changed=state!=next
	hud.actions.clear()
	hud.faders.clear(self)
	if next in ["pause","options"]: hud.settings_tab=3 if next=="pause" else 0
	var launch=(state=="count" and next=="play") or (state in ["play","coast"] and next in ["coast","results"])
	if state=="custom" and next!="custom" and cfg.plate(plate_entry.text)!=cfg.kits[cfg.car].get("plate","CARZON"):
		close_plate()
	picker_touch=-1
	if not launch: cut_motion()
	state=next
	if screen_changed and next in ["garage","setup","custom","photo","options","pause","lab","studio","results"]: hud.animate_menu()
	else: hud.motion=1.0
	orb.finger=-99
	if next!="play": aid.clear()
	effects.visible=next in ["play","pause","coast","results"]
	skid.visible=next in ["play","pause","coast","results"]
	plate_entry.visible=state=="custom"
	preview_neon=false
	if state=="custom":
		plate_entry.text=cfg.kits[cfg.car].get("plate","CARZON")
		plate_entry.rect_position=Vector2(hud.m+65,400)
		hud.choose("paint")
	# A finger already on GAS during the countdown stays down at green.
	if not launch: hud.held.clear()
	hud.zones.clear()
	hud.update()

func open_garage():
	change("garage")
	configure_grid(1)
	race.player.reset(.18 if race.port else .25)
	orbit=0
	auto_drive=false
	mode=0
	refresh(1.0)

func start_race(instant=false):
	if not instant and not testing and qa=="" and not recording:
		request_transition("entry")
		return
	prepare_race(instant,false)

func race_size():
	var size=6
	if qa=="lab":
		free=lab.selection==10
		size=lab.racers
		if lab.selection in [6,7,8]: size=6
		selection_seed=lab.number
	elif qa!="":
		free=false
		selection_seed=32
	else:
		selection_seed=32 if testing else OS.get_ticks_usec()%1000000
		if free and not cfg.options.traffic: size=1
		elif not free: size=cfg.options.racers
	return size

func prepare_race(instant=false,staged=false):
	var size=race_size()
	var work=configure_grid(size,staged)
	if work is GDScriptFunctionState: yield(work,"completed")
	mode=cfg.options.camera
	record=false
	message=""
	timer=0
	countdown=0 if instant else 180
	if not staged:
		change("play" if instant else "count")
		cut=0.0 if instant else 0.32
		if not instant: ping(0.9)
	refresh(1.0)

func request_transition(kind):
	if transition_busy or initializing: return
	transition_busy=true
	var previous_state=state
	transition_kind=kind
	transition_previous=previous_state
	var old_map=cfg.options.map
	if kind=="return": old_map=valley.map_id
	hud.actions.clear()
	hud.held.clear()
	save()
	change("loading")
	transition_loader.begin(kind,old_map,self)
	call_deferred("run_transition",kind,previous_state)

func retry_transition():
	if not transition_busy or transition_kind=="": return
	transition_loader.begin(transition_kind,cfg.options.map,self)
	call_deferred("run_transition",transition_kind,transition_previous)

func transition_is_ready():
	if not valley.map_ready(cfg.options.map) or race.count<1 or world.size.x<1: return false
	for i in range(race.count):
		var variant=race.grid[i].variant
		if variant<0 or variant>=cars.size() or not is_instance_valid(cars[variant]): return false
	return true

func run_transition(kind,previous_state):
	while not transition_loader.displayed: yield(get_tree(),"idle_frame")
	world.render_target_update_mode=Viewport.UPDATE_DISABLED
	yield(Quality.staged_frame(get_tree(),transition_loader,.35),"completed")
	reset_scale("session")
	resize("session")
	transition_loader.stage("MENYIAPKAN SUMBER DAYA",.08)
	yield(get_tree(),"idle_frame")
	if kind=="entry":
		var work=prepare_race(false,true)
		if work is GDScriptFunctionState: yield(work,"completed")
	else:
		var work=configure_grid(1,true)
		if work is GDScriptFunctionState: yield(work,"completed")
		race.player.reset(.18 if race.port else .25)
		if kind=="return":
			orbit=0
			auto_drive=false
			mode=0
	if not transition_is_ready():
		transition_loader.show_failure("SUMBER DAYA BELUM SIAP")
		return
	# Stop only obsolete visuals; retain the bounded (seven vehicle) pool and
	# shared maps. Race.begin replaces old minds, roster, contacts and lap arrays.
	transition_loader.stage("MENYIAPKAN BINGKAI PERTAMA",.93)
	yield(Quality.staged_frame(get_tree(),transition_loader,.35),"completed")
	world.render_target_update_mode=Viewport.UPDATE_ALWAYS
	if kind=="entry":
		refresh(1.0)
	else:
		# Actual garage/preview camera without enabling input behind the overlay.
		state="garage"
		refresh(1.0)
		state="loading"
	yield(VisualServer,"frame_post_draw")
	# First real world frame was submitted; hold it behind the opaque loader
	# without rendering an expensive hidden scene for the rest of the floor.
	world.render_target_update_mode=Viewport.UPDATE_DISABLED
	transition_loader.ready()
	yield(transition_loader,"finished")
	transition_loader.close()
	world.render_target_update_mode=Viewport.UPDATE_ALWAYS
	transition_busy=false
	transition_kind=""
	transition_previous=""
	if kind=="entry":
		if free:
			change("count")
			countdown=180
			ping(.9)
		else:
			intro_age=0.0
			intro_shot=-1
			intro_last_ms=OS.get_ticks_msec()
			change("intro")
			var selected_mode=mode
			mode=0
			refresh(1.0)
			mode=selected_mode
			intro_camera(0.0)
	else:
		change("garage" if kind=="return" else previous_state)
		refresh(1.0)

func intro_camera(t):
	var v=race.player
	var f=v.forward()
	var right=Vector3(-f.z,0,f.x)
	var up=Vector3.UP
	var eye
	var target=v.pos+up*.8
	var shot=0
	var local=0.0
	if t<2.1:
		local=t/2.1
		var rear=race.grid[max(0,race.count-1)].pos
		eye=rear.linear_interpolate(v.pos,smoothstep(0,1,local))-f*lerp(13,8,local)+up*lerp(12,7.5,local)
		target=v.pos+f*2.5
	elif t<2.95:
		shot=1
		local=(t-2.1)/.85
		eye=v.pos+f*6+right*lerp(-4.0,3.0,local)+up*2.2
	elif t<3.8:
		shot=2
		local=(t-2.95)/.85
		eye=v.pos-f*3+right*lerp(4.8,3.4,local)+up*3.1
	else:
		shot=3
		local=(t-3.8)/.8
		eye=v.pos-f*lerp(5.0,7.0,local)-right*3.0+up*2.7
	var lateral=R.lateral(eye)
	var normal=R.normal(R.angle(eye)) if race.vale else Vector3(cos(R.angle(eye)),0,-sin(R.angle(eye)))
	var cap=6.7 if race.port else 5.5
	eye-=normal*(lateral-clamp(lateral,-cap,cap))
	eye.y=max(eye.y,R.floor_at(eye)+1.2)
	if shot!=intro_shot:
		intro_shot=shot
		print("P42 INTRO SHOT ",shot," t=",t," ticks=",race.ticks)
	camera.translation=eye
	camera.look_at(target,up)
	camera.fov=55.0
	var duration=[2.1,.85,.85,.8][shot]
	var edge=min(local,1.0-local)*duration
	cut=clamp((.11-edge)/.11,0,1)*.26
	hud.update()

func ping(rate):
	previous_cue=rate
	if not cfg.muted: sounds.cue(rate)

func save():
	if not testing and qa=="" and not cfg.store():
		print("CARZON_P21 SAVE FAILED")
		dropped=true

func configure_grid(size,staged=false):
	finish_rank=0
	coast_ticks=0
	shop.reset(self)
	orb.reset()
	aid.clear()
	skid.reset()
	effects.clear()
	var o=cfg.options
	# The real race plan is generated before geometry; the roster uses these exact models.
	race.begin(cfg.car,o.map,size,1 if qa!="" else o.laps,o.difficulty,selection_seed,free,lab.role if qa=="lab" else -1)
	R=race.R
	if staged:
		transition_loader.roster_ready=true
		transition_loader.stage("MENYIAPKAN PEMBALAP DAN SIRKUIT",.20)
		yield(get_tree(),"idle_frame")
	var map_work=valley.select_map(o.map,staged,transition_loader if staged else null)
	if map_work is GDScriptFunctionState: yield(map_work,"completed")
	markers.visible=o.map==0
	race.player.manual=bool(o.manual) and not auto_drive
	race.weather.begin(o.weather,o.climate,selection_seed)
	for c in cars:
		if not c: continue
		c.road=R
		c.visible=false
	for i in range(race.count):
		if staged:
			transition_loader.stage("MENYIAPKAN KENDARAAN %d/%d"%[i+1,race.count],.50+.36*float(i)/race.count)
			yield(get_tree(),"idle_frame")
		ensure_car(race.grid[i].variant)
		cars[race.grid[i].variant].visible=true
	valley.last_weather=-1
	cut_motion()

func close_plate():
	set_plate(plate_entry.text)

func set_plate(value):
	if state!="custom": return
	plate_entry.text=cfg.plate(value)
	cfg.kits[cfg.car].plate=plate_entry.text
	rebuild()

func select_part(key,id):
	if state!="custom": return
	if cfg.catalog.apply(key,id,cfg.kits[cfg.car],cfg.car): rebuild()

func rebuild():
	var id=cfg.car
	cars[id].hide()
	cars[id].queue_free()
	var new_car=Coach.new()
	world.add_child(new_car)
	cars[id]=new_car
	new_car.build(id,cfg.kits[id])
	new_car.road=R
	new_car.set_time(cfg.daytime,valley.tint,valley.sun_dir)
	plate_entry.text=cfg.kits[id].get("plate","CARZON")
	refresh(1.0)
	save()

func change_option(key):
	var o=cfg.options
	o[key]=(o[key]+1)%(cfg.CAPS[key]+1)
	if key=="laps": o.laps=max(1,o.laps)
	if key=="racers": o.racers=max(2,o.racers)
	if key in ["map","weather","climate"] and not testing and qa=="":
		preview_generation+=1
		preview_error=false
		if not preview_busy:
			if valley.map_ready(o.map): configure_preview()
			else:
				preview_busy=true
				call_deferred("prepare_menu_preview")
	elif key in ["weather","climate","map"]: configure_preview()
	if key=="fps": set_quality(cfg.quality)
	if key=="control": tilt_zero=Input.get_accelerometer().x
	save()

func prepare_menu_preview():
	# Keep the old valid rendered car/world while preparing new geometry,
	# but never block the menu or display a full-screen loader for a selector.
	world.render_target_update_mode=Viewport.UPDATE_DISABLED
	while true:
		var token=preview_generation
		var selected=cfg.options.map
		var began=OS.get_ticks_usec()
		var work=valley.select_map(selected,true)
		if work is GDScriptFunctionState: yield(work,"completed")
		if token!=preview_generation: continue
		if valley.map_ready(selected):
			configure_preview()
			preview_switches+=1
			print("P43 PREVIEW READY ",selected," ms=",(OS.get_ticks_usec()-began)*.001)
		else:
			preview_error=true
			print("P43 PREVIEW FAILED ",selected)
			# Recover the previous real map selection rather than expose incomplete geometry.
			cfg.options.map=0 if not race.port and not race.vale else (1 if race.port else 2)
			var recovery=valley.select_map(cfg.options.map,true)
			if recovery is GDScriptFunctionState: yield(recovery,"completed")
			configure_preview()
			preview_queued=""
		break
	world.render_target_update_mode=Viewport.UPDATE_ALWAYS
	preview_busy=false
	var action=preview_queued
	preview_queued=""
	if action!="": command(action)

func configure_preview():
	configure_grid(1)
	race.player.reset(.18 if race.port else .25)
	refresh(1.0)

func complete_result_exit(action):
	if state!="results": return
	if action=="restart":
		auto_drive=false
		start_race()
	elif testing: open_garage()
	else: request_transition("return")

func command(key):
	if initializing or transition_busy or state=="intro" or arrival<1.0 or carousel.active: return
	if state=="results" and key in ["garage","restart"] and not testing and qa=="":
		hud.request_result_exit(key)
		return
	if state=="results" and hud.result_exit!="": return
	if preview_busy and key=="back": preview_queued=""
	if preview_busy and not key in ["map","weather","climate","back"]:
		if key in ["start","restart"]: preview_queued=key
		return
	if state=="photo":
		photo.action(self,key)
		return
	if state=="garage" and key in ["prev_car","next_car"]:
		carousel.start(self,1 if key=="next_car" else -1)
		return
	if state=="garage" and key=="photo" and not orb.full and orb.mix_in==0:
		photo.open(self)
		return
	if state in ["coast","results"] and not key in ["garage","restart","pause"]: return
	if hud.pad.editing:
		if key=="back": hud.pad.request_exit(hud)
		return
	if key=="controller" and state in ["options","pause"]:
		hud.pad.begin(hud)
		return
	if key=="return_view":
		hud.faders.flush(self)
		orb.full=false
		orb.finger=-99
		return
	if key in ["farther","nearer"]:
		orb.desired=clamp(orb.desired+(.53 if key=="nearer" else -.53),-.53 if shop.editing() else -1.96,1.43)
		return
	if orb.full or orb.mix_in>0: return
	if shop.editing() and key in ["back","reset"]:
		shop.exit_shop(self)
		return
	if shop.locked() and state=="play":
		if key in ["reset","back"]: shop.leave=true
		if key!="pause": return

	if key=="studio" and state=="garage":
		studio.open()
		return
	if studio.active():
		studio.command(key)
		return
	if key in ["up","down"]:
		race.player.shift(1 if key=="up" else -1)
		return
	if key=="calibrate":
		tilt_zero=Input.get_accelerometer().x
		return
	if key=="lab":
		lab.open()
		return
	if state=="lab" or qa=="lab":
		lab.command(key)
		return
	if qa!="" or recording: return
	if key in ["pause","reset"]: print("CARZON_P21 DRIVE ",race.player.speed," ",race.player.steer," hits ",race.player.hits," gates ",race.gates," penalty ",race.penalty)
	if key in cfg.options:
		change_option(key)
		return
	if key in cfg.PARTS:
		var d=cfg.kits[cfg.car]
		var next=d.get(key,0)+1
		# Legacy cycling must update both axle fields just like a catalog selection.
		if cfg.catalog.apply(key,next if next<=cfg.PARTS[key] else (-2 if key=="height" else 0),d,cfg.car): rebuild()
		return
	if key=="graphics_defaults":
		cfg.adaptive=false
		cfg.options.fps=0
		set_quality(Quality.MEDIUM)
		save()
		return
	if key.begins_with("q") and key.length()==2:
		set_quality(int(key.substr(1)))
		save()
		return
	match key:
		"hour":
			set_time((cfg.daytime+1)%4)
			save()
		"model0","model1","model2","model3","model4","model5","model6":
			cfg.car=int(key.right(5))
			open_garage()
			save()
		"custom": change("custom")
		"defaults":
			var original=cfg.kits[cfg.car].get("legacy")
			cfg.kits[cfg.car]={"legacy":original} if original is Color else {}
			rebuild()
		"quick","explore":
			free=key=="explore"
			change("setup")
		"rotate": orb.queued=min(8,orb.queued+1)
		"start","restart":
			auto_drive=false
			start_race()
		"garage":
			if not testing and qa=="" and (state in ["play","count","coast","results"] or (state=="pause" and prev in ["intro","play","count","coast","results"])): request_transition("return")
			else: open_garage()
		"pause":
			prev=state
			change("pause")
		"options": change("options")
		"back":
			if state=="pause" and prev=="intro": intro_last_ms=OS.get_ticks_msec()
			change(prev if state=="pause" else "garage")
		"mute":
			cfg.muted=not cfg.muted
			save()
		"adaptive":
			cfg.adaptive=not cfg.adaptive
			set_quality(cfg.quality)
			save()
		"cam": mode=(mode+1)%4
		"reset":
			if state=="play":
				race.restore(0)
				aid.clear()
				skid.reset()
				effects.clear()
				cut_motion()
				message="RESET" if free else "RESET    +2 dtk"
				timer=75
				refresh(1.0)
	print("CARZON_P21 ",key," ",state," ",cfg.car," ",cfg.quality)

func _notification(what):
	if initializing or not is_inside_tree() or not hud.is_inside_tree(): return
	if what==MainLoop.NOTIFICATION_WM_FOCUS_IN or what==MainLoop.NOTIFICATION_APP_RESUMED:
		focus=true
		intro_last_ms=OS.get_ticks_msec()
	if what==MainLoop.NOTIFICATION_WM_FOCUS_OUT or what==MainLoop.NOTIFICATION_APP_PAUSED:
		focus=false
		carousel.finish(self)
		photo.finger=-99
		sounds.suspend()
		hud.pad.cancel_touches(hud)
		hud.actions.clear()
		hud.faders.flush(self)
		orb.finger=-99
		if recording: finish_film(true)
		hud.held.clear()
		studio.release_controls()
		if qa!="": stop_test(true)
		if state in ["play","count","coast"]: command("pause")
	if what==MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		if transition_busy: return
		if state=="intro":
			prev="intro"
			change("pause")
			return
		if carousel.active:
			carousel.finish(self)
			return
		if state=="photo":
			photo.action(self,"back")
			return
		if orb.full or orb.mix_in>0:
			command("return_view")
			return
		if studio.active():
			studio.back()
			return
		if recording: finish_film(true)
		elif qa!="": stop_test(true)
		elif state=="lab": lab.command("exit")
		elif state in ["pause","options","custom","setup"]: command("back")
		elif state=="garage": get_tree().quit()
		elif state=="results":
			if testing: open_garage()
			else: hud.request_result_exit("garage")
		else: command("pause")

func _input(e):
	if initializing or transition_busy or state=="intro" or arrival<1.0 or recording or not focus or carousel.active: return
	if state=="photo":
		if e is InputEventKey and e.pressed and e.scancode==KEY_ESCAPE: photo.action(self,"back")
		if e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseMotion or (e is InputEventMouseButton and e.button_index==BUTTON_LEFT):
			var drag=e is InputEventScreenDrag or e is InputEventMouseMotion
			var id=e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else -1
			photo.touch(hud,id,(e.position-hud.rect_position)/hud.k,drag or e.pressed,drag)
		return
	if studio.active():
		if e is InputEventKey:
			if e.pressed and e.scancode==KEY_ESCAPE: studio.back()
			return
		if e is InputEventScreenTouch and studio.report_dialog and studio.description.visible and studio.description.get_rect().has_point((e.position-hud.rect_position)/hud.k):
			if e.pressed:
				studio.description.grab_focus()
				if OS.has_virtual_keyboard(): OS.show_virtual_keyboard(studio.description.text)
			return
		if e is InputEventScreenTouch: studio.touch(e.index,(e.position-hud.rect_position)/hud.k,e.pressed)
		elif e is InputEventScreenDrag: studio.touch(e.index,(e.position-hud.rect_position)/hud.k,true,true)
		elif e is InputEventMouseButton and e.button_index==BUTTON_LEFT: studio.touch(-1,(e.position-hud.rect_position)/hud.k,e.pressed)
		elif e is InputEventMouseMotion and e.button_mask&BUTTON_MASK_LEFT: studio.touch(-1,(e.position-hud.rect_position)/hud.k,true,true)
		return
	# Only the native plate editor needs mouse emulation on Android.
	if state=="custom" and (e is InputEventScreenTouch or e is InputEventScreenDrag):
		var point=(e.position-hud.rect_position)/hud.k
		if e is InputEventScreenTouch and e.pressed and picker_touch<0:
			if plate_entry.get_rect().has_point(point): picker_touch=e.index
		if e.index==picker_touch:
			var mouse
			if e is InputEventScreenTouch:
				mouse=InputEventMouseButton.new()
				mouse.button_index=BUTTON_LEFT
				mouse.pressed=e.pressed
				if not e.pressed: picker_touch=-1
			else:
				mouse=InputEventMouseMotion.new()
				mouse.button_mask=BUTTON_MASK_LEFT
				mouse.relative=e.relative
			mouse.position=e.position
			mouse.global_position=e.position
			Input.parse_input_event(mouse)
			get_tree().set_input_as_handled()
			return
	if state=="custom" and e is InputEventKey and plate_entry.has_focus(): return
	if e is InputEventScreenTouch: hud.touch(e.index,e.position,e.pressed)
	elif e is InputEventScreenDrag: hud.touch(e.index,e.position,true,true)
	elif e is InputEventMouseButton and e.button_index==BUTTON_LEFT: hud.touch(-1,e.position,e.pressed)
	elif e is InputEventMouseMotion and e.button_mask&BUTTON_MASK_LEFT: hud.touch(-1,e.position,true,true)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.scancode==KEY_ESCAPE: _notification(MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST)
		if qa!="": return
		if e.scancode==KEY_P: capture("drive")
		if state=="garage":
			match e.scancode:
				KEY_V: start_film()
				KEY_T: begin_test("profiles",Quality.TIERS)
				KEY_Y: begin_test("pressure",[3,4])
				KEY_B: begin_test("soak",[cfg.quality])
				KEY_J:
					var probe=preload("res://race.gd").new()
					probe.begin(0)
					probe.progress(0,1.75,0)
					probe.progress(0,0,0)
					print("CARZON_P21 SKIP rejected=",probe.invalid," gates=",probe.gates," finish=",probe.times[0])
				KEY_F:
					auto_drive=true
					start_race()
				KEY_ENTER: command("start")
		elif state=="play":
			if e.scancode==KEY_R: command("reset")
			if e.scancode==KEY_C: command("cam")
			if e.scancode==KEY_E: command("up")
			if e.scancode==KEY_Q: command("down")

func _physics_process(_dt):
	if not focus: return
	if studio.active():
		studio.physics(_dt)
		return
	if state=="count":
		countdown-=1
		if countdown==0:
			change("play")
			ping(1.52)
			message="MULAI"
			timer=43
		elif countdown%60==0: ping(0.9)
		return
	if state in ["coast","results"]:
		for i in range(race.count): poses[i].remember(race.grid[i])
		race.step(Vector3.ZERO)
		sample_surfaces()
		if state=="coast":
			coast_ticks+=1
			if coast_ticks==222: change("results")
		return
	if state!="play" or lock_pose: return
	if free and race.port and qa=="" and not recording and not auto_drive:
		if not shop.locked(): shop.approach(self)
		if shop.locked():
			for i in range(race.count): poses[i].remember(race.grid[i])
			shop.step(self)
			return
	if qa!="" and not shot and race.ticks==150:
		lock_pose=true
		return
	timer-=1
	if timer<=0: message=""
	var old=race.gates[0]
	for i in range(race.count): poses[i].remember(race.grid[i])
	if qa=="lab": lab.before_step()
	var axes=race.player.test_inputs() if auto_drive else hud.axes()
	if not auto_drive:
		if shop.inhibit and (axes.x>0 or axes.y>0): shop.inhibit=false
		var assist=0 if shop.inhibit or shop.state in ["opening","ready"] else cfg.options.assist
		axes=aid.apply(race,axes,hud.held.values().has("drift") or Input.is_key_pressed(KEY_SPACE),assist)
		# The lever suspends Auto Gas propulsion. Keep its visual request only.
		race.player.drift_load=[0,.60,.82,1.0][assist] if race.player.handbrake else 0.0
		if shop.state in ["opening","ready"] and shop.frame.xform_inv(race.player.pos).z<3.40 and race.player.speed>=0: axes.x=0
	if qa=="lab" and lab.selection==6: axes=lab.lighthouse_inputs(race,axes)
	if qa=="lab" and lab.selection==10: axes=lab.free_inputs(race,axes)
	if qa=="lab" and lab.selection==8: axes=lab.rival_inputs(race,axes)
	race.step(axes)
	sample_surfaces()
	if race.invalid:
		if qa=="lab":
			lab.finish("INVALID ROUTE")
			return
		if qa!="":
			stop_test(true)
			return
		race.restore(0)
		cut_motion()
		race.invalid=false
		timer=80
		message="KEMBALI KE GERBANG    +2 dtk"
	if race.gates[0]!=old:
		if race.times[0]>0:
			ping(1.7)
			print("CARZON_P21 FINISH ",cfg.car," ",race.times," CP ",race.gates," auto ",auto_drive)
			if qa!="":
				if qa=="lab": lab.lap_done()
				laps+=1
				contacts+=race.touches
				impacts+=race.player.hits
				start_race(true)
			else:
				if not auto_drive and cfg.improve(race.times[0]):
					record=true
					save()
				finish_rank=race.rank_of(0)
				change("coast")
		else:
			ping(1.21)
			timer=55
			message="CP %02d    /    %s" % [1+(race.gates[0]-1)%race.SECTORS,race.clock(race.split)]

func sample_surfaces():
	for i in range(race.count):
		var unit=race.grid[i]
		if i==0 or (unit.pos.distance_squared_to(camera.translation)<4096):
			effects.sample(unit,i,race.weather.values,feature_quality)
	skid.sample(race.player,race.weather.values)

func refresh(dt):
	var garage=state in ["garage","options","lab","custom","setup","photo"]
	if garage:
		orb.tick(dt,shop.editing())
		if shop.editing(): shop.panel=min(1.0,shop.panel+dt*2.6)
	var snap=lock_pose or snap_camera or mode!=previous_mode or garage or dt>=.5
	previous_mode=mode
	snap_camera=false
	blend=1.0 if snap or not interpolation or recording else clamp(Engine.get_physics_interpolation_fraction(),0,1)
	var v=race.player if blend==1.0 else player_pose.sample(race.player,blend)
	var f=v.forward()
	var right=Vector3(-f.z,0,f.x)
	var up=Vector3.UP
	var eye
	var target
	var fov
	if garage:
		if not carousel.active and state!="photo" and not orb.full and orb.mix_in==0 and not orb.queued: orbit+=min(dt,0.033)
		var a=orb.turn-0.81-0.16*sin(orbit*0.41)
		var toward=f*cos(a)+right*sin(a)
		eye=v.pos+toward*7.28+up*1.86
		target=v.pos+up*0.68+toward.cross(up).normalized()*1.62
		fov=35.0
		# Keep the car within the garage frame on tablets and 16:9 screens.
		if screen.aspect()<2.0:
			fov=rad2deg(2.0*atan(tan(deg2rad(17.5))*2.0/screen.aspect()))
		if state=="custom":
			var sliders=hud.faders
			sliders.tick(dt,hud.category=="height")
			if not shop.locked():
				eye-=toward*sliders.custom_zoom
	else:
		var speed=abs(v.speed)
		var path=f+up*v.pitch
		eye=v.pos-path*((6.55 if mode==0 else 8.25)+speed*0.017)+up*(2.10 if mode==0 else 3.85)
		var sweep=0.0
		if mode==0 and state in ["coast","results"]:
			# Arc from chase to the front quarter. Swing inwards from the
			# right-hand cooldown lane, high enough to clear nearby opponents.
			sweep=smoothstep(.0,205.0,float(coast_ticks))
			var turn=sweep*2.67
			eye=v.pos-(path*cos(turn)+right*sin(turn))*lerp(6.55+speed*.017,5.8,sweep)
			eye+=up*(2.1+sin(turn)*1.33)
		var t=R.angle(eye)
		var lateral=R.lateral(eye)
		var cap=8.3 if race.port else 6.2
		if not free or race.vale: eye-=(R.normal(t) if race.vale else Vector3(cos(t),0,-sin(t)))*(lateral-clamp(lateral,-cap,cap))
		eye.y=max(eye.y,R.floor_at(eye)+1.24)
		target=v.pos+path*4.7-up*(0.32 if mode==0 else 1.4)
		fov=(53.0 if mode==0 else 56.0)+speed*0.18
		if sweep>0:
			target=target.linear_interpolate(v.pos+up*.71+(v.pos-eye).cross(up).normalized()*-1.35,sweep)
			fov=lerp(fov,43.0,sweep)
		if screen.aspect()<1.65:
			fov=rad2deg(2.0*atan(tan(deg2rad(fov*0.5))*1.65/screen.aspect()))
		eye+=right*v.impact*0.059*sin(race.ticks*2.15)
		if mode!=0:
			var h=Coach.SEAT[cfg.car]+cars[cfg.car].body.translation.y
			var extent=cars[cfg.car].extent
			var off=[Vector3.ZERO,Vector3(-.318,h,-.045),Vector3(0,h-.055,-extent*.51),Vector3(0,.546,-extent-.24)][mode]
			eye=v.pos+right*off.x+up*off.y-path*off.z
			target=eye+path*18-up*(.74 if mode==1 else .49)
			fov=76 if mode==1 else 66
			snap=true
	if shop.locked() or (garage and orb.mix_in>0):
		var view=shop.camera(self,[eye,target,fov]) if shop.locked() else orb.preview(self,v,eye,target,fov)
		eye=view[0]
		target=view[1]
		fov=view[2]
		snap=true
	if state=="custom":
		var framing=hud.faders.fit_view(self,eye,v)
		var weight=smoothstep(.0,1.0,shop.panel) if shop.editing() else 1.0
		target=target.linear_interpolate(framing[0],weight)
		fov=lerp(float(fov),float(framing[1]),weight)
	if state=="photo":
		var pose=photo.camera(self,v)
		eye=pose[0]
		target=pose[1]
		fov=pose[2]
	if photo.transition<1.0 and (state=="photo" or (state=="garage" and photo.exiting)):
		photo.transition=min(1.0,photo.transition+dt*3.5)
		var t=smoothstep(0,1,photo.transition)
		eye=photo.source_eye.linear_interpolate(eye,t)
		target=photo.source_aim.linear_interpolate(target,t)
		fov=lerp(photo.source_fov,float(fov),t)
	camera.translation=eye if snap else camera.translation.linear_interpolate(eye,1.0-exp(-dt*18.0))
	if race.port and free and not garage and not shop.locked() and mode==0:
		camera.translation=R.PLAN.garage_eye(v.pos,camera.translation)
	camera.look_at(target,up)
	camera.fov=fov if snap else lerp(camera.fov,fov,1.0-exp(-dt*9.0))
	for i in range(race.count):
		var unit=race.grid[i]
		var model=cars[unit.variant]
		views[i]=unit if blend==1.0 else poses[i].sample(unit,blend)
		model.visible=i==0 or (not garage and unit.pos.distance_squared_to(camera.translation)<90000)
		if model.visible:
			var inside=i==0 and not garage and mode==1 and not shop.locked()
			model.sync(views[i],camera.translation,feature_quality,driver=="GLES3",i>0,race.player if inside else null)
			if inside:
				# Follow the seat after the suspension settles, including the bump stops.
				camera.translation=model.body.to_global(Vector3(-.318,Coach.SEAT[unit.variant],-.045))
			model.shade.visible=mode==0 or i>0 or garage or shop.locked()
		if i==0 and model.glow: model.preview(state=="custom" and preview_neon)
		model.glass.set_shader_param("inside",i==0 and not garage and mode==1 and not shop.locked())
	if carousel.active: carousel.tick(self,dt)
	var beacon=valley.beacon
	var lead=race.leader()
	var dark=cfg.daytime>=2 or race.weather.values[1]>.55 or (race.port and R.tunnel(R.angle(v.pos)))
	valley.asphalt.set_shader_param("low_beams",dark)
	if dark:
		beacon.follow(race,v,views[lead],dt,not garage and not race.port and not race.vale)
		valley.asphalt.set_shader_param("focus_point",beacon.aim if not race.port and not race.vale else Vector3.ZERO)
		for i in range(race.count):
			cars[views[i].variant].paint.set_shader_param("beacon",0.0 if race.port or race.vale else 1.0-smoothstep(1.2,6.5,beacon.aim.distance_to(views[i].pos)))
		valley.asphalt.set_shader_param("car_a",Plane(v.pos.x,v.pos.z,f.x,f.z))
		var opponent=views[1]
		var direction=opponent.forward()
		valley.asphalt.set_shader_param("car_b",Plane(opponent.pos.x,opponent.pos.z,direction.x,direction.z) if race.count>1 and not garage else Plane(0,0,0,0))
	if qa=="lab" and state=="play" and lab.row.has("tracking") and not lab.report.partial.empty():
		lab.track_beacon()
		if lock_pose and lab.selection==5: lab.inspection_view()
	valley.update_lod(camera.translation,feature_quality)
	valley.atmosphere(race.weather,camera.translation,-camera.transform.basis.z,feature_quality,race.port and (R.tunnel(R.angle(v.pos)) or R.PLAN.inside(camera.translation) or (shop.locked() and shop.frame.xform_inv(camera.translation).z<0)),race.ticks/60.0)
	if race.port: valley.port.update(camera.translation,feature_quality,(race.gates[0]+1)%14,free,valley.tint,cfg.daytime)
	elif race.vale: valley.vale.select(-1 if free else (race.gates[0]+1)%race.SECTORS)
	else: markers.select(race.gates[0]+1)

func advance_arrival(dt):
	if arrival>=1: return
	arrival_age+=min(dt,.10)
	arrival=min(1.0,arrival_age/1.35)
	var v=race.player
	var distance=arrival_length*(1-smoothstep(0,1,arrival))
	v.pos=arrival_pos-v.forward()*distance
	v.pos.y=R.floor_at(v.pos)
	v.wheel_radians=-distance/.345
	v.speed=arrival_length/1.35*sin(PI*arrival)
	if arrival>=1:
		v.pos=arrival_pos
		v.speed=0
		hud.animate_menu()
		print("P41 BOOT arrival interactive ms=",OS.get_ticks_msec()-startup_host.start_ticks)

func _process(dt):
	if initializing: return
	if state=="intro" and focus:
		var now=OS.get_ticks_msec()
		intro_age+=max(0.0,float(now-intro_last_ms)/1000.0)
		intro_last_ms=now
		if intro_age>=P42_INTRO_DURATION:
			change("count")
			countdown=180
			cut=.10
			ping(.9)
			refresh(1.0)
		else: intro_camera(intro_age)
	if arrival<1 and focus: advance_arrival(dt)
	hud.animate_tick(dt)
	if recording:
		dt=.05
		if film_index in [231,415,505,648]: mode=1-mode
		for _i in range(3): _physics_process(1.0/60)
	cut=max(0,cut-dt)
	if screen!=get_viewport().size:
		if qa=="lab": lab.finish("RESIZED")
		resize()
	if studio.active(): studio.tick(dt)
	elif state in ["garage","play","count","setup","custom","coast","results","photo"] and focus and not preview_busy: refresh(dt)
	if state in ["play","coast","results"] and focus: update_dust(dt)
	sounds.sync(race.player,cfg.muted or not focus or not state in ["play","count","coast","results"],race,cfg.options.volume)
	if qa=="lab": lab.tick()
	elif qa!="": sample()
	if state=="play" and cfg.adaptive and not recording and focus:
		adapt(dt)
	hud.update()
	if recording: record_frame()

# 2 s windows. Decline only under sustained pressure, never on a lone long frame.
# Require three clean windows to recover. Resolution is fixed unless opted in.
func adapt(dt):
	if not cfg.adaptive or state!="play" or dt<=0.0: return
	window+=min(dt,.25)
	frames+=1
	cooldown=max(0.0,cooldown-dt)
	# Adaptive is opt-in. A high refresh request alone does not raise
	# the pressure threshold above this profile's sustainable goal.
	var goal=max(1,min(Engine.target_fps if Engine.target_fps>0 else Quality.CAPS[cfg.quality],Quality.CAPS[cfg.quality]))
	if dt*goal>1.12: slow_frames+=1
	if window<1.999: return
	var ratio=frames/window/goal
	var pressure=slow_frames>frames*.20 and ratio<.951
	stable_windows=stable_windows+1 if ratio>.989 and slow_frames<=frames*.03 else 0
	var old=zoom
	if cooldown<.001:
		if pressure: zoom=max(Quality.floor_for(cfg.quality),zoom-(.10 if ratio<.8 else .05))
		elif stable_windows>=3: zoom=min(1.0,zoom+.05)
	if abs(zoom-old)>.001:
		cooldown=4.0 if pressure else 8.0
		stable_windows=0
		if Quality.effective(screen,cfg.quality,driver,OS.get_name(),true,zoom).size!=world.size:
			var started=OS.get_ticks_usec()
			resize("pressure" if pressure else "recovery")
			if qa=="lab": lab.resized(pressure,ratio,started)
	window=0.0
	frames=0
	slow_frames=0

func capture(label):
	yield(VisualServer,"frame_post_draw")
	if not focus: return
	var img=get_viewport().get_texture().get_data()
	img.flip_y()
	print("CARZON_P21 CAPTURE ",label," ",img.save_png("user://"+label+".png"))

func begin_test(kind,tiers):
	qa=kind
	queue=tiers.duplicate()
	saved=[cfg.quality,cfg.car,cfg.adaptive]
	cfg.adaptive=false
	cfg.car=0
	auto_drive=true
	reports=[]
	metrics.duration=600000000 if kind=="soak" else (15000000 if kind=="pressure" else 36000000)
	next_test()

func next_test():
	shot=false
	lock_pose=false
	laps=0
	contacts=0
	impacts=0
	set_quality(queue.pop_front())
	if qa=="pressure": apply_cap(120)
	capture_started=OS.get_ticks_usec()
	start_race(true)
	metrics.begin(OS.get_ticks_usec())
	print("CARZON_P21 RUN ",qa," ",driver," ",cfg.quality)

func test_fraction():
	return float(metrics.elapsed)/metrics.duration

func stop_test(interrupted):
	if qa=="lab":
		lab.finish("INTERRUPTED" if not focus else "CANCELLED")
		return
	if interrupted: metrics.interrupt("Interrupted")
	print("CARZON_P21 ",qa," ",("CANCEL" if interrupted else "DONE"))
	qa=""
	lock_pose=false
	cfg.adaptive=saved[2]
	cfg.car=saved[1]
	set_quality(saved[0])
	open_garage()

func sample():
	var now=OS.get_ticks_usec()
	if lock_pose and not shot:
		shot=true
		if focus and qa=="profiles": capture("r4-"+qa+str(cfg.quality))
		print("CARZON_P21 POSE ",race.ticks," ",camera.translation)
		lock_pose=false
	metrics.tick(now)
	if metrics.active: return
	if metrics.result.empty():
		stop_test(true)
		return
	var row=metrics.result.duplicate()
	row.driver=driver
	row.tier=cfg.quality
	row.cap=Engine.target_fps
	row.fxaa=world.fxaa
	row.msaa=world.msaa
	row.pose_tick=150
	row.render=str(world.size)
	row.laps=laps
	row.contacts=contacts+race.touches
	row.hits=impacts+race.player.hits
	reports.append(row)
	var file=File.new()
	if file.open("user://r2-"+qa+".json",File.WRITE)==OK:
		file.store_string(JSON.print(reports))
		file.close()
	print("CARZON_P21 SAMPLE ",JSON.print(row))
	if queue.empty(): stop_test(false)
	else: next_test()

# Offline device footage: only the local CARZON viewport, never the system screen.
# A fixed three physics ticks per captured frame decouples encoding cost from gameplay.
func start_film():
	if not focus or qa!="" or state!="garage" or recording: return
	if film.file_exists("user://drive2104.frames"): return
	if film.open("user://drive2104.frames",File.WRITE)!=OK: return
	if trace.open("user://drive2104.csv",File.WRITE)!=OK:
		film.close()
		return
	trace.store_line("frame,rpm,speed,gas,slip,hits,gear,state,cue")
	recording=true
	auto_drive=true
	film_index=0
	end_frames=0
	set_physics_process(false)
	start_race()
	print("CARZON_P21 FILM BEGIN ",driver," ",cfg.quality," ",cfg.car)

func record_frame():
	yield(VisualServer,"frame_post_draw")
	if not recording or not focus: return
	var img=get_viewport().get_texture().get_data()
	img.flip_y()
	img.resize(960,432,Image.INTERPOLATE_BILINEAR)
	img.convert(Image.FORMAT_RGB8)
	film.store_buffer(img.save_png_to_buffer())
	var v=race.player
	trace.store_line("%d,%.4f,%.4f,%.4f,%.4f,%d,%d,%s,%.3f" % [film_index,v.rpm(),v.speed,v.throttle,v.slip,v.hits,v.gear(),state,previous_cue])
	previous_cue=0.0
	film_index+=1
	if state=="results": end_frames+=1
	if film_index%100==0: print("CARZON_P21 FILM ",film_index)
	if film.get_error()!=OK or film_index>=1100: finish_film(true)
	elif end_frames>=36: finish_film(false)

func finish_film(cancelled):
	recording=false
	film.close()
	trace.close()
	set_physics_process(true)
	print("CARZON_P21 FILM ",("CANCEL" if cancelled else "DONE")," ",film_index)
	if cancelled: open_garage()
