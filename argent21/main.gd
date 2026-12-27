extends Node
const R=preload("res://road.gd")
const Coach=preload("res://coach.gd")
var cfg=preload("res://profile.gd").new()
var race=preload("res://race.gd").new()
var valley=preload("res://valley.gd").new()
var markers=preload("res://markers.gd").new()
var hud=preload("res://hud.gd").new()
var sounds=preload("res://sounds.gd").new()
var metrics=preload("res://metrics.gd").new()
var lab=preload("res://lab.gd").new()
var camera=Camera.new()
var world=Viewport.new()
var output=TextureRect.new()
var cars=[Coach.new(),Coach.new(),Coach.new()]
var driver=""
var screen=Vector2.ZERO
var state="garage"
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
var dust=[]
var cursor=0
var testing=false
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
const HEIGHTS=[540,630,675,765,900]
const CAPS=[30,30,60,60,60]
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
	snap_camera=true



func _ready():
	get_tree().set_quit_on_go_back(false)
	driver=OS.get_video_driver_name(OS.get_current_video_driver())
	if not testing: cfg.load_settings()
	world.own_world=true
	world.hdr=false
	world.render_target_v_flip=true
	world.render_target_update_mode=Viewport.UPDATE_ALWAYS
	add_child(world)
	world.add_child(valley)
	world.add_child(markers)
	for i in range(cars.size()):
		world.add_child(cars[i])
		cars[i].build(i)
	world.add_child(camera)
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
	add_child(sounds)
	pool_dust()
	set_time(cfg.daytime)
	set_quality(cfg.quality)
	open_garage()
	print("CARZON_P21 READY ",driver," ",screen," ",world.size)

func set_time(hour):
	cfg.daytime=int(clamp(hour,0,3))
	valley.set_time(cfg.daytime)
	valley.configure(driver,cfg.quality)
	markers.cloth.set_shader_param("tint",valley.tint)
	for model in cars: model.set_time(cfg.daytime,valley.tint,valley.sun_dir)
	hud.update()

func set_quality(level):
	cfg.quality=int(clamp(level,0,4))
	Engine.target_fps=CAPS[cfg.quality]
	zoom=1.0
	frames=0
	window=0
	stable_windows=0
	slow_frames=0
	cooldown=0.0
	world.msaa=Viewport.MSAA_2X if level==4 and driver=="GLES2" else Viewport.MSAA_DISABLED
	world.fxaa=driver=="GLES3"
	output.texture.flags=Texture.FLAG_FILTER
	markers.quality(level)
	valley.configure(driver,cfg.quality)
	resize()

func resize():
	screen=get_viewport().size
	var h=round(min(screen.y,HEIGHTS[cfg.quality]*zoom))
	var desired=Vector2(round(h*screen.x/max(1,screen.y)),h)
	if desired!=world.size: world.size=desired
	output.rect_size=screen
	hud.layout()

func pool_dust():
	var shape=QuadMesh.new()
	var mat=SpatialMaterial.new()
	mat.flags_unshaded=true
	mat.flags_transparent=true
	mat.params_billboard_mode=SpatialMaterial.BILLBOARD_ENABLED
	mat.albedo_texture=preload("res://art/shade.png")
	mat.albedo_color=Color(1,1,1,0.19)
	shape.material=mat
	for i in range(18):
		var puff=MeshInstance.new()
		puff.mesh=shape
		puff.visible=false
		world.add_child(puff)
		dust.append(puff)

func update_dust(dt):
	for puff in dust:
		if puff.visible:
			puff.translation.y+=dt*0.67
			puff.scale+=Vector3.ONE*dt*0.85
			if puff.scale.x>0.74: puff.visible=false
	var v=race.player
	if cfg.quality>=1 and (v.slip>0.32 or (abs(R.lateral(v.pos))>3.98 and abs(v.speed)>8)):
		var p=dust[cursor]
		cursor=(cursor+1)%dust.size()
		p.translation=cars[cfg.car].to_global(Vector3(0.83 if cursor%2==0 else -0.83,0.16,1.52))
		p.scale=Vector3.ONE*0.18
		p.visible=true



func change(next):
	cut_motion()
	state=next
	hud.held.clear()
	hud.zones.clear()
	hud.update()

func open_garage():
	change("garage")
	race.begin(cfg.car)
	race.player.reset(0.25)
	orbit=0
	auto_drive=false
	mode=0
	refresh(1.0)

func start_race(instant=false):
	race.begin(cfg.car)
	record=false
	message=""
	timer=0
	countdown=0 if instant else 180
	change("play" if instant else "count")
	cut=0.0 if instant else 0.32
	if not instant: ping(0.9)
	for puff in dust: puff.visible=false
	refresh(1.0)

func ping(rate):
	previous_cue=rate
	if not cfg.muted: sounds.cue(rate)

func save():
	if not testing and qa=="" and not cfg.store():
		print("CARZON_P21 SAVE FAILED")
		dropped=true

func command(key):
	if key=="lab":
		lab.open()
		return
	if state=="lab" or qa=="lab":
		lab.command(key)
		return
	if qa!="" or recording: return
	if key in ["pause","reset"]: print("CARZON_P21 DRIVE ",race.player.speed," ",race.player.steer," hits ",race.player.hits," gates ",race.gates," penalty ",race.penalty)
	if key.begins_with("q"):
		set_quality(int(key.substr(1)))
		save()
		return
	match key:
		"hour":
			set_time((cfg.daytime+1)%4)
			save()
		"model0","model1","model2":
			cfg.car=int(key.right(5))
			open_garage()
			save()
		"start","restart":
			auto_drive=false
			start_race()
		"garage": open_garage()
		"pause":
			prev=state
			change("pause")
		"options": change("options")
		"back": change(prev if state=="pause" else "garage")
		"mute":
			cfg.muted=not cfg.muted
			save()
		"adaptive":
			cfg.adaptive=not cfg.adaptive
			set_quality(cfg.quality)
			save()
		"cam": mode=1-mode
		"reset":
			if state=="play":
				race.restore(0)
				cut_motion()
				message="RESET    +2 dtk"
				timer=75
				refresh(1.0)
	print("CARZON_P21 ",key," ",state," ",cfg.car," ",cfg.quality)

func _notification(what):
	if not is_inside_tree() or not hud.is_inside_tree(): return
	if what==MainLoop.NOTIFICATION_WM_FOCUS_IN or what==MainLoop.NOTIFICATION_APP_RESUMED: focus=true
	if what==MainLoop.NOTIFICATION_WM_FOCUS_OUT or what==MainLoop.NOTIFICATION_APP_PAUSED:
		focus=false
		if recording: finish_film(true)
		hud.held.clear()
		if qa!="": stop_test(true)
		if state in ["play","count"]: command("pause")
	if what==MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		if recording: finish_film(true)
		elif qa!="": stop_test(true)
		elif state=="lab": lab.command("exit")
		elif state in ["pause","options"]: command("back")
		elif state=="garage": get_tree().quit()
		elif state=="results": open_garage()
		else: command("pause")

func _input(e):
	if recording or not focus: return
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
				KEY_T: begin_test("profiles",[0,1,2,3,4])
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

func _physics_process(_dt):
	if state=="count":
		countdown-=1
		if countdown==0:
			state="play"
			ping(1.52)
			message="MULAI"
			timer=43
		elif countdown%60==0: ping(0.9)
		return
	if state!="play" or lock_pose: return
	if qa!="" and not shot and race.ticks==150:
		lock_pose=true
		return
	timer-=1
	if timer<=0: message=""
	var old=race.gates[0]
	player_pose.remember(race.player)
	cpu_pose.remember(race.cpu)
	if qa=="lab": lab.before_step()
	var axes=race.player.test_inputs() if auto_drive else hud.axes()
	if qa=="lab" and lab.selection==6: axes=lab.lighthouse_inputs(race,axes)
	race.step(axes)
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
				laps+=1
				contacts+=race.touches
				impacts+=race.player.hits
				start_race(true)
			else:
				if not auto_drive and (cfg.best[cfg.car]==0 or race.times[0]<cfg.best[cfg.car]):
					record=true
					cfg.best[cfg.car]=race.times[0]
					save()
				change("results")
		else:
			ping(1.21)
			timer=55
			message="CP 0%d    /    %s" % [race.gates[0],race.clock(race.split)]

func refresh(dt):
	var garage=state=="garage" or state=="options" or state=="lab"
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
		orbit+=min(dt,0.033)
		var a=-0.81-0.16*sin(orbit*0.41)
		var toward=f*cos(a)+right*sin(a)
		eye=v.pos+toward*7.28+up*1.86
		target=v.pos+up*0.68+toward.cross(up).normalized()*1.62
		fov=35.0
		# Keep the car within the garage frame on tablets and 16:9 screens.
		if screen.aspect()<2.0:
			fov=rad2deg(2.0*atan(tan(deg2rad(17.5))*2.0/screen.aspect()))
	else:
		var speed=abs(v.speed)
		var path=f+up*v.pitch
		eye=v.pos-path*((6.55 if mode==0 else 8.25)+speed*0.017)+up*(2.10 if mode==0 else 3.85)
		var t=R.angle(eye)
		var lateral=R.lateral(eye)
		eye-=Vector3(cos(t),0,-sin(t))*(lateral-clamp(lateral,-6.2,6.2))
		eye.y=max(eye.y,R.floor_at(eye)+1.24)
		target=v.pos+path*4.7-up*(0.32 if mode==0 else 1.4)
		fov=(53.0 if mode==0 else 56.0)+speed*0.18
		if screen.aspect()<1.65:
			fov=rad2deg(2.0*atan(tan(deg2rad(fov*0.5))*1.65/screen.aspect()))
		eye+=right*v.impact*0.059*sin(race.ticks*2.15)
	camera.translation=eye if snap else camera.translation.linear_interpolate(eye,1.0-exp(-dt*18.0))
	camera.look_at(target,up)
	camera.fov=fov if snap else lerp(camera.fov,fov,1.0-exp(-dt*9.0))
	cars[cfg.car].visible=true
	cars[cfg.car].sync(v,camera.translation,cfg.quality,driver=="GLES3")
	var enemy=cars[race.cpu.variant]
	cars[3-cfg.car-race.cpu.variant].visible=false
	enemy.visible=not garage and race.times[1]==0
	var opponent=race.cpu if blend==1.0 else cpu_pose.sample(race.cpu,blend)
	if enemy.visible: enemy.sync(opponent,camera.translation,cfg.quality,driver=="GLES3")
	if cfg.daytime>=2:
		var beacon=valley.beacon
		beacon.follow(race,v,opponent,dt,not garage)
		valley.asphalt.set_shader_param("focus_point",beacon.aim)
		cars[cfg.car].paint.set_shader_param("beacon",1.0-smoothstep(1.2,6.5,beacon.aim.distance_to(v.pos)))
		if enemy.visible: enemy.paint.set_shader_param("beacon",1.0-smoothstep(1.2,6.5,beacon.aim.distance_to(opponent.pos)))
		valley.asphalt.set_shader_param("car_a",Plane(v.pos.x,v.pos.z,f.x,f.z))
		var direction=opponent.forward()
		valley.asphalt.set_shader_param("car_b",Plane(opponent.pos.x,opponent.pos.z,direction.x,direction.z) if enemy.visible else Plane(0,0,0,0))
	if qa=="lab" and state=="play" and lab.row.has("tracking") and not lab.report.partial.empty():
		lab.track_beacon()
		if lock_pose and lab.selection==5: lab.inspection_view()
	valley.update_lod(camera.translation,cfg.quality)
	markers.select(race.gates[0]+1)

func _process(dt):
	if recording:
		dt=.05
		if film_index in [231,415,505,648]: mode=1-mode
		for _i in range(3): _physics_process(1.0/60)
	cut=max(0,cut-dt)
	if screen!=get_viewport().size:
		if qa=="lab": lab.finish("RESIZED")
		resize()
	if state in ["garage","play","count"]: refresh(dt)
	if state=="play": update_dust(dt)
	sounds.sync(race.player,cfg.muted or not state in ["play","count"])
	if qa=="lab": lab.tick()
	elif qa!="": sample()
	if state=="play" and cfg.adaptive and not recording:
		adapt(dt)
	hud.update()
	if recording: record_frame()

# 2 s windows. Decline only under sustained pressure, never on a lone long frame.
# Require three clean windows to recover. Resolution is fixed unless opted in.
func adapt(dt):
	window+=dt
	frames+=1
	cooldown=max(0.0,cooldown-dt)
	if dt*Engine.target_fps>1.12: slow_frames+=1
	if window<1.999: return
	var ratio=frames/window/Engine.target_fps
	var pressure=slow_frames>frames*.20 and ratio<.951
	stable_windows=stable_windows+1 if ratio>.989 and slow_frames<=frames*.03 else 0
	var old=zoom
	if cooldown<.001:
		if pressure: zoom=max(.84 if cfg.quality<=1 else .70,zoom-(.15 if ratio<.8 else .075))
		elif stable_windows>=3: zoom=min(1.0,zoom+.075)
	if abs(zoom-old)>.001:
		cooldown=4.0 if pressure else 6.0
		stable_windows=0
		if round(min(screen.y,HEIGHTS[cfg.quality]*zoom))!=world.size.y:
			var started=OS.get_ticks_usec()
			resize()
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
	if qa=="pressure": Engine.target_fps=120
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
