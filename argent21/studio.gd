extends Node
const Store=preload("res://inspector_store.gd")
const Collision=preload("res://inspector_collision.gd")
const Lake=preload("res://road.gd")
const Port=preload("res://velora.gd")
const Climate=preload("res://climate.gd")
const SPEEDS=[2.0,5.0,10.0,25.0,50.0]
const SPEED_NAMES=["PRECISION","SLOW","NORMAL","FAST","SURVEY"]
const VERSION="0.16.0-p44"
var g
var store=Store.new()
var collisions=Collision.new()
var weather=Climate.new()
var map_id=0
var hour=1
var weather_id=0
var quality=2
var saved={}
var body
var pitch=0.0
var yaw=0.0
var speed_id=2
var sensitivity=1.0
var fov=70.0
var velocity=Vector3.ZERO
var move=Vector2.ZERO
var look=Vector2.ZERO
var touch_positions={}
var invert_y=false
var export_worker=null
var zip_path=""
var zip_info=""
var pending_location={}
var fingers={}
var hud_hidden=false
var settings=false
var report_dialog=false
var gallery=false
var report_index=0
var reports=[]
var detail_id=""
var detail_data={}
var confirm_delete=false
var overlay=false
var selection={}
var category=0
var priority=1
var description=TextEdit.new()
var report_page=0
var status=""
var status_seconds=0.0
var capturing=false
var capture_generation=0
var preview=null
var latest_path=""
var avg_fps=0.0
var pick_pending=false
var safe_position=Vector3.ZERO
var bridge=null
func _ready():
	if Engine.has_singleton("CarzonLab"): bridge=Engine.get_singleton("CarzonLab")
	description.wrap_enabled=true
	description.add_stylebox_override("normal",g.hud.style(g.hud.TILE,g.hud.SOFT))
	description.add_stylebox_override("focus",g.hud.style(g.hud.TILE,g.hud.TEAL))
	description.add_color_override("font_color",g.hud.MILK)
	description.visible=false
	description.add_font_override("font",g.hud.face(12,false))
	g.hud.add_child(description)
func _exit_tree():
	if export_worker: export_worker.wait_to_finish()
func active(): return g.state in ["studio","inspect"]
func open():
	if OS.has_feature("player_edition"): return
	if g.qa!="" or g.recording: return
	map_id=g.cfg.options.map
	hour=g.cfg.daytime
	weather_id=g.cfg.options.weather
	quality=g.cfg.quality
	gallery=false
	detail_id=""
	preview=null
	g.change("studio")
func enter():
	if g.state!="studio": return
	saved={"map":g.cfg.options.map,"daytime":g.cfg.daytime,"quality":g.cfg.quality,"adaptive":g.cfg.adaptive,"msaa":g.world.msaa}
	g.change("inspect")
	g.valley.select_map(map_id)
	g.markers.visible=false
	for c in g.cars:
		if c: c.visible=false
	g.effects.clear()
	g.valley.asphalt.set_shader_param("low_beams",false)
	g.valley.asphalt.set_shader_param("focus_point",Vector3.ZERO)
	g.cfg.adaptive=false
	weather.begin(weather_id,0,0)
	g.set_time(hour)
	g.set_quality(quality)
	body=KinematicBody.new()
	body.name="InspectionCameraBody"
	body.collision_layer=0
	body.collision_mask=Collision.LAYER
	var sphere=SphereShape.new()
	sphere.radius=.28
	var col=CollisionShape.new()
	col.shape=sphere
	body.add_child(col)
	g.world.add_child(body)
	reset_camera()
	world_update()
	collisions.index_scene(g.world,g.valley,map_id)
	collisions.update(body.translation,true)
func leave():
	pending_location={}
	capture_generation+=1
	capturing=false
	release_controls()
	description.release_focus()
	description.hide()
	collisions.clear()
	if is_instance_valid(body): body.free()
	body=null
	if not saved.empty():
		g.cfg.options.map=saved.map
		g.cfg.adaptive=saved.adaptive
		g.set_quality(saved.quality)
		g.set_time(saved.daytime)
		saved={}
	g.markers.visible=g.cfg.options.map==0
	if g.valley.port: g.valley.port.focus=-1
	settings=false
	report_dialog=false
	gallery=false
	confirm_delete=false
	hud_hidden=false
	g.open_garage()
func reset_camera():
	if not is_instance_valid(body): return
	var r=preload("res://vale_route.tres") if map_id==2 else (Port if map_id==1 else Lake)
	var t=.18 if map_id==1 else .25
	body.translation=r.at(t,0,5.0)
	yaw=r.direction(t)
	pitch=-.10
	velocity=Vector3.ZERO
	fov=70.0
	safe_position=body.translation
	selection={}
	apply_camera()
func apply_camera():
	if not is_instance_valid(body): return
	g.camera.translation=body.translation
	g.camera.rotation=Vector3(pitch,yaw,0)
	g.camera.fov=fov
func world_update():
	var eye=g.camera.translation
	g.valley.update_lod(eye,g.feature_quality)
	if map_id==2: g.valley.vale.select(-1)
	if map_id==0: g.valley.beacon.preview(max(.016,get_process_delta_time()))
	g.valley.atmosphere(weather,eye,-g.camera.transform.basis.z,g.feature_quality,map_id==1 and Port.tunnel(Port.angle(eye)) and eye.y<Port.floor_at(eye)+7.0)
	if map_id==1:
		g.valley.port.update(eye,g.feature_quality,0,true,g.valley.tint,hour,true)
		for gate in g.valley.port.gates: gate.visible=false
func release_controls():
	g.hud.actions.clear()
	g.hud.faders.flush(g)
	fingers.clear()
	touch_positions.clear()
	move=Vector2.ZERO
	look=Vector2.ZERO
	velocity=Vector3.ZERO
func physics(dt):
	if g.state!="inspect" or not pending_location.empty() or not is_instance_valid(body) or not g.focus or report_dialog or gallery or settings or capturing: return
	var m=move
	var l=look
	if OS.get_name()!="Android":
		m+=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
		l+=Vector2(float(Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_LEFT)),float(Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_UP)))
	m=m.clamped(1.0)
	l=l.clamped(1.0)
	yaw=wrapf(yaw-l.x*dt*1.7*sensitivity,-PI,PI)
	pitch=clamp(pitch-l.y*dt*1.4*sensitivity,-1.48,1.48)
	apply_camera()
	var vertical=float(fingers.values().has("ascend") or Input.is_key_pressed(KEY_E))-float(fingers.values().has("descend") or Input.is_key_pressed(KEY_Q))
	var basis=g.camera.transform.basis
	var desired=basis.x*m.x+basis.z*m.y+Vector3.UP*vertical
	if desired.length_squared()>1: desired=desired.normalized()
	desired*=SPEEDS[speed_id]
	velocity=velocity.linear_interpolate(desired,1.0-exp(-dt*12.0))
	collisions.update(body.translation)
	var step=velocity*min(dt,.05)
	var hit=body.move_and_collide(step)
	if hit:
		body.move_and_collide(hit.remainder.slide(hit.normal))
		velocity=velocity.slide(hit.normal)
	var p=body.translation
	if abs(p.x)>850 or abs(p.z)>850 or p.y>450 or p.y<-.4:
		body.translation=safe_position
		velocity=Vector3.ZERO
		notice("Batas dunia aman — posisi dipulihkan")
	else: safe_position=p
	apply_camera()
	if pick_pending:
		pick_pending=false
		pick()
func tick(dt):
	if export_worker and not export_worker.is_alive():
		var result=export_worker.wait_to_finish()
		export_worker=null
		if result.ok:
			zip_path=result.path
			zip_info="%d laporan / %.1f MB"%[result.count,result.get("bytes",0)/1048576.0]
			notice("ZIP siap: "+zip_info)
		else: notice(result.error)

	if g.state=="inspect":
		world_update()
		avg_fps=lerp(avg_fps,float(Engine.get_frames_per_second()),min(dt*1.4,1))
	status_seconds=max(0,status_seconds-dt)
func notice(s):
	status=s
	status_seconds=5
func pick():
	if not is_instance_valid(body): return
	var start=g.camera.global_transform.origin
	var hit=g.world.find_world().direct_space_state.intersect_ray(start,start-g.camera.global_transform.basis.z*100.0,[body],Collision.LAYER)
	selection=collisions.identify(hit)
	notice("Batch dipilih | "+selection.get("object_id","area tanpa collider"))
func v3(v): return [v.x,v.y,v.z]
func timestamp_utc():
	var t=OS.get_datetime(true)
	return "%04d-%02d-%02dT%02d:%02d:%02dZ"%[t.year,t.month,t.day,t.hour,t.minute,t.second]
func metadata():
	return {"schema_version":1,"timestamp":timestamp_utc(),"game_version":VERSION,"build_identifier":VERSION+" (23)","source_commit":metadata_version().source_commit,"map_id":map_id,"map_name":g.MAPS[map_id],"camera_world_position":v3(g.camera.global_transform.origin),"camera_rotation":v3(g.camera.rotation_degrees),"rotation_units":"degrees","camera_fov":fov,"camera_speed":SPEEDS[speed_id],"time_preset":g.HOURS[hour],"weather_preset":weather.NAMES[weather_id],"graphics_profile":g.hud.LEVELS[quality],"active_renderer":g.driver,"viewport_resolution":[int(g.world.size.x),int(g.world.size.y)],"render_diagnostics":g.render_diagnostics(),"selected_object_id":selection.get("object_id",null),"selected_object_name":selection.get("name",null),"selected_object_node_path":selection.get("node_path",null),"selected_object_world_position":selection.get("world_position",null),"object_material_information":selection.get("materials",null),"object_lod_information":selection.get("lod",null),"object_details":selection.duplicate(true),"issue_category":Store.CATEGORIES[category],"issue_priority":Store.PRIORITIES[priority],"owner_description":description.text.strip_edges()}
func capture(is_report):
	if capturing or g.state!="inspect": return
	capturing=true
	capture_generation+=1
	var ticket=capture_generation
	release_controls()
	var data=metadata()
	yield(VisualServer,"frame_post_draw")
	if ticket!=capture_generation or g.state!="inspect": return
	var img=g.world.get_texture().get_data()
	capturing=false
	if not img or img.is_empty():
		notice("Gagal menangkap viewport")
		if report_dialog: description.show()
		return
	data["kind"]="issue" if is_report else "capture"
	if not is_report:
		data.issue_category="Capture"
		data.issue_priority="-"
		data.owner_description=""
	var id=store.save_report(img,data)
	if id=="":
		notice("Gagal menyimpan PNG / laporan")
		if report_dialog: description.show()
		return
	latest_path=store.path(id,"screenshot.png")
	preview=ImageTexture.new()
	preview.create_from_image(img,Texture.FLAG_FILTER)
	if is_report:
		report_dialog=false
		description.release_focus()
		description.hide()
		detail_id=id
		detail_data=store.read(id)
		gallery=true
		reports=store.list_reports()
	else:
		detail_id=id
		detail_data=store.read(id)
		gallery=true
		reports=store.list_reports()
	notice("Tersimpan: "+id)
func open_gallery():
	release_controls()
	gallery=true
	confirm_delete=false
	detail_id=""
	detail_data={}
	preview=null
	latest_path=""
	reports=store.list_reports()
	report_index=0
func load_detail(id):
	report_page=0
	var d=store.read(id)
	if d.empty():
		notice("Laporan tidak tersedia")
		return
	detail_id=id
	detail_data=d
	var img=Image.new()
	latest_path=store.path(id,"screenshot.png")
	if img.load(latest_path)==OK:
		preview=ImageTexture.new()
		preview.create_from_image(img,Texture.FLAG_FILTER)
	else: preview=null
func export_file(kind):
	var p=latest_path if kind=="screenshot.png" else store.path(detail_id,kind)
	if p=="" or not File.new().file_exists(p):
		notice("Berkas tidak tersedia")
		return
	if bridge:
		bridge.saveFile(ProjectSettings.globalize_path(p))
		notice("Pilih lokasi penyimpanan Android")
	else:
		OS.clipboard=ProjectSettings.globalize_path(p)
		notice("Path file disalin")
func start_export():
	if export_worker: return
	export_worker=Thread.new()
	var d=metadata_version()
	if export_worker.start(store,"export_all",d)!=OK:
		export_worker=null
		notice("Tidak bisa mulai ekspor")
	else: notice("Membuat ZIP…")
func metadata_version():
	var sha=null
	var f=File.new()
	if f.open("res://build_info.json",File.READ)==OK:
		var parsed=JSON.parse(f.get_as_text())
		f.close()
		if parsed.error==OK and parsed.result is Dictionary:
			sha=parsed.result.get("source_commit",null)
	return {"version":VERSION,"build_identifier":VERSION+" (23)","source_commit":sha}
func return_to_location():
	var d=detail_data
	if not d.has("camera_world_position") or not d.has("camera_rotation"): return
	var p=d.camera_world_position
	var rot=d.camera_rotation
	if not p is Array or p.size()!=3 or not rot is Array or rot.size()!=3:
		notice("Koordinat tidak valid")
		return
	var destination=Vector3(p[0],p[1],p[2])
	if abs(destination.x)>850 or abs(destination.z)>850 or destination.y<0 or destination.y>450:
		notice("Lokasi di luar batas dunia")
		return
	map_id=int(clamp(d.get("map_id",0),0,2))
	hour=max(0,g.HOURS.find(d.get("time_preset","SIANG")))
	weather_id=max(0,weather.NAMES.find(d.get("weather_preset","CERAH")))
	quality=max(0,g.hud.LEVELS.find(d.get("graphics_profile","HIGH")))
	gallery=false
	detail_id=""
	preview=null
	if g.state=="studio":
		enter()
	else:
		g.valley.select_map(map_id)
		collisions.index_scene(g.world,g.valley,map_id)
		weather.begin(weather_id,0,0)
		g.set_time(hour)
		g.set_quality(quality)
		reset_camera()
	pending_location={"position":destination,"pitch":deg2rad(rot[0]),"yaw":deg2rad(rot[1]),"fov":clamp(float(d.get("camera_fov",70)),35,100)}
	collisions.update(destination,true)
	world_update()
	collisions.update(destination,true)
	yield(get_tree(),"physics_frame")
	yield(get_tree(),"physics_frame")
	if pending_location.empty() or not is_instance_valid(body): return
	var query=PhysicsShapeQueryParameters.new()
	var sphere=SphereShape.new()
	sphere.radius=.32
	query.set_shape(sphere)
	query.collision_mask=Collision.LAYER
	query.transform=Transform(Basis(),destination)
	var hits=g.world.find_world().direct_space_state.intersect_shape(query,1)
	if hits.empty():
		body.translation=destination
		pitch=clamp(pending_location.pitch,-1.48,1.48)
		yaw=pending_location.yaw
		fov=pending_location.fov
		safe_position=destination
		notice("Lokasi laporan dipulihkan")
	else: notice("Lokasi tertutup objek; kembali ke posisi awal")
	pending_location={}
	collisions.update(body.translation,true)
	apply_camera()
func command(key):
	if key=='ds_page':
		report_page+=1
		return
	if capturing: return
	match key:
		"ds_exit": leave()
		"ds_enter": enter()
		"ds_map":
			if g.state=="studio": map_id=(map_id+1)%g.MAPS.size()
		"ds_time":
			hour=(hour+1)%4
			if g.state=="inspect":
				g.set_time(hour)
				world_update()
		"ds_weather":
			weather_id=(weather_id+1)%6
			if g.state=="inspect":
				weather.begin(weather_id,0,0)
				g.valley.last_weather=-1.0
				world_update()
		"ds_quality":
			quality=(quality+1)%g.Quality.COUNT
			if g.state=="inspect": g.set_quality(quality)
		"ds_speed": speed_id=(speed_id+1)%5
		"ds_sens": sensitivity=0.5 if sensitivity>=2.0 else sensitivity+.5
		"ds_fov-":
			fov=max(35.0,fov-5)
			apply_camera()
		"ds_fov+":
			fov=min(100.0,fov+5)
			apply_camera()
		"ds_reset": reset_camera()
		"ds_hide":
			hud_hidden=not hud_hidden
			release_controls()
		"ds_overlay": overlay=not overlay
		"ds_settings":
			settings=not settings
			release_controls()
		"ds_pick": pick_pending=true
		"ds_shot": capture(false)
		"ds_report":
			release_controls()
			report_dialog=true
			description.text=""
			description.show()
		"ds_category": category=(category+1)%Store.CATEGORIES.size()
		"ds_priority": priority=(priority+1)%Store.PRIORITIES.size()
		"ds_submit":
			description.release_focus()
			description.hide()
			capture(true)
		"ds_cancel":
			report_dialog=false
			description.release_focus()
			description.hide()
		"ds_gallery": open_gallery()
		"ds_exportall": start_export()
		"ds_savezip":
			if zip_path!="":
				if bridge: bridge.saveFile(ProjectSettings.globalize_path(zip_path))
				else: OS.clipboard=ProjectSettings.globalize_path(zip_path)
		"ds_location": return_to_location()
		"ds_invert": invert_y=not invert_y
		"ds_galleryback":
			gallery=false
			detail_id=""
			preview=null
			latest_path=""
			confirm_delete=false
		"ds_list": open_gallery()
		"ds_prev": report_index=max(0,report_index-1)
		"ds_next": report_index=min(max(0,reports.size()-1),report_index+1)
		"ds_detail":
			if reports.size()>0: load_detail(reports[report_index].report_id)
		"ds_png": export_file("screenshot.png")
		"ds_json": export_file("report.json")
		"ds_txt": export_file("report.txt")
		"ds_copy":
			var data=store.read(detail_id)
			if not data.empty():
				OS.clipboard=store.summary(data)+"\n"+JSON.print(data,"  ")
				if bridge: bridge.shareText(OS.clipboard)
				notice("Ringkasan disalin")
		"ds_delete":
			if export_worker:
				notice("Tunggu ekspor selesai")
				return
			if confirm_delete:
				if store.remove(detail_id):
					open_gallery()
					notice("Laporan dihapus")
				else: notice("Tidak dapat menghapus laporan")
			else: confirm_delete=true
func back():
	if gallery: command("ds_galleryback")
	elif report_dialog: command("ds_cancel")
	elif settings: command("ds_settings")
	else: leave()
func joystick(p,center):
	var v=(p-center)/63.0
	var mag=min(1.0,v.length())
	return Vector2.ZERO if mag<.14 else v.normalized()*((mag-.14)/.86)
func touch(id,p,pressed,drag=false):
	if settings and g.hud.faders.touch(g.hud,id,p,pressed,drag): return
	var context="studio:%s:%s:%s:%s:%s"%[g.state,gallery,report_dialog,settings,hud_hidden]
	if g.hud.actions.captures.has(id):
		var result=g.hud.actions.consume(g.hud,id,p,pressed,drag,context)
		if result[1]!="": command(result[1])
		return
	if not pressed:
		var old=fingers.get(id,"")
		fingers.erase(id)
		touch_positions.erase(id)
		if old=="move": move=Vector2.ZERO
		return
	if capturing: return
	if fingers.has(id):
		if fingers[id]=="move": move=joystick(p,Vector2(110,488))
		elif fingers[id]=="look" and drag:
			var delta=p-touch_positions.get(id,p)
			yaw=wrapf(yaw-delta.x*.0045*sensitivity,-PI,PI)
			pitch=clamp(pitch-delta.y*.0045*sensitivity*(-1 if invert_y else 1),-1.48,1.48)
			apply_camera()
		touch_positions[id]=p
		return
	if drag: return
	if g.state=="inspect" and not (gallery or report_dialog or settings or hud_hidden):
		if p.distance_to(Vector2(110,488))<=83 and not fingers.values().has("move"):
			fingers[id]="move"
			move=joystick(p,Vector2(110,488))
			return
	for z in g.hud.zones:
		if not g.hud.zones[z].has_point(p): continue
		if z in ["ascend","descend"]: fingers[id]=z
		else: g.hud.actions.consume(g.hud,id,p,pressed,drag,context,["ascend","descend"])
		return
	if g.state=="inspect" and not (gallery or report_dialog or settings or hud_hidden) and not fingers.values().has("look"):
		fingers[id]="look"
		touch_positions[id]=p
func draw(h):
	var w=h.width
	var m=h.m
	var cyan=h.TEAL
	var dim=h.FOG
	if gallery:
		h.box(-w,-600,w*3,1800,Color(.015,.034,.06,.92))
		h.box(m,72,w-2*m,1,h.SOFT)
		h.box(m,71,186,3,cyan)
		h.txt(m,54,"INSPECTION GALLERY",32,h.MILK,true)
		h.button("ds_galleryback",w-m-140,16,140,47,"KEMBALI")
		h.begin_region()
		if preview:
			var max_size=Vector2(w*.52,360)
			var s=preview.get_size()
			var fit=min(max_size.x/s.x,max_size.y/s.y)
			h.draw_texture_rect(preview,Rect2(Vector2(m,92),s*fit),false)
			if detail_id!="":
				var d=detail_data
				var right=w*.60
				h.txt(right,110,d.get("map_name","?"),22,cyan,true)
				h.txt(right,142,str(d.get("issue_category","?"))+" / "+str(d.get("issue_priority","?")),17,h.MILK)
				h.txt(right,176,"ID "+detail_id,13,h.MUTE)
				var text=str(d.get("owner_description",""))
				var lines=[]
				for paragraph in text.split("\n"):
					for j in range(0,max(1,paragraph.length()),33): lines.append(paragraph.substr(j,33))
				var pages=int(ceil(lines.size()/4.0))
				report_page=report_page%max(1,pages)
				for i in range(report_page*4,min(lines.size(),report_page*4+4)):
					h.txt(right,205+(i%4)*20,lines[i],14,h.MILK)
				if pages>1: h.button("ds_page",right,272,250,43,"LANJUT    %d / %d"%[report_page+1,pages])
				h.txt(right,340,"Pos "+str(d.get("camera_world_position",[])).substr(0,56),13,h.MUTE)
				h.button("ds_json",right,365,144,48,"JSON")
				h.button("ds_txt",right+150,365,119,48,"TXT")
				h.button("ds_copy",right,420,269,48,"BAGIKAN RINGKASAN")
				h.button("ds_delete",right,477,269,48,"KONFIRMASI HAPUS" if confirm_delete else "HAPUS LAPORAN")
			h.button("ds_png",m,475,180,52,"EKSPOR PNG",true)
			h.button("ds_list",m+190,475,150,52,"DAFTAR")
			h.button("ds_location",m,530,340,51,"GO TO LOCATION")
		else:
			h.txt(m,105,"%d LAPORAN TERSIMPAN"%reports.size(),19,cyan)
			h.button("ds_exportall",w*.55,120,w*.40,60,"MEMBUAT ZIP…" if export_worker else "EXPORT ALL REPORTS (.ZIP)",true,false,not export_worker and not reports.empty())
			if zip_path!="":
				h.txt(w*.55,218,zip_info,17,cyan)
				h.button("ds_savezip",w*.55,240,w*.40,58,"SIMPAN ZIP")
			if reports.empty():
				h.txt(m,175,"Belum ada laporan. Gunakan Report Issue.",17,h.MUTE)
			else:
				var d=reports[report_index]
				h.txt(m,166,"%d / %d  ·  %s"%[report_index+1,reports.size(),d.get("map_name","?")],22,cyan,true)
				h.txt(m,208,d.get("issue_category","?")+"  /  "+d.get("issue_priority","?"),19,h.MILK)
				h.txt(m,247,"ID "+d.report_id,15,h.MUTE)
				var words=str(d.get("owner_description","")).replace("\n"," ")
				var text_width=w*.51-m
				for j in range(3):
					if words.empty(): break
					var n=min(56,words.length())
					while n>1 and h.face(17,false).get_string_size(words.left(n)).x*.5>text_width-24: n-=1
					h.txt(m,285+j*24,words.left(n)+("…" if j==2 and n<words.length() else ""),17)
					words=words.substr(n)
				h.button("ds_prev",m,375,118,56,"‹ SEBELUM",false,false,report_index>0)
				h.button("ds_next",m+124,375,118,56,"BERIKUT ›",false,false,report_index+1<reports.size())
				h.button("ds_detail",m,447,242,65,"BUKA LAPORAN",true,true)
		h.end_region()
	elif g.state=="studio":
		h.box(-w,-600,w*3,1800,Color(.015,.034,.06,.92))
		h.box(m,72,w-2*m,1,h.SOFT)
		h.box(m,71,186,3,cyan)
		h.txt(m,54,"CARZON / DEVELOPER STUDIO 2.0",35,h.MILK,true)
		h.txt(m,104,"WORLD INSPECTOR  /  FREE-FLY  /  OFFLINE",16,cyan)
		var wide=min(380,w*.43)
		h.txt(m,151,"MAP SELECTION",18,h.MUTE)
		h.button("ds_map",m,170,wide,60,g.MAPS[map_id]+"  ›",true,true)
		h.button("ds_time",m,247,wide,55,"WAKTU  /  "+g.HOURS[hour])
		h.button("ds_weather",m,310,wide,55,"CUACA  /  "+weather.NAMES[weather_id])
		h.button("ds_quality",m,373,wide,55,"GRAFIS  /  "+h.LEVELS[quality])
		var rx=w*.56
		h.txt(rx,157,"INSPEKSI DUNIA AKTUAL",22,cyan,true)
		h.txt(rx,195,"Tanpa mobil, AI, balapan atau timer.",17,h.MILK)
		h.txt(rx,223,"Kamera bebas. Tangkap PNG dan laporan JSON.",15,h.MUTE)
		h.txt(rx,251,"Pengaturan gameplay tidak disimpan ulang.",15,h.MUTE)
		h.button("ds_gallery",rx,310,w-rx-m,60,"REPORT GALLERY")
		h.button("ds_enter",rx,438,w-rx-m,72,"MASUK INSPECTOR",true,true)
		h.button("ds_exit",m,455,wide,55,"KEMBALI")
	elif report_dialog:
		h.box(-w,-600,w*3,1800,dim)
		h.txt(m,54,"REPORT ISSUE",36,h.MILK,true)
		h.txt(m,96,g.MAPS[map_id]+" / "+selection.get("object_id","AREA TANPA OBJEK"),15,cyan)
		h.button("ds_category",m,130,w*.42,60,"KATEGORI  /  "+Store.CATEGORIES[category],true)
		h.button("ds_priority",w*.53,130,w*.42,60,"PRIORITAS  /  "+Store.PRIORITIES[priority])
		h.txt(m,240,"DESKRIPSI    /    %d KARAKTER"%description.text.length(),19,h.MUTE)
		description.rect_position=Vector2(m,260)
		description.rect_size=Vector2(w-2*m,114)
		h.txt(m,408,"PNG tanpa HUD + JSON + TXT | Posisi dan kondisi kamera akan disimpan.",17,h.MILK)
		h.button("ds_cancel",m,455,170,65,"BATAL")
		h.button("ds_submit",w-m-275,455,275,65,"SIMPAN LAPORAN",true,true)
	elif settings:
		h.box(-w,-600,w*3,1800,dim)
		h.txt(m,58,"ENVIRONMENT / CAMERA",34,h.MILK,true)
		var cw=(w-2*m-100)/2
		h.button("ds_time",m,95,cw,60,"WAKTU  /  "+g.HOURS[hour])
		h.button("ds_weather",m+cw+12,95,cw,60,"CUACA  /  "+weather.NAMES[weather_id])
		h.button("ds_quality",m,167,cw,60,"GRAFIS  /  "+h.LEVELS[quality])
		h.button("ds_speed",m+cw+12,167,cw,60,SPEED_NAMES[speed_id]+"  /  "+str(SPEEDS[speed_id])+" m/s")
		h.faders.lens(h,"zoom_fov")
		h.button("ds_sens",m,239,cw,60,"SENSITIVITAS  /  "+str(sensitivity))
		h.button("ds_overlay",m+cw+12,239,cw,60,"PERFORMA  /  "+("ON" if overlay else "OFF"))
		h.button("ds_reset",m,311,cw,60,"RESET CAMERA")
		h.button("ds_invert",m+cw+12,311,cw,60,"INVERT Y  /  "+("ON" if invert_y else "OFF"))
		h.button("ds_exit",m,477,210,54,"KELUAR")
		h.button("ds_settings",m+cw+12,477,cw,54,"LANJUT INSPEKSI",true)
	elif hud_hidden:
		h.button("ds_hide",w-110,12,100,48,"HUD")
	else:
		h.box(0,0,w,65,dim)
		h.txt(16,24,"WORLD INSPECTOR  /  "+g.MAPS[map_id],17,cyan,true)
		h.txt(16,48,g.HOURS[hour]+" · "+weather.NAMES[weather_id]+" · "+h.LEVELS[quality]+" · "+str(int(SPEEDS[speed_id]))+" m/s · %d×%d"%[g.world.size.x,g.world.size.y],14,h.MILK)
		var bw=100
		h.button("ds_settings",w-422,10,bw,47,"SETTINGS")
		h.button("ds_gallery",w-316,10,bw,47,"GALLERY")
		h.button("ds_hide",w-210,10,bw,47,"HIDE HUD")
		h.button("ds_exit",w-104,10,94,47,"KELUAR")
		var center=Vector2(w/2,300)
		h.draw_line(center-Vector2(12,0),center+Vector2(12,0),cyan,2)
		h.draw_line(center-Vector2(0,12),center+Vector2(0,12),cyan,2)
		var col=Color(.05,.13,.2,.5)
		for pair in [[Vector2(110,488),move,"MOVE"]]:
			h.draw_circle(pair[0],78,col)
			h.draw_arc(pair[0],76,0,TAU,36,cyan,2,true)
			h.draw_circle(pair[0]+pair[1]*56,26,Color(.3,.9,.84,.68))
			h.txt(pair[0].x,pair[0].y+102,pair[2],13,cyan,false,1)
		h.button("ascend",208,412,90,64,"NAIK")
		h.button("descend",208,482,90,64,"TURUN")
		h.button("ds_pick",w/2-150,410,144,53,"INSPECT",true)
		h.button("ds_report",w/2+6,410,144,53,"REPORT")
		h.button("ds_shot",w/2-150,469,144,53,"PNG")
		h.button("ds_speed",w/2+6,469,144,53,"SPEED")
		h.txt(w/2,89,"CAM %.1f / %.1f / %.1f | %.0f° / %.0f°"%[body.translation.x,body.translation.y,body.translation.z,rad2deg(yaw),rad2deg(pitch)],14,h.MILK,false,1)
		if not selection.empty():
			h.box(w/2-240,115,480,110,dim)
			h.txt(w/2,139,selection.object_id+" / "+str(selection.name),15,cyan,false,1)
			h.txt(w/2,163,"Batch mesh | %d surface | collision: proxy"%selection.mesh_surfaces,14,h.MILK,false,1)
			h.txt(w/2,187,str(selection.hit_position).substr(0,65),14,h.MUTE,false,1)
			h.txt(w/2,211,"Material: "+str(selection.materials[0].get("type","Unknown"))+" | LOD: N/A",14,h.MUTE,false,1)
		if overlay: h.txt(18,112,"%d FPS / %.1f avg / %s / %dx%d"%[Engine.get_frames_per_second(),avg_fps,g.driver,g.world.size.x,g.world.size.y],14,cyan)
	if status_seconds>0:
		var center_x=w*.72 if gallery and preview else w*.5
		var y=360 if g.state=="inspect" and not (settings or gallery or report_dialog or hud_hidden) else 550
		h.surface(center_x-212,y,424,37,dim)
		h.txt(center_x,y+24,status.left(54),14,cyan,false,1)
