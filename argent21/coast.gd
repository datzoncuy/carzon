extends Reference
# Site details are baked into their host district. The handful of animated
# pieces share material batches; no timers or particles per building.
const B=preload("res://batch.gd")
const Y=Vector3.UP
const MILK=Color("eceadd")
const RED=Color("d64e33")
const GOLD=Color("fbae37")
const INK=Color("324052")
const BLUE=Color("16a6a3")
var umbrellas=B.new()
var beacons=B.new()
var steam=B.new()
var warning=B.flat()
var vapour=ShaderMaterial.new()
var beach
var vents
var blink

func finish(h):
	beach=umbrellas.emit(h,h.stone)
	blink=beacons.emit(h,warning)
	vapour.shader=preload("res://steam.shader")
	vapour.set_shader_param("plume",preload("res://art/plume.png"))
	vents=steam.emit(h,vapour)
	vents.extra_cull_margin=31

func tick(h,eye,hour):
	beach.visible=hour!=3 and eye.distance_squared_to(Vector3(-180,0,300))<260*260
	var emit=eye.distance_squared_to(Vector3(23,33,-332))<350*350
	vents.visible=emit
	if emit: vapour.set_shader_param("night",hour==3)
	var a=.28+1.84*smoothstep(.48,.94,sin(h.elapsed*3.16))
	warning.albedo_color=Color(a,a,a)

func warning_lights(h):
	for loc in [Vector3(0,34.46,0),Vector3(-28.63,25.52,3),Vector3(28.63,25.52,-3)]:
		var p=h.p(loc.x,loc.y,loc.z)
		h.tube(h.a,p-Y*.64,p,.22,.22,INK)
		h.tube(beacons,p,p+Y*.61,.36,.24,Color(2,.058,.025))
		h.tube(beacons,p+Y*.61,p+Y*.82,.24,.045,Color(2,.19,.08))

func vent(h,w,i):
	var top=h.p(0,25+i%9,w)
	var y=top+Y*1.9
	h.tube(h.a,top-Y*.15,top+Y*.08,4.24,4.24,INK,14)
	h.tube(h.a,top,y,2.16,1.41,MILK,12)
	h.tube(h.a,y-Y*.28,y,1.59,1.59,RED,12)
	for k in range(12):
		var offset=Vector2(k*2,0)
		steam.quad(y-h.x*2+Y*2,y+h.x*2+Y*2,y+h.x*2-Y*2,y-h.x*2-Y*2,Color.white,offset,offset+Vector2.ONE)

func beach_end(h):
	# Exact end of the bridge's open channel at station 595. Both flanks
	# run down from quay height to below the waterline, away from traffic.
	h.frame(595*TAU/896)
	for d in [-1,1]:
		for j in range(16):
			var u=d*(10+j*3.91)
			var v=u+d*3.91
			var l=13.6+1.52*sin(j*1.36)
			var n=13.6+1.52*sin((j+1)*1.36)
			var brow=Color("e5bf88").darkened(.032*cos(j))
			var foot=Color("bd9264")
			h.a.panel(h.p(u,-.12,.28),h.p(v,-.12,.28),h.p(v,-1.33,-3),h.p(u,-1.33,-3),brow)
			h.a.panel(h.p(u,-1.33,-3),h.p(v,-1.33,-3),h.p(v,-2.14,-10),h.p(u,-2.14,-10),brow)
			h.a.panel(h.p(u,-2.14,-10),h.p(v,-2.14,-10),h.p(v,-3.62,-n),h.p(u,-3.62,-l),foot)
			if j in [1,5,10,14]:
				h.coastal_tree(h.p(u,-1.53,-3.4),4.8+j*.17,145+j,1)
			if j%3!=1: continue
			var pole=h.p(v,-1.77,-6.22)
			var color=[RED,BLUE,GOLD][(j/3+int(d==1))%3]
			h.tube(umbrellas,pole,pole+Y*2.66,.052,.04,MILK,7)
			for k in range(12):
				var a=h.x.rotated(Y,k*TAU/12)
				var b=a.rotated(Y,TAU/12)
				var c=color if k%2 else MILK
				var rim=pole+Y*2.14
				umbrellas.panel(pole+Y*2.72,rim+a*1.86,rim+b*1.86,pole+Y*2.72,c)
				umbrellas.panel(rim+a*1.86,rim+b*1.86,rim+b*1.86-Y*.16,rim+a*1.86-Y*.16,c.darkened(.17))
				var ball=pole-h.x*1.42+Y*.34-h.z*.75
				umbrellas.panel(ball+a*.36,ball+b*.36,ball+Y*.36,ball+a*.36,c)
				umbrellas.panel(ball+b*.36,ball+a*.36,ball-Y*.36,ball+b*.36,c.darkened(.15))
			for k in range(8):
				var q=pole+h.x*.92-h.z*1.44-Y*.135+(h.z+Y*.116)*k*.29
				umbrellas.panel(q,q+h.x*1.16,q+h.x*1.16+(h.z+Y*.116)*.29,q+(h.z+Y*.116)*.29,MILK if k%4==1 else color)

func court(h,i,t,n):
	if i==6:
		h.frame(.043,-48)
		var c=h.origin
		# Service turning head, R12.8, road mouth toward increasing station.
		for k in range(36):
			var u=h.x.rotated(Y,k*TAU/36)
			var v=u.rotated(Y,TAU/36)
			var p0=c+u*12.8
			var p1=c+v*12.8
			h.a.panel(c,p0,p1,c,Color("505966"))
			h.b.panel(c+u*8.3+Y*.018,c+v*8.3+Y*.018,c+v*8.53+Y*.018,c+u*8.53+Y*.018,MILK if k%3 else GOLD)
			if h.z.dot(u+v)>1.06: continue
			h.a.panel(p0,p1,p1+Y*.53,p0+Y*.53,GOLD if k%2 else INK)
			h.b.panel(p0+Y*.53,p1+Y*.53,p1+Y*.53+v*.49,p0+Y*.53+u*.49,MILK)
			if k%3==0: h.b.box(p0+Y*.42,Vector3(.1,.5,.1),RED)
		h.frame(t)
	if i<7 or i>=97: return
	var gate=h.R.exit_at(t)
	var wide=h.R.apron(t)
	# No passable exit without a marked mouth or a visible limit.
	if gate or wide:
		for boundary in [t,n]:
			var other=t-.00001 if boundary==t else n+.00001
			if (gate and h.R.exit_at(other)) or (wide and h.R.apron(other)): continue
			for j in range(6):
				var side=-39.6+j*(5.17 if gate else 4.2)
				var p0=h.R.at(boundary,side)
				var p1=h.R.at(boundary,side+(5.17 if gate else 4.2))
				var hue=MILK if j%2 else RED
				var rail=Y*.84
				var strip=h.z*.23
				h.a.panel(p0-Y*.1,p1-Y*.1,p1+rail,p0+rail,hue)
				h.a.panel(p0+rail-strip,p1+rail-strip,p1+rail+strip,p0+rail+strip,hue)
				h.b.box(p0+Y*.48,Vector3(.12,.63,.12),INK)
				h.block(h.lamps,side,1.04,(p0-h.origin).dot(h.z),.123,.06,.12,GOLD)
				if wide:
					var u=h.R.at(boundary,-56-j*4.6)
					var v=h.R.at(boundary,-56-(j+1)*4.6)
					h.a.panel(u,v,v+Y*.47,u+Y*.47,RED if j%2 else MILK)
		if i%2==0 and gate:
			h.band(h.b,t,t+.0019,-17,-11,-.023,-.023,MILK)
		if gate:
			for u in [-36,-29,-22]:
				h.band(h.b,t+.001,t+.0018,u,u+3.9,-.025,-.025,INK)
			if i in [11,48,88]:
				for side in [-1,1]:
					h.rod(h.b,h.p(-30,-.015,-4),h.p(-28,-.015,-4+side*1.1),.15,GOLD)
					h.rod(h.b,h.p(-23,-.015,4),h.p(-25,-.015,4+side*1.1),.15,GOLD)
			h.band(h.a,t,n,-56,-56,-.055,.58,INK if i%2 else GOLD)
		if wide:
			h.band(h.a,t,n,-84,-84,-.06,.55,RED if i%2 else MILK)
			h.band(h.a,t,n,-14,-14,-.06,.55,RED if i%2 else MILK)
			if i in [31,41]:
				h.block(h.a,-15.5,.34,0,1.15,.46,2.8,INK)
				h.coastal_tree(h.p(-15.43,.73,0),5.46,i,2)
			if i%2==0:
				h.band(h.b,t,t+.00045,-22,-16,-.014,-.014,MILK)
				h.block(h.b,-15,.32,0,.12,.41,.12,GOLD)
	# Islands, pumps, vending kiosks, fuel price pylons and directional arrows.
	if i in [11,36,48,88]:
		var u=-66 if i==36 else -59
		h.block(h.a,u,2.17,0,.18,2.23,.9,INK)
		h.block(h.lamps,u+.19,3.85,0,.04,.39,.82,BLUE)
		for k in range(4):
			h.block(h.b,u+.22,3.0-k*.43,0,.04,.115,.59-k*.06,MILK if k%2 else GOLD)
		for side in [-1,1]:
			h.rod(h.b,h.p(-44,-.01,-2),h.p(-44+side*.91,-.01,-.7),.11,MILK)
			h.rod(h.b,h.p(-52,-.01,2),h.p(-52+side*.91,-.01,.7),.11,MILK)
		if i==36:
			for side in [-1,1]:
				h.block(h.b,u,1.37,side*4,.83,.48,.71,MILK)
				h.block(h.b,u+.86,1.43,side*4,.04,.24,.47,INK)
				h.block(h.lamps,u+.91,1.43,side*4,.03,.13,.36,BLUE)
				h.block(h.b,u,.05,side*4,1.23,.13,1.82,INK)
				h.block(h.lamps,u,4.58,side*4,4,.05,.19,MILK)
				h.fixture(h.p(u,4.53,side*4),h.p(u,0,side*4),8,Color("c6e8ff"))
		else:
			h.frame(t,-67)
			h.parking_group(900+i,0,0,0,4)
			h.frame(t)
			h.block(h.b,-61,.22,6,3.2,.36,1.13,INK)
			h.coastal_tree(h.p(-61,.48,6),5.7,i+1,2)
