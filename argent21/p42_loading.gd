extends Control
# One reusable foreground loader. Only current and next decoded textures are held;
# full-resolution masters remain raw JPEG files in the APK.
const ID=preload("res://p42_identity.gd")
const Route=preload("res://route_hud.gd")
const FONT=preload("res://art/Barlow-SemiBold.ttf")
const MARK=preload("res://icon.svg")
var deck=[]
var index=0
var photo=null
var previous=null
var image_age=0.0
var visible_age=0.0
var displayed=false
var foreground=true
var context=""
var map_id=-1
var phase=""
var progress=0.0
var minimum=0.0
var active=false
var done=false
var g=null
var route=Route.new()
var faces={}
var rng=RandomNumberGenerator.new()
var shown=[]
var started_ms=0
var first_ms=0
var last_visible_ms=0
var fail=false
var roster_ready=false
var summary={}
var step_times=[]
var decode_ms=[]
var swap_times=[]
var max_textures=0
signal finished
signal retry_requested
func _ready():
	mouse_filter=MOUSE_FILTER_STOP
	set_anchors_and_margins_preset(PRESET_WIDE)
	rng.randomize()
	hide()
	set_process(false)
func _notification(what):
	if what in [MainLoop.NOTIFICATION_APP_PAUSED,MainLoop.NOTIFICATION_WM_FOCUS_OUT]: foreground=false
	if what in [MainLoop.NOTIFICATION_APP_RESUMED,MainLoop.NOTIFICATION_WM_FOCUS_IN]:
		foreground=true
		last_visible_ms=OS.get_ticks_msec()
func begin(kind,map=-1,game=null):
	context=kind
	map_id=map
	g=game
	visible_age=0
	image_age=0
	displayed=false
	done=false
	fail=false
	roster_ready=false
	progress=0
	phase="MENYIAPKAN"
	minimum=3.0 if kind=="splash" else (5.0 if kind in ["entry","return"] else 0.0)
	photo=null
	previous=null
	deck=[]
	shown=[]
	step_times=[]
	decode_ms=[]
	swap_times=[]
	max_textures=0
	index=0
	started_ms=OS.get_ticks_msec()
	first_ms=0
	if kind!="splash":
		for m in range(3):
			if map>=0 and m!=map: continue
			for j in range(8):
				var path="res://art/p42/loading"+("/race-%d-%d.jpg.raw"%[m,j])
				if File.new().file_exists(path): deck.append(path)
		# Historical actual game capture fallback only for an incomplete source QA checkout.
		if deck.empty():
			for m in range(3):
				if map>=0 and m!=map: continue
				for j in range(3 if m==2 else 2):
					var path="res://art/p41/loading"+("/race-%d-%d.jpg"%[m,j])
					if ResourceLoader.exists(path): deck.append(path)
		shuffle()
		if not deck.empty():
			for _i in range(deck.size()):
				next_image()
				if photo: break
		if not photo:
			# If a corrupted optional UHD item was encountered, locate a verified
			# historical same-map image rather than showing an empty black screen.
			var fallback="res://art/p41/loading"+("/race-%d-0.jpg"%max(0,map))
			if ResourceLoader.exists(fallback):
				photo=load(fallback)
				shown.append(fallback)
				swap_times.append(0.0)
	active=true
	show()
	set_process(true)
	update()
	# First actual submitted frame is the beginning of the visible interval.
	call_deferred("first_draw")
func first_draw():
	yield(VisualServer,"frame_post_draw")
	if active:
		displayed=true
		first_ms=OS.get_ticks_msec()
		last_visible_ms=first_ms
		print("P42 LOADER FIRST ",context," ms=",first_ms," progress=",progress," image=",shown[0] if shown.size()>0 else "logo")
func shuffle():
	for i in range(deck.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var v=deck[i]
		deck[i]=deck[j]
		deck[j]=v
	index=0
func next_image():
	if index>=deck.size():
		shuffle()
		if deck.size()>1 and shown.size()>0 and deck[0]==shown[-1]:
			var v=deck[0]
			deck[0]=deck[1]
			deck[1]=v
	var path=deck[index]
	var decode_start=OS.get_ticks_usec()
	index+=1
	var tex=null
	if path.ends_with(".raw"):
		var f=File.new()
		if f.open(path,File.READ)==OK:
			var im=Image.new()
			var rc=im.load_jpg_from_buffer(f.get_buffer(f.get_len()))
			f.close()
			if rc==OK and not im.is_empty():
				var view=get_viewport_rect().size
				var factor=min(1.0,max(view.x/im.get_width(),view.y/im.get_height()))
				if factor<1: im.resize(max(1,int(im.get_width()*factor)),max(1,int(im.get_height()*factor)),Image.INTERPOLATE_BILINEAR)
				tex=ImageTexture.new()
				tex.create_from_image(im,Texture.FLAG_FILTER)
	else: tex=load(path)
	if tex:
		previous=photo
		photo=tex
		shown.append(path)
		swap_times.append(visible_age)
		decode_ms.append((OS.get_ticks_usec()-decode_start)*.001)
		max_textures=max(max_textures,2 if previous else 1)
		image_age=0
		print("P42 LOADER IMAGE ",context," ",path," at=",visible_age)
func stage(label,value):
	phase=label
	progress=max(progress,clamp(value,0,.99))
	update()
func show_failure(label):
	fail=true
	done=false
	phase=label+" / KETUK UNTUK ULANG"
	update()
func _gui_input(event):
	if fail and (event is InputEventScreenTouch or event is InputEventMouseButton) and not event.pressed:
		fail=false
		emit_signal("retry_requested")
func ready():
	phase="SIAP"
	progress=1.0
	done=true
	print("P42 LOADER READY ",context," elapsed=",visible_age)
	update()
func _process(dt):
	if not active: return
	if displayed and foreground:
		# Accumulate real displayed foreground time; long blocked frame does not count as a new visible frame.
		var now=OS.get_ticks_msec()
		var shown_dt=max(0.0,float(now-last_visible_ms)/1000.0)
		last_visible_ms=now
		step_times.append(shown_dt*1000)
		visible_age+=shown_dt
		image_age+=shown_dt
		if not (done and not fail and visible_age>=minimum) and image_age>=1.52 and context!="splash" and not deck.empty(): next_image()
		if image_age>.23: previous=null
		if done and not fail and visible_age>=minimum:
			print("P42 LOADER FINISH ",context," visible=",visible_age," images=",shown.size())
			summary={"context":context,"map":map_id,"visible_s":visible_age,"files":shown.duplicate(),"swap_s":swap_times.duplicate(),"decode_ms":decode_ms.duplicate(),"max_textures":max_textures,"frame_ms":step_times.duplicate(),"progress":progress,"elapsed_ms":OS.get_ticks_msec()-first_ms}
			active=false
			set_process(false)
			emit_signal("finished")
	update()
func close():
	active=false
	hide()
	set_process(false)
	photo=null
	previous=null
	g=null
	deck.clear()
	shown.clear()
func face(size):
	var p=int(max(12,size))
	if not faces.has(p):
		var f=DynamicFont.new()
		f.font_data=FONT
		f.size=p
		faces[p]=f
	return faces[p]
func cover(tex,size,alpha):
	var scale=max(size.x/tex.get_width(),size.y/tex.get_height())
	var ext=tex.get_size()*scale
	draw_texture_rect(tex,Rect2((size-ext)*.5,ext),false,Color(1,1,1,alpha))
func _draw():
	if not active and not visible: return
	var size=get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,size),Color("101e30"))
	if context=="splash":
		var d=min(size.y*.42,size.x*.28)
		var fraction=smoothstep(0,1,min(1.0,visible_age/.9))
		var pulse=1.0+.018*sin(visible_age*4)
		var target=Rect2((size-Vector2.ONE*d*pulse)*.5,Vector2.ONE*d*pulse)
		var rect=Rect2(Vector2.ZERO,MARK.get_size()*Vector2(max(.02,fraction),1))
		draw_texture_rect_region(MARK,Rect2(target.position,Vector2(target.size.x*max(.02,fraction),target.size.y)),rect)
		return
	if photo:
		if previous: cover(previous,size,1)
		cover(photo,size,smoothstep(0,1,min(1.0,image_age/.23)) if previous else 1.0)
		draw_rect(Rect2(Vector2.ZERO,size),Color(.022,.036,.06,.19))
	var margin=max(20,size.x*.035)
	var scale=min(size.y/600.0,size.x/1000.0)
	var font=face(19*scale)
	var y=size.y-36*scale
	draw_rect(Rect2(margin,y,size.x-margin*2,5*scale),Color("304a57"))
	draw_rect(Rect2(margin,y,(size.x-margin*2)*progress,5*scale),Color("37f3d7"))
	draw_string(font,Vector2(margin,y-12*scale),phase,Color("e1f2f5"))
	draw_string(font,Vector2(size.x-margin-53*scale,y-12*scale),str(int(progress*100))+"%",Color("37f3d7"))
	if context!="entry" or not g: return
	var pw=250*scale
	var ph=170*scale
	draw_rect(Rect2(margin,margin,pw,ph),Color(.012,.025,.041,.85))
	draw_string(face(22*scale),Vector2(margin+12*scale,margin+28*scale),g.MAPS[map_id],Color("37f3d7"))
	if roster_ready and g.race.count>0 and g.cfg.options.map==map_id:
		route.prepare(g.race)
		if route.points.size()>1:
			var dest=Rect2(margin+16*scale,margin+42*scale,pw-32*scale,ph-56*scale)
			var k=min(dest.size.x/max(1,route.bounds.size.x),dest.size.y/max(1,route.bounds.size.y))
			var origin=dest.position+dest.size*.5-(route.bounds.position+route.bounds.size*.5)*k
			var line=PoolVector2Array()
			for p in route.points: line.append(origin+p*k)
			draw_polyline(line,Color("e1f2f5"),2*scale,true)
	var rows=g.race.identities if roster_ready else []
	var rw=300*scale
	var rx=size.x-margin-rw
	draw_rect(Rect2(rx,margin,rw,(46+rows.size()*32)*scale),Color(.012,.025,.041,.85))
	draw_string(face(21*scale),Vector2(rx+14*scale,margin+27*scale),"DAFTAR PEMBALAP",Color("37f3d7"))
	for i in range(rows.size()):
		var row=rows[i]
		var yy=margin+(36+i*32)*scale
		if i==0: draw_rect(Rect2(rx+4*scale,yy,rw-8*scale,29*scale),Color(.12,.5,.48,.4))
		ID.flag(self,row.country,Rect2(rx+10*scale,yy+7*scale,26*scale,17*scale))
		draw_string(face(17*scale),Vector2(rx+44*scale,yy+20*scale),row.name.left(20),Color.white)
		var model=g.hud.MODELS[row.variant]
		var font2=face(14*scale)
		draw_string(font2,Vector2(rx+rw-9*scale-font2.get_string_size(model).x,yy+20*scale),model,Color("b4c8d0"))
