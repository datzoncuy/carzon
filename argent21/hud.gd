extends Control
const REG=preload("res://art/Barlow-SemiBold.ttf")
const BOLD=preload("res://art/BarlowCondensed-BoldItalic.ttf")
const INK=Color("09151e")
const MILK=Color("f2f9fa")
const MUTE=Color("b4c8d0")
const TEAL=Color("37f3d7")
const FIRE=Color("ff9369")
const FOG=Color(.025,.064,.093,.88)
const GLASS=Color(.018,.041,.059,.59)
const SOFT=Color(.62,.82,.9,.34)
const MUTED_TILE=Color("0f1c24")
const ACTIVE=Color("62fff0")
const TILE=Color("162832")
const MODELS=["VANTA R","ELARA GT","NIVRA S","AUREX X1","KAIRO DRS","RAVEX RS","BRAVON V8"]
const Quality=preload("res://quality_policy.gd")
var LEVELS=Quality.NAMES
const CATEGORY=["WARNA BODI","FINISH CAT","VELG","WARNA VELG","KALIPER","SAYAP","BODY KIT","TINGGI","KACA","NEON"]
var g
var fonts={}
var styles={}
var zones={}
var seams={}
var faders=preload("res://faders.gd").new()
var settings_tab=0
var pressed_action=""
var pressed_until=0
var held={}
var actions=preload("res://action_press.gd").new()
const CONTINUOUS=["wheel","left","right","gas","brake","drift"]
var pad=preload("res://touch_layout.gd").new()
var route=preload("res://route_hud.gd").new()
var category="paint"
var page=0
var parts
var width=1200.0
var k=1.0
var m=38.0
var motion=1.0
var last_surface=""
var region_key=""
var region_motion=1.0
var region_changes=0
var root_changes=0
var result_age=0.0
var result_exit=""
var result_entries=0
var result_exits=0
const RESULT_MOTION=.28
var slide_offset=0.0
var press_blend={}
var info_age=.42
var info_old=-1
var info_new=-1
var info_from_record=0.0
var info_to_record=0.0
var info_map=-1
func animate_menu():
	motion=0.0
	if g.state=="results":
		result_age=0.0
		result_exit=""
		result_entries+=1
	root_changes+=1
	actions.clear()

func animate_tick(dt):
	pad.tick(self,dt)
	if g.state=="results" and g.focus:
		result_age=min(RESULT_MOTION,result_age+min(dt,.05))
		if result_exit!="" and result_age>=RESULT_MOTION:
			var action=result_exit
			result_exit=""
			g.complete_result_exit(action)
			return
	var surface=g.state
	var region="%s:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s"%[surface,settings_tab,category,page,g.studio.gallery,g.studio.settings,g.studio.report_dialog,g.lab.advanced,pad.editing,g.lab.selection,g.lab.page,g.studio.report_index,g.studio.detail_id,g.studio.report_page]
	if surface!=last_surface:
		last_surface=surface
		region_key=region
		region_motion=1.0
	elif region!=region_key:
		region_key=region
		region_motion=0.0
		region_changes+=1
	motion=min(1.0,motion+min(dt,.1)*6.0)
	region_motion=min(1.0,region_motion+min(dt,.1)*7.0)
	for key in zones:
		if actions.armed(key) and not press_blend.has(key): press_blend[key]=.35
	for key in press_blend.keys():
		var weight=1.0 if actions.armed(key) else 0.0
		press_blend[key]=move_toward(press_blend[key],weight,dt*11.0)
		if press_blend[key]<=0 and weight==0: press_blend.erase(key)
	self_modulate.a=1.0 if g.state=="results" else lerp(.72,1.0,smoothstep(0,1,motion))
	var target=g.cfg.car
	if info_new==-1:
		info_old=target
		info_new=target
		info_to_record=g.cfg.personal()
		info_from_record=info_to_record
	elif target!=info_new:
		info_old=info_new
		info_new=target
		info_age=0.0
		info_from_record=info_to_record
		info_to_record=g.cfg.personal()
	else:
		info_to_record=g.cfg.personal()
	info_age=min(.42,info_age+dt)

func info_number(old,new,t):
	return int(round(lerp(float(old),float(new),t)))


func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	layout()
	g.plate_entry.add_stylebox_override("normal",style(TILE,SOFT))
	g.plate_entry.add_stylebox_override("focus",style(TILE,TEAL))
	g.plate_entry.add_color_override("font_color",MILK)
	g.plate_entry.align=LineEdit.ALIGN_CENTER

func layout(safe=null):
	var screen=get_viewport_rect()
	if safe==null and OS.get_name()=="Android": safe=OS.get_window_safe_area()
	if safe is Rect2 and safe.intersects(screen): screen=screen.clip(safe)
	var size=screen.size
	k=min(size.y/600.0,size.x/920.0)
	width=max(920.0,size.x/k)
	rect_scale=Vector2.ONE*k
	rect_size=Vector2(width,600)
	rect_position=screen.position+Vector2(0,(size.y-600*k)*0.5)
	m=clamp(width*.032,26,52)
	update()

func face(size,bold):
	var key=size*2+int(bold)
	if not fonts.has(key):
		var f=DynamicFont.new()
		f.font_data=BOLD if bold else REG
		f.size=int(round(size*2))
		f.use_filter=true
		fonts[key]=f
	return fonts[key]

var dx=0.0
var draw_alpha=1.0
func begin_region():
	draw_alpha=lerp(.72,1.0,round(smoothstep(0,1,region_motion)*8.0)/8.0)
func end_region():
	draw_alpha=1.0
func faded(c):
	c.a*=draw_alpha
	return c
func slide_by(value):
	dx=value
	draw_set_transform(Vector2(dx+slide_offset,0),0,Vector2.ONE)

func txt(x,y,s,size,col=MILK,bold=false,align=0):
	var font=face(size,bold)
	var length=font.get_string_size(s).x/2
	draw_set_transform(Vector2(dx+slide_offset+x-align*length*.5,y),0,Vector2.ONE*.5)
	draw_string(font,Vector2.ZERO,s,faded(col))
	slide_by(dx)

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),faded(color))

func panel(x,y,w,h,color,cut=10.0):
	draw_colored_polygon(PoolVector2Array([Vector2(x+cut,y),Vector2(x+w,y),Vector2(x+w-cut,y+h),Vector2(x,y+h)]),color)

# The same square frame is used by all menus and native text fields.
func style(color,edge):
	if not styles.has(color): styles[color]={}
	if not styles[color].has(edge):
		var s=StyleBoxFlat.new()
		s.bg_color=color
		s.set_corner_radius_all(0)
		s.border_color=edge
		s.set_border_width_all(1)
		styles[color][edge]=s
	return styles[color][edge]

func surface(x,y,w,h,color=FOG,edge=SOFT):
	draw_style_box(style(faded(color),faded(edge)),Rect2(x,y,w,h))

func pulse(action):
	pressed_action=action
	pressed_until=OS.get_ticks_msec()+115
	update()

func down(action):
	return (pressed_action==action and OS.get_ticks_msec()<pressed_until) or action in held.values() or actions.armed(action)

func label_at(x,y,w,h,label,color,big=false):
	var size=26 if big else 17
	while size>12 and face(size,big).get_string_size(label).x*.5>w-10: size-=1
	txt(x+w/2,y+h/2+size*.33,label,size,color,big,1)

func button(action,x,y,w,h,label,active=false,big=false,enabled=true):
	if enabled: zones[action]=Rect2(x,y,w,h)
	var pressed=enabled and down(action)
	var on=enabled and (active or pressed)
	var resting=TEAL if enabled and active else TILE if enabled else MUTED_TILE
	var fill=resting.linear_interpolate(ACTIVE,max(.40 if pressed else 0.0,press_blend.get(action,0.0)) if enabled else 0.0)
	surface(x,y,w,h,fill,TEAL if on else SOFT)
	label_at(x,y,w,h,label,INK if active or (pressed and press_blend.get(action,.65)>.5) else MILK if enabled else MUTE,big)

# Adjacent buttons share the same sloping boundary. Store midpoint
# rectangles for accessibility/layout and resolve real taps along the seam.
func band(keys,labels,widths,x,y,height,slant,open_edge,primary="",big=false):
	# All widths are integral. Quantize once so float32 Rect2.end is
	# bit-identical to the next origin, even for fractional safe areas.
	x=round(x)
	var line=max(1.0,1.0/k)
	for i in range(keys.size()):
		var key=keys[i]
		var w=widths[i]
		var left=slant if i>0 or open_edge else 0.0
		var right=slant if i<keys.size()-1 else 0.0
		var poly=PoolVector2Array([Vector2(x+left,y),Vector2(x+w+right,y),Vector2(x+w-right,y+height),Vector2(x-left,y+height)])
		var on=key==primary or down(key)
		draw_colored_polygon(poly,ACTIVE if down(key) else TEAL if on else TILE)
		poly.append(poly[0])
		draw_polyline(poly,INK if on else SOFT,line,true)
		if i>0: draw_line(poly[0],poly[3],INK,line*2.3,true)
		zones[key]=Rect2(x,y,w,height)
		seams[key]=Vector2(left,right)
		if key=="photo": camera_icon(Vector2(x+w/2,y+height/2),INK if on else TEAL)
		else: label_at(x,y,w,height,labels[i],INK if on else MILK,big)
		x+=w

func hit(key,p):
	var rect=zones[key]
	if not seams.has(key): return rect.has_point(p)
	if p.y<rect.position.y or p.y>=rect.end.y: return false
	var ratio=1.0-2.0*(p.y-rect.position.y)/rect.size.y
	return p.x>=rect.position.x+ratio*seams[key].x and p.x<rect.end.x+ratio*seams[key].y

func chevron(c,d,length,col,line):
	var step=Vector2(d*length*.48,0)
	for side in [-1,1]:
		draw_line(c+step,c-step+Vector2(0,length*side),col,line,true)

func camera_icon(c,col):
	draw_rect(Rect2(c-Vector2(15,9),Vector2(30,21)),col,false,2.7,true)
	draw_arc(c+Vector2(0,1),6,0,TAU,18,col,2.5,true)
	draw_line(c-Vector2(7,13),c+Vector2(7,-13),col,3,true)

func logo():
	for i in range(3): panel(m+i*11,34,16,24,TEAL,9)
	txt(m+47,59,"CARZON",36,MILK,true)
	txt(m+167,56,"/    "+g.MAPS[g.cfg.options.map],15,MUTE)

func _draw():
	if not g: return
	zones.clear()
	seams.clear()
	draw_alpha=1.0
	slide_offset=0.0 if g.state in ["play","count","coast","inspect","photo"] or pad.editing else 9.0*(1.0-smoothstep(0,1,motion))
	slide_by(0)
	if g.studio.active():
		g.studio.draw(self)
		return
	if g.state=="lab" or g.qa=="lab":
		g.lab.draw(self)
		return
	if g.shop.locked() and g.state=="play": return
	match g.state:
		"garage":
			if g.arrival<1.0: return
			if g.photo.exiting and g.photo.transition<1:
				slide_by(width*smoothstep(0,1,g.photo.transition))
				g.photo.draw_ui(self)
				slide_by(-width*(1-smoothstep(0,1,g.photo.transition)))
				garage()
				slide_by(0)
				zones.clear()
				return
			if g.orb.mix_in<1:
				slide_by(-width*smoothstep(0,1,g.orb.mix_in))
				garage()
				slide_by(0)
			if g.orb.mix_in>0 or g.orb.full:
				zones.clear()
				if g.orb.full: g.orb.controls(self)
		"photo":
			if g.photo.transition<1:
				slide_by(-width*smoothstep(0,1,g.photo.transition))
				garage()
				slide_by(0)
				zones.clear()
				seams.clear()
				slide_by(width*(1-smoothstep(0,1,g.photo.transition)))
				g.photo.draw_ui(self)
				slide_by(0)
				zones.clear()
			else: g.photo.draw_ui(self)
		"setup": setup()
		"custom":
			var slide=(m+280)*(1-smoothstep(0,1,g.shop.panel)) if g.shop.editing() else 0
			g.plate_entry.rect_position=Vector2(m+65-slide,400)
			slide_by(-slide)
			custom()
			slide_by(0)
			if slide>0: zones.clear()
			else:
				begin_region()
				if category=="height": faders.axles(self)
				else: gallery()
				end_region()
				faders.lens(self)
		"coast": return
		"intro": pass
		"results":
			var f=smoothstep(0,1,result_age/RESULT_MOTION)
			if result_exit!="": f=1.0-f
			slide_offset=-32*(1-f)
			self_modulate.a=f
			slide_by(0)
			results()
			if result_age<RESULT_MOTION or result_exit!="": zones.clear()
			slide_offset=0
			slide_by(0)
		"pause","options":
			if pad.editing:
				box(-width,-600,width*3,1800,Color(.01,.025,.04,.63))
				play()
				pad.toolbar(self)
			else: options()
		"play","count": play()
	if g.cut>0: box(-width,-600,width*3,1800,Color(.015,.035,.067,g.cut*2.9))
	if g.dropped: txt(width/2,567,"Gagal menyimpan pengaturan",17,FIRE,false,1)
	if g.qa!="" and g.qa!="profiles":
		box(0,589,width,11,INK)
		box(0,589,width*g.test_fraction(),11,TEAL)
		txt(width/2,581,"TEST    %s    /    %s    /    %d FPS" % [g.driver,LEVELS[g.cfg.quality],Engine.get_frames_per_second()],14,MILK,false,1)

func shade(w):
	var deep=Color(.012,.033,.05,.95)
	var clear=Color(.012,.033,.05,0)
	box(-width,-600,width+w,1800,deep)
	draw_polygon(PoolVector2Array([Vector2(w,-600),Vector2(w+211,-600),Vector2(w+211,1200),Vector2(w,1200)]),PoolColorArray([deep,clear,clear,deep]))
	draw_polygon(PoolVector2Array([Vector2(w,448),Vector2(width+200,448),Vector2(width+200,652),Vector2(w,652)]),PoolColorArray([clear,clear,deep,deep]))

func busy():
	return g.carousel.active or g.state in ["loading","intro"] or (g.state=="results" and (result_exit!="" or result_age<RESULT_MOTION))

func garage():
	shade(m+156)
	logo()
	var right=width-m
	band(["hour","lab","options","photo"],[g.HOURS[g.cfg.daytime]+"   ›","PERFORMANCE LAB","PENGATURAN",""],[118,176,151,71],right-516,20,55,-16.0,true)
	if not OS.has_feature("player_edition"): button("studio",right-212,82,212,49,"DEVELOPER STUDIO   ›")
	var id=g.cfg.car
	var old=info_old if info_old>=0 else id
	var t=smoothstep(0.0,.42,info_age) if info_new==id else 1.0
	var shown=info_number(old,id,t)
	txt(m,142,"GARASI     /     0%d   —   07" % (shown+1),17,TEAL)
	txt(m,209,MODELS[id].left(int(ceil(MODELS[id].length()*max(.12,t)))),63,MILK,true)
	var type_text=["KUPE    /    SPORT","GRAND TOURER","RALLY    /    TURBO","MID ENGINE    /    SUPER","DRIFT    /    RWD","SPORT SEDAN    /    AWD","MUSCLE    /    V8"][id]
	txt(m,241,type_text.left(int(ceil(type_text.length()*max(.12,t)))),17)
	var v=g.race.player
	for i in range(3):
		var y=291+i*33
		txt(m,y,["TENAGA","KEMUDI","GRIP"][i],15,MUTE)
		var targets=[v.POWER[id]/420.0,v.TURN[id]/.63,v.GRIP[id]/15]
		var origins=[v.POWER[old]/420.0,v.TURN[old]/.63,v.GRIP[old]/15]
		var fraction=lerp(origins[i],targets[i],t)
		box(m+85,y-9,145,6,SOFT)
		box(m+85,y-9,145*fraction,6,TEAL)
	txt(m,401,"%s kW    /    %s Nm    /    %s kg"%[info_number(v.POWER[old],v.POWER[id],t),info_number(v.TORQUE[old],v.TORQUE[id],t),info_number(v.MASS[old],v.MASS[id],t)],16)
	var record=g.cfg.personal()
	if info_to_record>0 and info_from_record>0 and t<1: record=lerp(info_from_record,info_to_record,t)
	txt(m,435,"REKOR    "+(g.race.clock(record) if record>0 else "--:--.---"),16,MUTE)
	for i in range(2):
		var x=m+253 if i==0 else right-55
		zones[["prev_car","next_car"][i]]=Rect2(x,266,60,80)
		surface(x+1,271,58,70,GLASS if not busy() else MUTED_TILE)
		chevron(Vector2(x+30,306),-1 if i==0 else 1,15,MUTE if busy() else TEAL,5)
	band(["custom","rotate"],["CUSTOMIZE","PUTAR 45°"],[157,157],m,501,66,15.0,false,"",true)
	band(["explore","quick"],["FREE DRIVE","QUICK RACE   ›"],[209,220],right-429,491,76,32.0,true,"quick",true)
	if busy(): zones.clear()

func setup():
	shade(m+235)
	var o=g.cfg.options
	var w=g.race.weather
	txt(m,64,"FREE DRIVE" if g.free else "QUICK RACE",46,MILK,true)
	txt(m,96,MODELS[g.cfg.car],18,TEAL)
	var labels={"map":["SIRKUIT",g.MAPS[o.map]]}
	if g.free: labels.traffic=["MOBIL AI","AKTIF" if o.traffic else "SENDIRI"]
	else:
		labels.laps=["PUTARAN",str(o.laps)]
		labels.racers=["LAWAN",str(o.racers-1)]
	if not g.free or o.traffic: labels.difficulty=["LEVEL AI",g.race.Brain.LEVELS[o.difficulty].to_upper()]
	labels.hour=["WAKTU",g.HOURS[g.cfg.daytime]]
	labels.climate=["CUACA",w.MODES[o.climate]]
	if o.climate!=1: labels.weather=["KONDISI",w.NAMES[o.weather]]
	var y=115
	for key in labels:
		zones[key]=Rect2(m,y,294,48)
		surface(m,y,294,48,TILE)
		txt(m+15,y+29,labels[key][0],15,MUTE)
		txt(m+253,y+30,labels[key][1],18,MILK,false,2)
		chevron(Vector2(m+272,y+24),1,7,TEAL,2.5)
		y+=54
	button("back",m,506,116,60,"KEMBALI")
	button("start",m+124,506,170,60,"MENYIAPKAN…" if g.preview_queued!="" else "MULAI    ›",true,true,g.preview_queued=="")
	var x=width-m-216
	surface(x,20,216,147,FOG)
	route.render(self,Vector2(x+108,107),Vector2(182,94),true)
	txt(x+14,48,g.MAPS[o.map],20,MILK,true)
	txt(x+202,47,"%.2f km"%(route.meters[route.SAMPLES]/1000),16,TEAL,false,2)
	route.scenery(self,o.map)
	if g.preview_busy: txt(x+108,184,"MENYIAPKAN PRATINJAU",14,TEAL,false,1)
	elif g.preview_error: txt(x+108,184,"PRATINJAU GAGAL / ULANGI",14,FIRE,false,1)

func custom():
	var keys=g.cfg.catalog.KEYS
	shade(m+160)
	txt(m,60,"CUSTOMIZE",42,MILK,true)
	txt(m,90,MODELS[g.cfg.car]+"    /    SIMPAN OTOMATIS",16,TEAL)
	for i in range(keys.size()):
		button(keys[i],m+(i%2)*124,107+int(i/2)*57,118,51,CATEGORY[i],keys[i]==category)
	txt(m,430,"PLAT",17,MUTE)
	button("defaults",m,462,118,49,"RESET MOD")
	button("rotate",m+124,462,118,49,"PUTAR 45°")
	button("back",m,519,242,57,"SELESAI",true,true)

func slots():
	return int(clamp(floor((width-2*m-418)/88),5,10))

func choose(key):
	faders.flush(g)
	var catalog=g.cfg.catalog
	var kit=g.cfg.kits[g.cfg.car]
	category=key
	g.preview_neon=key=="neon"
	page=0
	if key!="height": page=max(0,int(catalog.ids(key,kit).find(catalog.selected(key,kit))/slots()))

func gallery():
	var c=g.cfg.catalog
	var kit=g.cfg.kits[g.cfg.car]
	var ids=c.ids(category,kit)
	var selected=c.selected(category,kit)
	var row=c.KEYS.find(category)
	var n=slots()
	var pages=int(ceil(float(ids.size())/n))
	page=int(clamp(page,0,pages-1))
	var w=126+n*88
	var x=width-m-w
	var y=455
	surface(x,y,w,123,FOG)
	var name=CATEGORY[row]+"     /     "+c.label(category,selected).to_upper()
	if category=="neon": name+="    ·    PRATINJAU SORE / MALAM"
	txt(x+18,y+29,name,17,TEAL)
	txt(x+w-18,y+29,"%02d   /   %02d"%[page+1,pages],16,MUTE,false,2)
	if pages>1:
		for i in range(2):
			var pos=x+6 if i==0 else x+w-58
			zones[["earlier","later"][i]]=Rect2(pos,y+39,52,73)
			chevron(Vector2(pos+26,y+76),-1 if i==0 else 1,13,TEAL,4)
	if parts==null and ResourceLoader.exists("res://art/parts.png"): parts=load("res://art/parts.png")
	for i in range(page*n,min(ids.size(),(page+1)*n)):
		var id=ids[i]
		var px=x+63+(i%n)*88
		var py=y+42
		var color=c.swatch(category,id,kit,g.cfg.car)
		var active=selected==id
		zones["part"+str(id)]=Rect2(px,py,82,68)
		surface(px,py,82,68,TILE,TEAL if active else SOFT)
		if color!=null:
			surface(px+4,py+4,74,44,color,INK)
			if id==0 or id<0:
				surface(px+6,py+10,70,31,FOG)
				txt(px+41,py+31,c.label(category,id).to_upper(),14,MILK,false,1)
		elif parts:
			draw_texture_rect_region(parts,Rect2(px+7,py+3,68,46),Rect2(i*120,row*84,120,84))
		else: txt(px+41,py+34,c.label(category,id),14,MILK,false,1)
		box(px+1,py+49,80,18,TEAL if active else INK)
		txt(px+41,py+63,"TERPASANG" if active else "%02d"%(i+1),13,INK if active else MUTE,true,1)

func select_item(key):
	if key in g.cfg.catalog.KEYS and key==category: return
	faders.flush(g)
	if g.plate_entry.has_focus(): g.plate_entry.release_focus()
	if key in g.cfg.catalog.KEYS:
		if key==category: return
		choose(key)
	elif key in ["earlier","later"]:
		var count=g.cfg.catalog.ids(category,g.cfg.kits[g.cfg.car]).size()
		page=posmod(page+(1 if key=="later" else -1),int(ceil(float(count)/slots())))
	elif key.begins_with("part"): g.select_part(category,int(key.substr(4)))
	else:
		if key=="defaults": page=0
		g.command(key)
	zones.clear()
	update()

func setting(key,x,y,w,title,value,active=false):
	zones[key]=Rect2(x,y,w,62)
	surface(x,y,w,62,TILE,TEAL if down(key) or active else SOFT)
	txt(x+15,y+24,title,14,MUTE)
	txt(x+15,y+49,value,22,TEAL if down(key) or active else MILK,true)
	chevron(Vector2(x+w-23,y+31),1,7,TEAL,2.5)

func options():
	box(-width,-600,width*3,1800,Color(.008,.026,.043,.85))
	var paused=g.state=="pause"
	var o=g.cfg.options
	var w=clamp(width*.222,202,284)
	var x=m+w+36
	var wide=width-x-m
	var col=(wide-12)*.5
	var labels=["GRAFIS","KONTROL","SUARA"]
	if paused: labels.append("SESI")
	txt(m,68,"JEDA" if paused else "PENGATURAN",45,MILK,true)
	txt(width-m,59,"%s    /    %d × %d    /    %d FPS AKTUAL"%[g.driver,g.world.size.x,g.world.size.y,Engine.get_frames_per_second()],17,TEAL,false,2)
	box(m,88,width-2*m,1,SOFT)
	box(m,87,w,3,TEAL)
	for i in range(labels.size()):
		var y=119+i*73
		var key="tab"+str(i)
		var on=settings_tab==i
		zones[key]=Rect2(m,y,w,62)
		surface(m,y,w,62,TEAL if on else GLASS,TEAL if on else SOFT)
		txt(m+15,y+38,"0"+str(i+1),16,INK if on else TEAL)
		txt(m+52,y+39,labels[i],24,INK if on else MILK,true)
		if on: chevron(Vector2(m+w-24,y+31),1,9,INK,3)
	box(m+w+17,119,1,345,SOFT)
	begin_region()
	match settings_tab:
		0:
			txt(x,141,"PROFIL GRAFIS",18,MUTE)
			var bw=(wide-40)/6
			for i in range(6): button("q"+str(i),x+i*(bw+8),162,bw,58,LEVELS[i],g.cfg.quality==i)
			setting("adaptive",x,244,col,"RESOLUSI ADAPTIF","AKTIF" if g.cfg.adaptive else "NONAKTIF",g.cfg.adaptive)
			setting("fps",x+col+12,244,col,"TARGET FPS",["PROFIL","30","60","90","120"][o.fps])
			txt(x,351,"Resolusi internal saat ini",17,MUTE)
			txt(x+wide,354,"%d × %d"%[g.world.size.x,g.world.size.y],25,MILK,true,2)
			box(x,374,wide,1,SOFT)
			txt(x,405,"LAYAR %d × %d · TARGET %d FPS · %s"%[g.screen.x,g.screen.y,Engine.target_fps,g.render_policy.get("status","MENUNGGU LAYAR")],15,TEAL)
			button("graphics_defaults",x,427,min(wide,260),51,"RESET GRAFIS")
			txt(x+wide,464,"MAX opsional; ukur FPS dan panas.",15,MUTE,false,2)
		1:
			txt(x,141,"PENGENDALIAN",18,MUTE)
			setting("control",x,158,col,"KEMUDI",g.CONTROLS[o.control])
			setting("manual",x+col+12,158,col,"TRANSMISI","MANUAL" if o.manual else "OTOMATIS")
			setting("camera",x,230,col,"KAMERA AWAL",g.CAMERAS[o.camera])
			setting("assist",x+col+12,230,col,"AUTO GAS",["OFF","60%","82%","100%"][o.assist],o.assist>0)
			setting("sensitivity",x,302,col,"SENSITIVITAS",str(o.sensitivity+1))
			setting("deadzone",x+col+12,302,col,"ZONA MATI",str(o.deadzone))
			setting("wheel_side",x,374,col,"POSISI SETIR",str(o.wheel_side+1))
			button("calibrate",x+col+12,374,col,62,"KALIBRASI SENSOR")
			txt(x,468,"Tahan REM untuk mundur. Tekan GAS untuk maju.",16,MUTE)
		2:
			txt(x,141,"AUDIO GAME",18,MUTE)
			setting("mute",x,162,col,"SUARA","NONAKTIF" if g.cfg.muted else "AKTIF",not g.cfg.muted)
			setting("volume",x+col+12,162,col,"VOLUME","%d%%"%(o.volume*20))
			for i in range(5): box(x+(wide+6)*i/5,248,(wide+6)/5-6,7,TEAL if i<o.volume and not g.cfg.muted else SOFT)
		3:
			txt(x,140,g.MAPS[o.map]+"    /    "+MODELS[g.cfg.car],18,MUTE)
			button("restart",x,164,wide,64,"ULANGI SESI" if g.free else "ULANGI BALAPAN",true,true)
			button("garage",x,241,wide,64,"KEMBALI KE GARASI",false,true)
	end_region()
	box(m,494,width-2*m,1,SOFT)
	button("controller",m,515,max(260,w),58,"CUSTOMIZE CONTROLLER")
	button("back",width-m-220,515,220,58,"LANJUT" if paused else "KEMBALI",true,true)

func request_result_exit(action):
	if result_exit!="" or result_age<RESULT_MOTION: return
	result_exit=action
	result_age=0
	result_exits+=1
	actions.clear()
	held.clear()
	zones.clear()

func fit_result_name(name,limit):
	var font=face(16,false)
	if font.get_string_size(name).x*.5<=limit: return name
	while name.length()>0 and font.get_string_size(name+"…").x*.5>limit: name=name.left(name.length()-1)
	return name+"…"

func results():
	var r=g.race
	var x=m+24
	var rank=g.finish_rank if g.finish_rank else r.rank_of(0)
	var lap=r.lap_times[0].min() if not r.lap_times[0].empty() else 0
	surface(m,24,412,552,FOG)
	txt(x,62,g.MAPS[g.cfg.options.map]+"     /     %d LAP"%r.rounds,17,MUTE)
	txt(x,129,"JUARA 1" if rank==1 else "POSISI %d"%rank,57,MILK,true)
	txt(x+362,125,r.clock(r.times[0]),37,TEAL,true,2)
	txt(x,162,"LAP TERBAIK",15,MUTE)
	txt(x+362,162,r.clock(lap) if lap else "—",19,MILK,false,2)
	txt(x,189,"REKOR BARU" if g.record else "REKOR PRIBADI",15,TEAL if g.record else MUTE)
	txt(x+362,189,r.clock(g.cfg.personal()) if g.cfg.personal()>0 else "—",19,MILK,false,2)
	txt(x,216,"%d GERBANG    /    PENALTI +%d dtk"%[r.gates[0],r.penalty],15,MUTE)
	box(x,236,362,1,SOFT)
	for i in range(r.count):
		var place=rank if i==0 else r.rank_of(i)
		var y=267+(place-1)*38
		var color=TEAL if i==0 else MILK
		if i==0: surface(x-8,y-17,380,34,TILE,TEAL)
		txt(x+4,y+6,"%02d"%place,17,color)
		var who=r.identities[i] if i<r.identities.size() else {"name":"Kamu" if i==0 else "Rival","country":"ID","variant":r.grid[i].variant}
		preload("res://p42_identity.gd").flag(self,who.country,Rect2(x+35,y-8,25,16))
		txt(x+68,y+5,fit_result_name(who.name,165),16,color)
		txt(x+358,y+6,r.clock(r.times[i]) if r.times[i]>0 else "DI LINTASAN",18,color if r.times[i]>0 else MUTE,false,2)
	button("garage",x,495,142,57,"GARASI",false,true)
	button("restart",x+151,495,211,57,"BALAP LAGI",true,true)

func drive_button(key,rect):
	var p=rect.position
	var size=rect.size
	var c=p+size*.5
	var on=held.values().has(key)
	var source=pad.draft if pad.editing else g.cfg.touch_layouts.get(pad.mode,{})
	draw_alpha=pad.opacity(key,source)
	var ink=INK if on else MILK
	var accent=INK if on else TEAL
	var d=min(size.x,size.y)
	zones[key]=rect
	if key=="wheel":
		draw_circle(c,d*.49,faded(GLASS))
		draw_arc(c,d*.44,0,TAU,48,faded(TEAL if on else MILK),6,true)
		for j in range(3): draw_line(c,c+Vector2.DOWN.rotated(-g.wheel_input*1.6+j*TAU/3)*d*.44,faded(MILK),7,true)
		draw_circle(c,d*.09,faded(TEAL))
		draw_alpha=1.0
		if pad.editing and key==pad.selected: draw_rect(rect.grow(2),TEAL,false,1)
		return
	surface(p.x,p.y,size.x,size.y,TEAL if on else GLASS,MILK if on else SOFT)
	match key:
		"left","right": chevron(c,1 if key=="right" else -1,d*.18,faded(ink),d*.055)
		"gas","brake":
			var gas=key=="gas"
			var y=c.y-size.y*.08
			for i in range(2):
				var point=Vector2(c.x,y-i*d*.14)
				if gas:
					for sign_x in [-1,1]: draw_line(point,point+Vector2(sign_x*d*.14,d*.09),faded(accent),4,true)
				else: draw_line(point-Vector2(d*.13,0),point+Vector2(d*.13,0),faded(INK if on else FIRE),4,true)
			txt(c.x,c.y+size.y*.25,pad.NAMES[key],int(d*.25),ink,true,1)
		"assist":
			var level=g.cfg.options.assist
			txt(c.x,c.y+5,"AUTO GAS  "+["OFF","60%","82%","100%"][level],int(min(17,size.x*.125)),accent if level else ink,false,1)
		"pause":
			for i in [-1,1]: draw_line(c+Vector2(i*5,-10),c+Vector2(i*5,10),faded(ink),5,true)
		"cam": camera_icon(c,faded(ink))
		"reset":
			draw_arc(c,12,-PI*.6,PI,22,faded(ink),2.8,true)
			for i in [-1,1]: draw_line(c+Vector2(-12,-3),c+Vector2(-12+i*6,3),faded(ink),2.8,true)
		"up","down": txt(c.x,c.y+10,"+" if key=="up" else "−",33,ink,true,1)
		_: txt(c.x,c.y+6,pad.NAMES[key],int(min(21,size.x*.24)),ink,true,1)

	draw_alpha=1.0
	if pad.editing and key==pad.selected: draw_rect(rect.grow(2),TEAL,false,1)

func play():
	var race=g.race
	var v=race.player
	var x=width/2
	var o=g.cfg.options
	pad.sync(self)
	surface(m,20,192,65,FOG)
	txt(m+14,61,"FREE" if g.free else "P%d / %d"%[race.rank_of(0),race.count],27,TEAL,true)
	txt(m+179,47,g.MAPS[o.map] if g.free else "LAP  %d / %d"%[min(race.rounds,1+int(race.gates[0]/race.SECTORS)),race.rounds],15,MILK,false,2)
	txt(m+179,72,"%d m"%v.distance if g.free else race.clock(race.elapsed()-race.laps_start[0]),23,MILK,true,2)
	surface(m,93,145,114,GLASS)
	route.render(self,Vector2(m+72.5,150),Vector2(119,93),false)
	if not pad.editing:
		surface(x-105,20,210,48,FOG)
		var next=(race.gates[0]+1)%race.SECTORS
		var dist=max(0,route.distance_at((race.gates[0]+1)*TAU/race.SECTORS)-route.distance_at(race.current[0]))
		txt(x,50,race.weather.NAMES[race.weather.index] if g.free else ("FINIS" if next==0 else "CP  %02d"%next)+"   /   ~%d m"%dist,18,TEAL,false,1)
		if not g.free: box(x-94,65,188*clamp(race.current[0]/(TAU*race.rounds),0,1),3,TEAL)
		if g.mode in [1,2] and race.weather.values[1]>.25 and not (race.port and g.R.tunnel(g.R.angle(v.pos))):
			for i in [-1,1]:
				var root=Vector2(x+i*126,529)
				draw_line(root,root+Vector2.UP.rotated(1.2*sin(race.ticks*.097))*240,INK,4,true)
	for key in pad.areas:
		if key=="assist" and g.qa!="": continue
		if not pad.editing:
			if o.control==2 and ((key in ["left","right"] and g.tilt_ok) or (key=="calibrate" and not g.tilt_ok)): continue
			if key in ["down","up"] and not v.manual: continue
		drive_button(key,pad.areas[key])
	# The modeled cockpit already shows live speed, gear and RPM.
	if g.mode!=1 or pad.editing:
		surface(x-99,498,198,77,FOG)
		txt(x-7,552,"%03d"%int(round(abs(v.speed)*3.6)),57,MILK,true,1)
		txt(x-77,542,"R" if v.gear()<0 else str(v.gear()),30,TEAL,true,1)
		txt(x+41,542,"KM/H",15,MUTE)
		for i in range(22): box(x-86+i*7.9,560,6,5,(FIRE if i>=18 else TEAL) if i/22.0<v.rpm()/8000.0 else SOFT)
	if pad.editing: return
	if g.state=="count":
		txt(x,264,str(int(ceil(g.countdown/60.0))),122,MILK,true,1)
	elif g.shop.state in ["opening","ready"]:
		txt(x,131,"A1   /   LURUSKAN MOBIL   ·   < 20 KM/J",18,TEAL,true,1)
	elif g.shop.state=="outside" and g.shop.inhibit and g.shop.frame.origin.distance_to(v.pos)<12:
		txt(x,131,"A1    ·    GAS UNTUK MASUK LAGI    /    REM UNTUK MUNDUR",17,TEAL,true,1)
	elif g.message!="" or race.wrong_way:
		surface(x-154,96,308,48,FOG)
		txt(x,129,"SALAH ARAH" if race.wrong_way else g.message,24,FIRE if race.wrong_way else TEAL,true,1)

func touch(id,position,pressed,drag=false):
	held.erase(id)
	var p=(position-rect_position)/k
	if pad.editing:
		pad.touch(self,id,p,pressed,drag)
		update()
		return
	if busy() or (g.shop.locked() and g.state=="play"):
		actions.clear()
		return
	var context=g.state+":"+str(settings_tab)+":"+category
	if actions.captures.has(id):
		dispatch_action(actions.consume(self,id,p,pressed,drag,context))
		return
	if g.state in ["custom","garage"] and faders.touch(self,id,p,pressed,drag): return
	if g.qa=="" and not g.recording and g.orb.touch(g,id,p,pressed,drag): return
	if not g.qa in ["","lab"] or g.recording: return
	var driving=g.state in ["play","count"] or g.qa=="lab"
	var result=actions.consume(self,id,p,pressed,drag,context,CONTINUOUS if driving else [])
	if result[0]:
		dispatch_action(result)
		return
	if not pressed or not driving: return
	for key in CONTINUOUS:
		if not zones.has(key) or not hit(key,p): continue
		held[id]=key
		if key=="wheel":
			var r=zones[key]
			g.wheel_input=clamp((r.position.x+r.size.x*.5-p.x)/(r.size.x*.38),-1,1)
		return

func dispatch_action(result):
	var key=result[1]
	if key=="":
		update()
		return
	pulse(key)
	if key.begins_with("tab") and g.state in ["pause","options"]:
		var target=int(key.substr(3))
		if target==settings_tab: return
		settings_tab=target
		actions.clear()
		zones.clear()
	elif g.state=="custom": select_item(key)
	else: g.command(key)
	update()

func axes():
	if pad.editing: return Vector3.ZERO
	var a=held.values()
	var o=g.cfg.options
	var steer=0.0
	if o.control==1 and a.has("wheel"): steer=g.wheel_input*(.6+.2*o.sensitivity)
	if o.control==2:
		var sensor=Input.get_accelerometer()
		g.tilt_ok=sensor.length_squared()>.01
		if g.tilt_ok:
			var d=sensor.x-g.tilt_zero
			var raw=sign(d)*max(0,abs(d)-.14*o.deadzone)*(.16+.06*o.sensitivity)
			g.tilt_value=lerp(g.tilt_value,clamp(raw,-1,1),.22)
			steer=g.tilt_value
	return Vector3(float(a.has("gas") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)),float(a.has("brake") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)),steer+float(a.has("left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))-float(a.has("right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)))
