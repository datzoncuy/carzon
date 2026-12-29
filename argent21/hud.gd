extends Control
const REG=preload("res://art/Barlow-SemiBold.ttf")
const BOLD=preload("res://art/BarlowCondensed-BoldItalic.ttf")
const INK=Color("081321")
const MILK=Color("eef6f5")
const MUTE=Color("b3c7d4")
const TEAL=Color("4affe0")
const FIRE=Color("ff8256")
const FOG=Color(0.025,0.05,0.09,0.82)
const SOFT=Color(0.55,0.74,0.87,0.19)
const MODELS=["VANTA R","ELARA GT","NIVRA S","AUREX X1","KAIRO DRS","RAVEX RS","BRAVON V8"]
const LEVELS=["LEGACY","LOW","MEDIUM","HIGH","ULTRA"]
var g
var fonts={}
var zones={}
var held={}
var width=1200.0
var k=1.0
var m=50.0

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	layout()

func layout():
	var size=get_viewport_rect().size
	k=min(size.y/600.0,size.x/920.0)
	width=size.x/k
	rect_scale=Vector2.ONE*k
	rect_size=Vector2(width,600)
	rect_position=Vector2(0,(size.y-600*k)*0.5)
	m=clamp(width*0.05,40,75)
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
func slide_by(value):
	dx=value
	draw_set_transform(Vector2(dx,0),0,Vector2.ONE)

func txt(x,y,s,size,col=MILK,bold=false,align=0):
	var font=face(size,bold)
	var length=font.get_string_size(s).x/2
	draw_set_transform(Vector2(dx+x-align*length*0.5,y),0,Vector2.ONE*0.5)
	draw_string(font,Vector2.ZERO,s,col)
	slide_by(dx)

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)

func panel(x,y,w,h,color,cut=10.0):
	draw_colored_polygon(PoolVector2Array([Vector2(x+cut,y),Vector2(x+w,y),Vector2(x+w-cut,y+h),Vector2(x,y+h)]),color)

func button(action,x,y,w,h,label,active=false,big=false):
	zones[action]=Rect2(x,y,w,h)
	var on=active or held.values().has(action)
	panel(x,y,w,h,TEAL if on else FOG)
	txt(x+w/2,y+h/2+(8 if big else 6),label,26 if big else 17,INK if on else MILK,big,1)

func logo():
	for i in range(3): panel(m+i*11,36,16,24,TEAL,9)
	txt(m+48,61,"CARZON",36,MILK,true)
	txt(m+171,58,"/    "+g.MAPS[g.cfg.options.map],14,MUTE)

func _draw():
	if not g: return
	zones.clear()
	if g.studio.active():
		g.studio.draw(self)
		return
	if g.state=="lab" or g.qa=="lab":
		g.lab.draw(self)
		return
	if g.shop.locked() and g.state=="play": return
	match g.state:
		"garage":
			if g.orb.mix_in<1:
				slide_by(-width*smoothstep(0,1,g.orb.mix_in))
				garage()
				slide_by(0)
			if g.orb.mix_in>0 or g.orb.full:
				zones.clear()
				if g.orb.full: g.orb.controls(self)
		"setup": setup()
		"custom":
			if g.shop.editing():
				var slide=(m+350)*(1-smoothstep(0,1,g.shop.panel))
				g.plate_entry.rect_position.x=m+149-slide
				g.paint_picker.rect_position.x=m-slide
				slide_by(-slide)
				custom()
				slide_by(0)
				if slide>0: zones.clear()
				else: g.orb.controls(self)
			else: custom()
		"results": results()
		"pause","options": options()
		_: play()
	if g.cut>0: box(0,-100,width,800,Color(0.015,0.035,0.067,g.cut*2.9))
	if g.dropped: txt(width/2,567,"Gagal menyimpan pengaturan",17,FIRE,false,1)
	if g.qa!="" and g.qa!="profiles":
		box(0,589,width,11,INK)
		box(0,589,width*g.test_fraction(),11,TEAL)
		txt(width/2,581,"TEST    %s    /    %s    /    %d FPS" % [g.driver,LEVELS[g.cfg.quality],Engine.get_frames_per_second()],14,MILK,false,1)

func garage():
	var deep=Color(0.014,0.044,0.085,0.98)
	var clear=Color(0.014,0.044,0.085,0)
	var left=width*0.14
	var right=width*0.54
	var margin=rect_position.y/k
	box(0,-margin,left,600+2*margin,deep)
	draw_polygon(PoolVector2Array([Vector2(left,-margin),Vector2(right,-margin),Vector2(right,600+margin),Vector2(left,600+margin)]),PoolColorArray([deep,clear,clear,deep]))
	draw_polygon(PoolVector2Array([Vector2(0,445),Vector2(width,445),Vector2(width,600+margin),Vector2(0,600+margin)]),PoolColorArray([clear,clear,deep,deep]))
	logo()
	button("hour",width-m-482,27,112,50,g.HOURS[g.cfg.daytime]+"   ›",true)
	button("lab",width-m-363,27,194,50,"PERFORMANCE LAB")
	button("options",width-m-162,27,162,50,"PENGATURAN")
	var id=g.cfg.car
	txt(m,126,"MY GARAGE     /     0%d   —   07" % (id+1),16,TEAL)
	txt(m,194,MODELS[id],63,MILK,true)
	txt(m,226,["KUPE    /    SPORT","GRAND TOURER","RALLY    /    TURBO","MID ENGINE    /    SUPER","DRIFT    /    RWD","SPORT SEDAN    /    AWD","MUSCLE    /    V8"][id],17)
	var v=g.race.player
	for i in range(3):
		var y=269+i*30
		txt(m,y,["TENAGA","KEMUDI","GRIP"][i],14,MUTE)
		var fraction=[v.POWER[id]/420.0,v.TURN[id]/.63,v.GRIP[id]/15][i]
		for j in range(16): panel(m+97+j*11,y-10,10,8,TEAL if j/16.0<fraction else SOFT,2)
	txt(m,367,"%s kW    /    %s Nm    /    %s kg"%[v.POWER[id],v.TORQUE[id],v.MASS[id]],16,MILK)
	txt(m,401,"REKOR    "+(g.race.clock(g.cfg.personal()) if g.cfg.personal()>0 else "--:--.---"),16,MUTE)
	var w=(width-2*m)/7
	for i in range(7): button("model"+str(i),m+i*w,424,w-3,55,MODELS[i],id==i)
	if not OS.has_feature("player_edition"): button("studio",width-m-228,88,228,47,"DEVELOPER STUDIO   ›")
	button("custom",m,497,171,62,"CUSTOMIZE")
	button("rotate",m+178,497,121,62,"PUTAR 45°")
	button("explore",width-m-436,497,200,62,"FREE DRIVE",false,true)
	button("quick",width-m-228,497,228,62,"QUICK RACE   ›",true,true)

func setup():
	var o=g.cfg.options
	var w=g.race.weather
	box(0,0,414,600,FOG)
	txt(m,68,"FREE DRIVE" if g.free else "QUICK RACE",46,MILK,true)
	txt(m,103,MODELS[g.cfg.car]+"    /    "+("2.884 M" if o.map else "739 M"),17,TEAL)
	var actions=["map","traffic" if g.free else "laps","difficulty","hour","climate","weather"]
	var labels=[g.MAPS[o.map],("AI LALU LINTAS" if o.traffic else "SENDIRI") if g.free else "%d PUTARAN   /   6 MOBIL"%o.laps,"AI    /    "+g.race.Brain.LEVELS[o.difficulty],g.HOURS[g.cfg.daytime],"CUACA    /    "+w.MODES[o.climate],w.NAMES[o.weather] if o.climate!=1 else "ACAK SAAT MULAI"]
	for i in range(6): button(actions[i],m,125+i*56,310,50,labels[i]+"    ›",i==0)
	button("back",m,488,115,63,"KEMBALI")
	button("start",m+119,488,191,63,"MULAI    ›",true,true)

func custom():
	box(0,0,m+334,600,FOG)
	txt(m,63,"CUSTOMIZE",44,MILK,true)
	txt(m,95,MODELS[g.cfg.car]+"     /     OTOMATIS DISIMPAN",15,TEAL)
	var d=g.cfg.kits[g.cfg.car]
	var keys=["finish","wheel","rim","caliper","spoiler","body","height","tint"]
	var labels=["CAT","VELG","WARNA","KALIPER","SAYAP","KIT","TINGGI","KACA"]
	for i in range(8):
		var value=d.get(keys[i],0)
		var label=["GLOSS","METAL","MATTE"][value] if i==0 else str(value)
		button(keys[i],m+(i%2)*158,115+int(i/2)*60,154,54,labels[i]+"   /   "+label)
	txt(m,386,"WARNA BODI",14,MUTE)
	txt(m+152,386,"PLAT    /    7 KARAKTER",14,MUTE)
	button("defaults",m,466,153,49,"RESET MOD")
	button("rotate",m+159,466,153,49,"PUTAR 45°")
	button("back",m,522,312,53,"SELESAI",true,true)

func options():
	box(-width,-600,width*3,1800,Color(0.01,0.02,0.04,0.6))
	var x=width/2
	box(x-337,44,674,514,INK)
	box(x-337,44,674,4,TEAL)
	txt(x-304,112,"JEDA" if g.state=="pause" else "PENGATURAN",45,MILK,true)
	txt(x+302,103,g.driver+"   /   TARGET "+str(Engine.target_fps)+" FPS",16,TEAL,false,2)
	txt(x-300,150,"GRAFIS    /    %d × %d" % [g.world.size.x,g.world.size.y],15,MUTE)
	for i in range(5): button("q"+str(i),x-300+i*121,169,116,53,LEVELS[i],g.cfg.quality==i)
	button("adaptive",x-300,241,293,52,"ADAPTIF     "+("ON" if g.cfg.adaptive else "OFF"))
	button("mute",x+4,241,295,52,"AUDIO     "+("OFF" if g.cfg.muted else "ON"))
	if g.state=="pause":
		button("restart",x-300,311,600,54,"ULANGI BALAPAN")
		button("garage",x-300,382,600,54,"KEMBALI KE GARASI")
	else:
		var o=g.cfg.options
		var actions=["control","manual","camera","volume","sensitivity","deadzone","wheel_side","calibrate"]
		var labels=[g.CONTROLS[o.control],"MANUAL" if o.manual else "OTOMATIS",g.CAMERAS[o.camera],"VOL  %d%%"%(o.volume*20),"SENS   %d"%(o.sensitivity+1),"ZONA   %d"%o.deadzone,"POS   %d"%(o.wheel_side+1),"KALIBRASI"]
		for j in range(8): button(actions[j],x-300+(j%4)*151,309+int(j/4)*57,146,51,labels[j])
		button("assist",x-300,421,295,48,"AUTO GAS    /    "+["OFF","60%","82%","100%"][o.assist],o.assist>0)
		button("fps",x+4,421,295,48,"TARGET FPS    /    "+["PROFIL","30","60","90","120"][o.fps])
		txt(x-299,492,"REM ditahan untuk mundur. GAS untuk maju lagi. Target FPS mengikuti batas HP.",14,MUTE)
	button("back",x-300,499,600,49,"LANJUT" if g.state=="pause" else "KEMBALI",true,true)

func results():
	box(-width,-600,width*3,1800,Color(0.01,0.032,0.05,0.59))
	var x=width/2
	var won=g.race.leading()
	var color=TEAL if won else FIRE
	box(x-301,64,602,467,INK)
	box(x-301,64,602,4,color)
	txt(x,116,g.MAPS[g.cfg.options.map]+"    /    "+MODELS[g.cfg.car],17,color,false,1)
	txt(x,212,"JUARA 1" if won else "POSISI %d"%g.race.rank_of(0),90,MILK,true,1)
	txt(x,267,g.race.clock(g.race.times[0]),42,color,true,1)
	txt(x,306,"%d LAP   /   %d GERBANG   /   PENALTI +%d dtk"%[g.race.rounds,g.race.gates[0],g.race.penalty],16,MUTE,false,1)
	txt(x,358,"REKOR BARU" if g.record else "REKOR PRIBADI",15,MUTE,false,1)
	txt(x,398,g.race.clock(g.cfg.personal()) if g.cfg.personal()>0 else "--:--.---",32,MILK,true,1)
	button("garage",x-256,433,247,62,"GARASI",false,true)
	button("restart",x+5,433,250,62,"BALAP LAGI",true,true)

func play():
	if g.shop.state in ["opening","ready"]:
		txt(width*.5,131,"A1   /   LURUSKAN MOBIL   ·   < 20 KM/J",18,TEAL,true,1)
	if g.shop.state=="outside" and g.shop.inhibit and g.shop.frame.origin.distance_to(g.race.player.pos)<12:
		txt(width*.5,131,"A1    ·    GAS UNTUK MASUK LAGI    /    REM UNTUK MUNDUR",17,TEAL,true,1)
	var race=g.race
	var v=race.player
	var x=width/2
	panel(m,24,254,81,FOG)
	var o=g.cfg.options
	txt(m+21,57,"FREE" if g.free else "P%d / %d"%[race.rank_of(0),race.count],27,TEAL,true)
	txt(m+110,55,g.MAPS[o.map] if g.free else "LAP  %d / %d"%[1+int(race.gates[0]/race.SECTORS),race.rounds],15)
	txt(m+21,92,"%d m"%v.distance if g.free else race.clock(race.elapsed()-race.laps_start[0]),29,MILK,true)
	minimap(race)
	button("cam",width-m-261,24,82,56,"CAM")
	button("reset",width-m-173,24,94,56,"RESET")
	button("pause",width-m-72,24,72,56,"II",false,true)
	panel(x-127,29,254,44,FOG)
	var next=(race.gates[0]+1)%race.SECTORS
	var dist=max(0,(race.gates[0]+1)*TAU/race.SECTORS-race.current[0])*g.R.radius(g.R.angle(v.pos))
	txt(x,58,race.weather.NAMES[race.weather.index] if g.free else ("FINIS" if next==0 else "CP  %02d"%next)+"   /   ~%d m"%dist,19,TEAL,false,1)
	box(x-113,71,226,3,SOFT)
	box(x-113,71,226*clamp(race.current[0]/(TAU*race.rounds),0,1),3,TEAL)
	if o.control==1:
		var hub=Vector2(m+94+o.wheel_side*60,464)
		zones.wheel=Rect2(hub-Vector2.ONE*94,Vector2.ONE*188)
		draw_circle(hub,92,FOG)
		draw_arc(hub,79,0,TAU,42,TEAL,6,true)
		for j in range(3): draw_line(hub,hub+Vector2.DOWN.rotated(-g.wheel_input*1.6+j*TAU/3)*77,MILK,7,true)
	elif o.control==2 and g.tilt_ok:
		button("calibrate",m,470,175,60,"KALIBRASI")
	else:
		for i in range(2):
			var pos=m+i*115
			var id="left" if i==0 else "right"
			zones[id]=Rect2(pos,437,105,115)
			var active=held.values().has(id)
			panel(pos,437,105,115,TEAL if active else FOG)
			var d=1 if i==0 else -1
			for s in [-1,1]: draw_line(Vector2(pos+52-d*10,493),Vector2(pos+52+d*12,493+s*22),INK if active else MILK,6,true)
	if v.manual:
		button("down",width-m-224,337,101,57,"−",false,true)
		button("up",width-m-116,337,116,57,"+",false,true)
	if g.mode in [1,2] and race.weather.values[1]>.25 and not (race.port and g.R.tunnel(g.R.angle(v.pos))):
		for i in [-1,1]:
			var root=Vector2(x+i*126,529)
			draw_line(root,root+Vector2.UP.rotated(1.2*sin(race.ticks*.097))*240,INK,4,true)
	if g.qa=="":
		button("assist",width-m-175,88,175,44,"AUTO GAS  "+["OFF","60%","82%","100%"][o.assist],o.assist>0)
	button("drift",width-m-334,320 if width<1020 else 391,97,68,"DRIFT",held.values().has("drift"))
	button("brake",width-m-228,437,103,115,"REM / R")
	button("gas",width-m-116,403,116,149,"GAS",false,true)
	if held.values().has("gas"): box(width-m-112,544,85,3,MILK)
	box(width-m-108,540,85,4,TEAL)
	box(width-m-221,540,80,4,FIRE)
	panel(x-124,458,248,96,FOG)
	txt(x-11,527,"%03d" % int(abs(v.speed)*3.6),72,MILK,true,1)
	txt(x-94,514,"R" if v.gear()<0 else str(v.gear()),33,TEAL,true,1)
	txt(x+54,517,"KM/H",14,MUTE)
	for i in range(25): box(x-109+i*8.2,537,7,5,(FIRE if i>20 else TEAL) if i/25.0<v.rpm()/7400.0 else SOFT)
	if g.state=="count":
		txt(x,264,str(int(ceil(g.countdown/60.0))),122,MILK,true,1)
	elif g.message!="" or race.wrong_way:
		panel(x-154,113,308,48,FOG)
		txt(x,146,"SALAH ARAH" if race.wrong_way else g.message,24,FIRE if race.wrong_way else TEAL,true,1)

func touch(id,position,pressed,drag=false):
	held.erase(id)
	var p=(position-rect_position)/k
	if g.shop.locked() and g.state=="play": return
	if g.qa=="" and not g.recording and g.orb.touch(g,id,p,pressed,drag): return
	if not pressed or not g.qa in ["","lab"] or g.recording: return
	for key in zones:
		if not zones[key].has_point(p): continue
		if key=="wheel" and g.state!="custom":
			held[id]=key
			g.wheel_input=clamp((zones[key].position.x+94-p.x)/72.0,-1,1)
		elif key in ["left","right","gas","brake","drift"]:
			held[id]=key
		elif not drag:
			g.command(key)
		return

func axes():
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

var map_points=PoolVector2Array()
var map_id=-1
func minimap(r):
	var c=Vector2(m+74,186)
	var scale_map=.12 if r.port else .454
	if map_id!=int(r.port):
		map_id=int(r.port)
		map_points=PoolVector2Array()
		for j in range(129):
			var p=r.R.at(j*TAU/128)
			map_points.append(Vector2(p.x,p.z)*scale_map)
	draw_circle(c,69,Color(.01,.04,.08,.64))
	draw_set_transform(c,0,Vector2.ONE)
	draw_polyline(map_points,MUTE,2,true)
	if r.port and g.free:
		var d=r.R.PLAN
		var axes=Vector2(scale_map,-scale_map)
		draw_arc(d.ring*axes,19*scale_map,0,TAU,18,TEAL,1.4,true)
		for j in range(0,d.route.size()-1,4):
			var pt=d.route[min(j+4,d.route.size()-1)]
			draw_line(d.route[j]*axes,pt*axes,TEAL,1.6)
		draw_line(Vector2(429,117)*axes,Vector2(d.AISLE,117)*axes,TEAL,1.5)
		draw_line(Vector2(d.AISLE,91)*axes,Vector2(d.AISLE,136)*axes,TEAL,1.5)
		for t in r.R.EXITS:
			var p=r.R.at(t)
			var q=r.R.at(t,-48)
			draw_line(Vector2(p.x,p.z)*scale_map,Vector2(q.x,q.z)*scale_map,TEAL,2)
	for i in range(r.count-1,-1,-1):
		var p=r.grid[i].pos
		draw_circle(Vector2(p.x,p.z)*scale_map,4 if i==0 else 2.6,TEAL if i==0 else FIRE)
	slide_by(0)
