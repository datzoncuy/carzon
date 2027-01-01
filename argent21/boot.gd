extends Control
# Cold launch only. No fixed waiting time, and 100% only after real lobby
# scene initialization. Existing main scene remains available for tests.
var loader
var app
var phase=""
var progress=0.0
var done=false
var failed=false
var start_ticks=0
var deck=[]
var clip=0
var clip_age=0.0
var photo
var photo_next
var photo_path=""
var mark=preload("res://icon.svg")
var font=DynamicFont.new()
var rng=RandomNumberGenerator.new()
func _ready():
	mouse_filter=MOUSE_FILTER_STOP
	start_ticks=OS.get_ticks_msec()
	font.font_data=preload("res://art/Barlow-SemiBold.ttf")
	font.size=20
	rng.randomize()
	# Explicit runtime capture inventory also works inside exported PCKs,
	# where imported JPGs may appear only as .import remaps in listings.
	for map in range(3):
		for shot in range(3 if map==2 else 2):
			var path="res://art/p41/loading"+("/race-%d-%d.jpg"%[map,shot])
			if ResourceLoader.exists(path): deck.append(path)

	for i in range(deck.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var temp=deck[i]
		deck[i]=deck[j]
		deck[j]=temp
	# Only a single still is resident until the next is needed.
	begin()
func begin():
	failed=false
	phase="MEMBUKA SUMBER DAYA"
	loader=ResourceLoader.load_interactive("res://main.tscn")
	if not loader: fail()
func fail():
	failed=true
	phase="GAGAL MEMUAT  /  KETUK UNTUK ULANG"
	loader=null
func _gui_input(event):
	if failed and (event is InputEventScreenTouch or event is InputEventMouseButton) and not event.pressed: begin()
func stage(label,value):
	phase=label
	progress=max(progress,min(.99,value))
	update()
func ready_lobby():
	progress=1.0
	phase="GARASI SIAP"
	done=true
	print("P41 BOOT interactive assets ready ms=",OS.get_ticks_msec()-start_ticks)
	yield(VisualServer,"frame_post_draw")
	hide()
	# Main has its own input/arrival lock. Keep the boot host only as parent.
	set_process(false)
	mouse_filter=MOUSE_FILTER_IGNORE
func _process(delta):
	if done: return
	if loader:
		# Incremental ResourceInteractiveLoader; no timer-linked progress.
		var rc=loader.poll()
		if rc==OK: stage("MEMBUKA SUMBER DAYA",.36*float(loader.get_stage())/max(1,loader.get_stage_count()))
		elif rc==ERR_FILE_EOF:
			var scene=loader.get_resource()
			loader=null
			stage("MENYIAPKAN GARASI",.38)
			app=scene.instance()
			app.startup_host=self
			# Main viewport is behind this control's drawing layer.
			get_parent().get_parent().call_deferred("add_child",app)
		else: fail()
	if not failed and deck.size()>0 and OS.get_ticks_msec()-start_ticks>600:
		clip_age+=delta
		if photo==null or clip_age>2.5:
			var path=deck[clip%deck.size()]
			clip+=1
			clip_age=0
			var image=load(path)
			if image: photo_next=photo;photo=image;photo_path=path
	update()
func _draw():
	var size=get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,size),Color("101e30"))
	if photo:
		var fade=smoothstep(0,1,min(1.0,clip_age/.25))
		if photo_next: render_cover(photo_next,size,1.0)
		render_cover(photo,size,fade)
		draw_rect(Rect2(Vector2.ZERO,size),Color(.025,.045,.075,.23))
	else:
		var d=min(size.y*.39,size.x*.28)
		var target=Rect2((size-Vector2.ONE*d)*.5,Vector2.ONE*d)
		var fraction=clamp((OS.get_ticks_msec()-start_ticks)/550.0,0,1)
		var source=Rect2(Vector2.ZERO,mark.get_size()*Vector2(fraction,1))
		draw_texture_rect_region(mark,Rect2(target.position,Vector2(d*fraction,d)),source)
	var margin=max(20,size.x*.035)
	var y=size.y-37
	draw_rect(Rect2(margin,y,size.x-margin*2,4),Color("304a57"))
	draw_rect(Rect2(margin,y,(size.x-margin*2)*progress,4),Color("37f3d7"))
	draw_string(font,Vector2(margin,y-12),phase,Color("e1f2f5"))
func render_cover(tex,size,alpha):
	var scale=max(size.x/tex.get_width(),size.y/tex.get_height())
	var ext=tex.get_size()*scale
	draw_texture_rect(tex,Rect2((size-ext)*.5,ext),false,Color(1,1,1,alpha))
