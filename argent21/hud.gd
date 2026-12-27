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
const MODELS=["VANTA R","ELARA GT","NIVRA S"]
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

func txt(x,y,s,size,col=MILK,bold=false,align=0):
	var font=face(size,bold)
	var length=font.get_string_size(s).x/2
	draw_set_transform(Vector2(x-align*length*0.5,y),0,Vector2.ONE*0.5)
	draw_string(font,Vector2.ZERO,s,col)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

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
	txt(m+171,58,"/    LAKE ARGENT",14,MUTE)

func _draw():
	if not g: return
	zones.clear()
	if g.state=="lab" or g.qa=="lab":
		g.lab.draw(self)
		return
	match g.state:
		"garage": garage()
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
	button("hour",width-m-554,27,162,52,g.HOURS[g.cfg.daytime]+"     ›",true)
	button("lab",width-m-385,27,205,52,"PERFORMANCE LAB")
	button("options",width-m-172,27,172,52,"PENGATURAN")
	var id=g.cfg.car
	txt(m,125,"GARASI     /     0%d   —   03" % (id+1),16,TEAL)
	txt(m,209,MODELS[id],86,MILK,true)
	txt(m,243,["KUPE  /  Respons lincah","GRAND TOURER  /  Torsi tinggi","HATCH RALI  /  Grip tinggi"][id],18)
	for i in range(3):
		var y=290+i*35
		txt(m,y,["TENAGA","KEMUDI","GRIP"][i],14,MUTE)
		var fraction=[[0.75,0.94,0.91],[0.95,0.75,0.83],[0.68,1.0,0.97]][id][i]
		for j in range(16):
			panel(m+97+j*11,y-10,10,8,(TEAL if id==0 else FIRE) if j/16.0<fraction else SOFT,2)
	txt(m,407,"REKOR PRIBADI",14,MUTE)
	txt(m,453,g.race.clock(g.cfg.best[id]) if g.cfg.best[id]>0 else "--:--.---",43,MILK,true)
	for i in range(3): button("model"+str(i),m+i*134,490,127,66,MODELS[i],id==i,true)
	button("start",width-m-245,483,245,76,"MULAI BALAP    ›",true,true)
	if width>=1010:
		txt(width-m-264,515,"739 M    /    1 PUTARAN",17,MILK,false,2)
		txt(width-m-264,538,"7 CHECKPOINT  +  FINIS",14,MUTE,false,2)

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
		txt(x-299,343,"Tahan GAS untuk maju dan panah untuk berbelok.",19)
		txt(x-299,382,"Tahan REM setelah berhenti untuk mundur.",19)
		txt(x-299,421,"RESET mengembalikan mobil ke gerbang terakhir (+2 detik).",18)
	button("back",x-300,460,600,65,"LANJUT" if g.state=="pause" else "KEMBALI",true,true)

func results():
	box(-width,-600,width*3,1800,Color(0.01,0.032,0.05,0.59))
	var x=width/2
	var won=g.race.leading()
	var color=TEAL if won else FIRE
	box(x-301,64,602,467,INK)
	box(x-301,64,602,4,color)
	txt(x,116,"LAKE ARGENT    /    "+MODELS[g.cfg.car],17,color,false,1)
	txt(x,212,"JUARA 1" if won else "POSISI 2",90,MILK,true,1)
	txt(x,267,g.race.clock(g.race.times[0]),42,color,true,1)
	txt(x,306,"7 / 7 CHECKPOINT     •     PENALTI +%d dtk" % g.race.penalty,16,MUTE,false,1)
	txt(x,358,"REKOR BARU" if g.record else "REKOR PRIBADI",15,MUTE,false,1)
	txt(x,398,g.race.clock(g.cfg.best[g.cfg.car]) if g.cfg.best[g.cfg.car]>0 else "--:--.---",32,MILK,true,1)
	button("garage",x-256,433,247,62,"GARASI",false,true)
	button("restart",x+5,433,250,62,"BALAP LAGI",true,true)

func play():
	var race=g.race
	var v=race.player
	var x=width/2
	panel(m,24,254,81,FOG)
	txt(m+21,57,"P%d / 2" % (1 if race.leading() else 2),28,TEAL,true)
	txt(m+101,56,"GERBANG   %d / 7" % min(7,race.gates[0]),16)
	txt(m+21,92,race.clock(race.elapsed()),31,MILK,true)
	button("cam",width-m-261,24,82,56,"CAM")
	button("reset",width-m-173,24,94,56,"RESET")
	button("pause",width-m-72,24,72,56,"II",false,true)
	panel(x-127,29,254,44,FOG)
	var dist=round(max(0,(race.gates[0]+1)*TAU/8.0-race.current[0])*117.67)
	txt(x,58,("FINIS" if race.gates[0]>=7 else "CP  0%d" % (race.gates[0]+1))+"    /    %d m" % dist,19,TEAL,false,1)
	var progress=clamp(race.current[0]/TAU,0,1)
	box(x-113,71,226,3,SOFT)
	box(x-113,71,226*progress,3,TEAL)
	for i in range(2):
		var pos=m+i*115
		var id="left" if i==0 else "right"
		zones[id]=Rect2(pos,437,105,115)
		var active=held.values().has(id)
		panel(pos,437,105,115,TEAL if active else FOG)
		var d=1 if i==0 else -1
		for s in [-1,1]:
			draw_line(Vector2(pos+52-d*10,493),Vector2(pos+52+d*12,493+s*22),INK if active else MILK,6,true)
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
	if not pressed or not g.qa in ["","lab"] or g.recording: return
	var p=(position-rect_position)/k
	for key in zones:
		if not zones[key].has_point(p): continue
		if key in ["left","right","gas","brake"]:
			held[id]=key
		elif not drag:
			g.command(key)
		return

func axes():
	var a=held.values()
	return Vector3(float(a.has("gas") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)),float(a.has("brake") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)),float(a.has("left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))-float(a.has("right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)))
