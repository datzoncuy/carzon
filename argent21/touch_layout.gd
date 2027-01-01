extends Reference
# Each mode remembers only the buttons the player moved or resized.
# Vector3 is normalized centre (x, y) plus scale relative to this control.
const NAMES={"gas":"GAS","brake":"REM / R","left":"KIRI","right":"KANAN","drift":"DRIFT","wheel":"SETIR","calibrate":"KALIBRASI","up":"GIGI +","down":"GIGI −","cam":"KAMERA","reset":"RESET","pause":"JEDA","assist":"AUTO GAS"}
const MIN_SCALE=.75
const MAX_SCALE=1.5
var editing=false
var mode=""
var width=0.0
var defaults={}
var areas={}
var reserved=[]
var draft={}
var selected="gas"
var finger=null
var offset=Vector2.ZERO
var warning=""
var committed={}
var modal=false
var opacity_finger=null
var modal_started=0
var closing=""
var close_age=0.0

func mode_key(o):
	return "%d-%d-%d"%[o.control,o.manual,o.wheel_side if o.control==1 else 0]

func begin(h):
	editing=true
	finger=null
	warning=""
	selected="gas"
	mode=mode_key(h.g.cfg.options)
	committed=h.g.cfg.touch_layouts.get(mode,{}).duplicate(true)
	draft=committed.duplicate(true)
	modal=false
	closing=""
	opacity_finger=null
	h.actions.clear()
	h.held.clear()
	h.zones.clear()
	build(h,draft)

func finish(h,save):
	var g=h.g
	if save:
		var previous=g.cfg.touch_layouts.duplicate()
		g.cfg.touch_layouts[mode]=draft.duplicate(true)
		if not g.testing and not g.cfg.store():
			g.cfg.touch_layouts=previous
			warning="GAGAL MENYIMPAN"
			return
	cancel_touches(h)
	modal=false
	editing=false
	mode=""
	draft.clear()
	h.held.clear()
	h.zones.clear()
	h.update()

func sync(h):
	var cfg=h.g.cfg
	var key=mode_key(cfg.options)
	if mode==key and width==h.width: return
	mode=key
	finger=null
	build(h,draft if editing else cfg.touch_layouts.get(mode,{}))

func build(h,source):
	width=h.width
	var x=h.m
	var w=width-x
	var o=h.g.cfg.options
	defaults={
		"cam":Rect2(w-196,20,60,60),"reset":Rect2(w-128,20,60,60),"pause":Rect2(w-60,20,60,60),
		"assist":Rect2(w-154,91,154,58),
		"gas":Rect2(w-106,421,106,146),"brake":Rect2(w-222,450,100,117),
		"drift":Rect2(w-221,352,99,82)
	}
	if o.control==1:
		defaults.wheel=Rect2(x+o.wheel_side*62,371,194,194)
	else:
		defaults.left=Rect2(x,451,108,116)
		defaults.right=Rect2(x+122,451,108,116)
		if o.control==2: defaults.calibrate=Rect2(x,362,165,67)
	if o.manual:
		defaults.down=Rect2(w-222,268,103,66)
		defaults.up=Rect2(w-103,268,103,66)
	# Reserve race information, editor toolbar, speed and the forward sightline.
	reserved=[Rect2(0,0,x+199,219),Rect2(width/2-224,0,448,201),
		Rect2(width/2-112,455,224,145),Rect2(width/2-124,151,248,245)]
	areas=defaults.duplicate()
	if not source is Dictionary: return
	# Validate as a group, so two keys can exchange places. On a narrower
	# screen fall back to safe defaults for conflicting pairs only, on screen.
	for key in defaults:
		var data=source.get(key)
		if not data is Vector3 or not (data.x>=0 and data.x<=1 and data.y>=0 and data.y<=1 and data.z>=MIN_SCALE and data.z<=MAX_SCALE): continue
		areas[key]=place(key,Vector2(data.x*width,data.y*600),data.z)
	for _pass in range(areas.size()):
		var changed=false
		for key in areas:
			if areas[key]!=defaults[key] and not fits(key,areas[key]):
				areas[key]=defaults[key]
				changed=true
		if not changed: break

func place(key,center,scale):
	var size=defaults[key].size*scale
	size.x=max(size.x,56)
	size.y=max(size.y,56)
	var p=center-size*.5
	return Rect2(clamp(p.x,8,width-8-size.x),clamp(p.y,8,592-size.y),size.x,size.y)

func fits(key,rect):
	var target=rect.grow(4)
	for obstacle in reserved:
		if target.intersects(obstacle): return false
	for other in areas:
		if other!=key and target.intersects(areas[other]): return false
	return true

func scale_for(key):
	return areas[key].size.x/defaults[key].size.x

func move_selected(center,amount):
	var rect=place(selected,center,amount)
	if not fits(selected,rect):
		warning="POSISI TERHALANG"
		return
	warning=""
	areas[selected]=rect
	var c=rect.position+rect.size*.5
	var value=Vector3(c.x/width,c.y/600,amount)
	if rect==defaults[selected] and not committed.has(selected): draft.erase(selected)
	else: draft[selected]=value

func opacity(key,source):
	var opts=source.get("__opacity",{})
	if not opts is Dictionary: return 1.0
	var value=opts.get(key,100)
	if not (value is int or value is float): return 1.0
	return clamp(float(value),15,100)/100.0

func set_opacity(value):
	var opts=draft.get("__opacity",{}).duplicate()
	var percent=int(round(clamp(value,15,100)))
	if percent==100: opts.erase(selected)
	else: opts[selected]=percent
	if opts.empty(): draft.erase("__opacity")
	else: draft["__opacity"]=opts

func same(a,b):
	if typeof(a)!=typeof(b): return false
	if a is Dictionary:
		if a.size()!=b.size(): return false
		for key in a:
			if not b.has(key) or not same(a[key],b[key]): return false
		return true
	return a==b

func dirty():
	return not same(draft,committed)

func cancel_touches(h):
	finger=null
	opacity_finger=null
	h.actions.clear()

func request_exit(h):
	if closing!="": return
	cancel_touches(h)
	if modal:
		begin_close(h,"continue_edit")
	elif dirty():
		modal=true
		modal_started=OS.get_ticks_msec()
	else: finish(h,false)
	h.zones.clear()
	h.update()

func begin_close(h,key):
	if closing!="": return
	closing=key
	close_age=0.0
	cancel_touches(h)

func tick(h,dt):
	if closing=="": return
	close_age=min(.18,close_age+dt)
	if close_age<.18: return
	var key=closing
	closing=""
	match key:
		"discard": finish(h,false)
		"continue_edit":
			modal=false
			warning=""
		"save_exit":
			finish(h,true)
			if editing:
				# Save failed: keep complete draft and reopen the same scrim.
				modal=true
				modal_started=OS.get_ticks_msec()
	h.zones.clear()
	h.update()

func handle_action(h,key):
	if modal:
		if key in ["discard","continue_edit","save_exit"]: begin_close(h,key)
		return

	match key:
		"smaller","larger":
			var rect=areas[selected]
			var scale=clamp(scale_for(selected)+(.1 if key=="larger" else -.1),MIN_SCALE,MAX_SCALE)
			move_selected(rect.position+rect.size*.5,scale)
		"restore":
			draft.clear()
			build(h,draft)
			warning=""
		"cancel": request_exit(h)
		"save": finish(h,true)

func touch(h,id,p,pressed,drag):
	if closing!="": return
	var context="controller-modal" if modal else "controller"
	if h.actions.captures.has(id):
		var result=h.actions.consume(h,id,p,pressed,drag,context)
		if result[1]!="": handle_action(h,result[1])
		return
	if modal:
		h.actions.consume(h,id,p,pressed,drag,context)
		return
	if opacity_finger!=null:
		if typeof(opacity_finger)!=typeof(id) or opacity_finger!=id: return
		if not pressed: opacity_finger=null
		elif h.zones.has("opacity"):
			var r=h.zones.opacity
			set_opacity(lerp(15.0,100.0,clamp((p.x-r.position.x-12)/(r.size.x-24),0,1)))
		return
	if finger!=null:
		if typeof(finger)!=typeof(id) or finger!=id: return
		if not pressed: finger=null
		elif drag: move_selected(p+offset,scale_for(selected))
		return
	if not pressed or drag: return
	if h.zones.has("opacity") and h.zones.opacity.has_point(p):
		opacity_finger=id
		var r=h.zones.opacity
		set_opacity(lerp(15.0,100.0,clamp((p.x-r.position.x-12)/(r.size.x-24),0,1)))
		return
	for key in areas:
		if not areas[key].has_point(p): continue
		finger=id
		selected=key
		warning=""
		offset=areas[key].position+areas[key].size*.5-p
		return
	h.actions.consume(h,id,p,pressed,drag,context,areas.keys()+["opacity"])

func toolbar(h):
	var x=width*.5
	h.surface(x-220,12,440,175,h.INK)
	h.txt(x-206,42,"KONTROL   /   "+h.g.CONTROLS[h.g.cfg.options.control],17,h.MUTE)
	h.txt(x+206,42,NAMES[selected]+"     %d%%"%round(scale_for(selected)*100),18,h.TEAL,false,2)
	h.button("smaller",x-207,55,57,52,"−",false,true)
	h.button("larger",x-143,55,57,52,"+",false,true)
	h.button("restore",x-79,55,92,52,"RESET")
	h.button("cancel",x+20,55,83,52,"BATAL")
	h.button("save",x+110,55,97,52,"SIMPAN",true)
	var r=Rect2(x-84,120,244,30)
	h.zones["opacity"]=r
	h.txt(x-205,140,"OPASITAS",16,h.MILK)
	h.txt(x+207,140,"%d%%"%round(opacity(selected,draft)*100),16,h.TEAL,false,2)
	var left=r.position.x+12
	var length=r.size.x-24
	var pos=left+length*inverse_lerp(.15,1.0,opacity(selected,draft))
	for i in range(21):
		h.box(left+length*i/20.0,126,1,5 if i%5==0 else 3,h.MUTE)
	h.box(left,134,length,5,h.GLASS)
	h.box(left,134,pos-left,5,h.TEAL)
	h.surface(pos-10,124,20,24,h.TEAL,h.INK)
	for i in [-1,0,1]: h.box(pos+i*4-1,130,1.5,12,h.INK)
	h.txt(x,175,warning if warning!="" else "Seret tombol untuk memindahkan",16,h.FIRE if warning!="" else h.MUTE,false,1)
	if modal: draw_modal(h)

func draw_modal(h):
	h.zones.clear()
	h.seams.clear()
	var fade=smoothstep(0,1,clamp((OS.get_ticks_msec()-modal_started)/180.0,0,1))
	if closing!="": fade=1.0-smoothstep(0,.18,close_age)
	h.box(-width,-600,width*3,1800,Color(.008,.017,.028,.78*fade))
	var x=width*.5-276
	var y=185+12*(1-fade)
	h.draw_alpha=round(fade*40)/40.0
	h.surface(x,y,552,230,h.INK,h.TEAL)
	h.txt(x+24,y+38,"PERUBAHAN BELUM TERSIMPAN",28,h.MILK,true)
	h.txt(x+24,y+72,"Perubahan kontrol belum tersimpan.",18,h.MUTE)
	h.txt(x+24,y+96,"Keluar tanpa menyimpan akan membatalkan perubahan.",18,h.MUTE)
	h.button("discard",x+16,y+114,254,45,"TETAP KELUAR")
	h.button("continue_edit",x+280,y+114,256,45,"LANJUTKAN PERUBAHAN")
	h.button("save_exit",x+16,y+169,520,45,"SIMPAN DAN KELUAR",true)
	if warning!="": h.txt(width*.5,y+251,warning,18,h.FIRE,false,1)
	h.draw_alpha=1.0
