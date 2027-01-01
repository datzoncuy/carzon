extends Reference
# Only the private world viewport is captured. HUD and screen pixels
# outside it are never read. Android uses the existing document picker.
var yaw=0.0
var pitch=.21
var radius=7.25
var pan=Vector2.ZERO
var panning=false
var finger=-99
var origin=Vector2.ZERO
var picture
var preview
var status=""
var path=""
var pending=false
var generation=0
var previous_msaa=0
var transition=1.0
var exiting=false
var source_eye=Vector3.ZERO
var source_aim=Vector3.ZERO
var source_fov=35.0

func begin_transition(g,leave=false):
	transition=0.0
	exiting=leave
	source_eye=g.camera.translation
	source_aim=source_eye-g.camera.transform.basis.z*7.25
	source_fov=g.camera.fov

func open(g):
	begin_transition(g)
	clear()
	yaw=g.orb.turn-.81-.16*sin(g.orbit*.41)
	pitch=.21
	radius=7.25
	pan=Vector2.ZERO
	panning=false
	previous_msaa=g.world.msaa
	# GLES2 multisample readback can be black. Use a single-sample target
	# for the photo session only, restoring the actual previous AA on exit.
	if g.driver=="GLES2": g.world.msaa=Viewport.MSAA_DISABLED
	g.change("photo")
	g.refresh(0)

func clear():
	generation+=1
	pending=false
	finger=-99
	picture=null
	preview=null
	path=""
	status=""

func camera(g,v):
	var front=v.forward()
	var out=front*cos(yaw)+front.cross(Vector3.UP)*sin(yaw)
	var aim=v.pos+Vector3.UP*(.71+pan.y)+out.cross(Vector3.UP)*pan.x
	var eye=aim+radius*(out*cos(pitch)+Vector3.UP*sin(pitch))
	var edge=7.55 if g.race.port else 5.27
	var lateral=g.R.lateral(eye)
	if abs(lateral)>edge:
		eye=g.R.at(g.R.angle(eye),sign(lateral)*edge)+Vector3.UP*(eye.y-g.R.floor_at(eye))
	eye.y=max(g.R.floor_at(eye)+.38,eye.y)
	return [eye,aim,37.0]

func touch(h,id,p,pressed,drag):
	if not picture and not pending and h.faders.touch(h,id,p,pressed,drag): return
	var context="photo:"+str(preview!=null)+":"+str(pending)
	if h.actions.captures.has(id):
		var result=h.actions.consume(h,id,p,pressed,drag,context)
		if result[1]!="": action(h.g,result[1])
		return
	if not pressed:
		if finger==id: finger=-99
		return
	if drag:
		if finger!=id: return
		var delta=p-origin
		origin=p
		if panning:
			pan.x=clamp(pan.x-delta.x*.005,-1.05,1.05)
			pan.y=clamp(pan.y+delta.y*.005,-.32,.85)
		else:
			yaw-=delta.x*.009
			pitch=clamp(pitch+delta.y*.005,.005,1.29)
		return
	for key in h.zones:
		if h.zones[key].has_point(p):
			h.actions.consume(h,id,p,pressed,drag,context)
			return
	if not picture and not pending and finger==-99:
		origin=p
		finger=id

func action(g,key):
	if key=="back":
		begin_transition(g,true)
		clear()
		g.world.msaa=previous_msaa
		g.change("garage")
		g.refresh(0.0)
		return
	if pending: return
	match key:
		"wide": radius=min(11.5,radius+.65)
		"tele": radius=max(3.85,radius-.65)
		"pan": panning=not panning
		"retry": clear()
		"expose":
			if picture: return
			g.hud.faders.flush(g)
			pending=true
			var session=generation
			finger=-99
			yield(VisualServer,"frame_post_draw")
			if session!=generation: return
			pending=false
			if not g.focus: return
			picture=g.world.get_texture().get_data()
			if not picture or picture.get_width()==0:
				clear()
				status="Gagal mengambil foto"
				return
			picture.convert(Image.FORMAT_RGB8)
			preview=ImageTexture.new()
			preview.create_from_image(picture,Texture.FLAG_FILTER)
			status="%d × %d   /   PNG"%[picture.get_width(),picture.get_height()]
		"save_photo":
			if not picture: return
			if path.empty():
				var file="user://CARZON-%d-%d.png"%[OS.get_unix_time(),OS.get_ticks_usec()]
				if not store(file):
					status="Gagal menyimpan foto"
					return
			if Engine.has_singleton("CarzonLab"):
				status="Pilih lokasi di Android"
				Engine.get_singleton("CarzonLab").saveFile(ProjectSettings.globalize_path(path))
			else:
				status="Tersimpan di "+path

func store(file):
	if not picture or picture.save_png(file)!=OK: return false
	var check=Image.new()
	if check.load(file)!=OK or check.get_size()!=picture.get_size(): return false
	path=file
	return true

func draw_ui(h):
	var w=h.width
	var m=h.m
	if preview: h.draw_texture_rect(preview,Rect2(Vector2.ZERO,Vector2(w,600)),false)
	h.panel(m,25,196,48,h.FOG)
	h.txt(m+17,57,"CARZON   /   FOTO",21,h.MILK,true)
	h.button("back",w-m-130,25,130,48,"KEMBALI")
	if preview:
		h.button("retry",w-m-346,505,162,62,"ULANG")
		h.button("save_photo",w-m-174,505,174,62,"SIMPAN",true,true)
	else:
		h.button("pan",m,505,141,62,"GESER" if panning else "ORBIT",panning)
		h.faders.lens(h,"zoom_photo")
		h.button("expose",w-m-180,505,180,62,"POTRET",true,true)
	if status:
		h.panel(m,432,452,46,h.FOG)
		h.txt(m+16,462,status.left(53),16)
