extends Spatial
# A1 in the local frame of the south shutter. +Z points back out to the street.
const B=preload("res://batch.gd")
const P=preload("res://velora.gd")
const INK=Color("263341")
const RED=Color("d34331")
const LINE=Color("edac42")
const WHITE=Color("eceae3")
const METAL=Color("96a5b4")
const BLUE=Color("15898e")
var shell=B.new()
var light=B.new()
var shop=B.new()
var shutter
var interior=Spatial.new()
var mat=B.flat()
var lit=B.flat()
var parked=false
func box(m,x,y,z,w,h,d,c):
	m.box(Vector3(x,y,z),Vector3(w,h,d)*.5,c)

func ring(at,r,wire,c):
	for i in range(16):
		var a=Vector3(sin(i*PI/8),cos(i*PI/8),0)*r
		var b=a.rotated(Vector3.BACK,PI/8)
		shop.panel(at+a,at+b,at+b+b.normalized()*wire,at+a+a.normalized()*wire,c)

func build():
	transform=P.shop_frame()
	add_child(interior)
	# Casing, stripes, roller housing, glazed shutter, luminous hand-painted A1.
	for side in [-1,1]:
		box(shell,side*3.99,2.56,.22,.42,5.14,.56,INK)
		box(shell,side*3.81,2.54,.52,.046,5.08,.06,METAL)
		for j in range(7):
			box(shell,side*4.04,.24+j*.37,.54,.29,.18,.06,LINE)
		box(shell,side*4.5,.6,.95,.24,1.2,.24,LINE)
		box(shell,side*4.5,.94,.95,.25,.18,.25,INK)
		box(light,side*3.67,2.5,.55,.065,5,.09,Color("66ffdb"))
		for i in range(4):
			box(shell,side*3.63,.04,1+i*3,.11,.022,2.4,WHITE)
	box(shell,0,5.58,.3,8.65,1.24,.91,INK)
	box(shell,0,6.23,.34,8.93,.11,1.05,RED)
	for i in range(3):
		for side in [-1,1]:
			box(light,side*(2.07+.58*i),5.6,.77,.31,.59,.05,BLUE.lightened(i*.2))
	for q in [[-.69,5.54,.12,.68],[-.17,5.54,.12,.68],[-.43,5.87,.64,.11],[-.43,5.56,.64,.1],[.45,5.55,.13,.73],[.36,5.87,.22,.11],[.45,5.21,.46,.10]]:
		box(light,q[0],q[1],.79,q[2],q[3],.06,WHITE)
	var door=B.new()
	for i in range(20):
		var y=.125+.25*i
		box(door,0,y,.12,7.6,.25,.16,BLUE if i in [1,2] else (INK if i in [0,10,11,12] else METAL))
		for side in [-1,1]: box(door,0,y+.10,.12+side*.09,7.6,.035,.038,INK)
	for j in range(6): box(door,j*1.16-2.9,2.875,.23,1.02,.47,.05,Color("829eb4"))
	shutter=door.emit(self,mat)
	shell.emit(self,mat)
	light.emit(self,lit)
	# Lit epoxy floor, drain grates and recessed centre pad. No thresholds.
	box(shop,0,-.095,-11,16.4,.16,22,Color("828d93"))
	box(shop,0,-.008,-10,5.72,.016,8.4,Color("49565d"))
	for i in range(11):
		box(shop,0,.003,-i*2,16,.006,.028,Color("626e77"))
	for i in range(-3,4): box(shop,i*2,.005,-11,.022,.008,22,Color("677079"))
	for side in [-1,1]:
		box(shop,side*2.74,.016,-8,.09,.012,13,LINE)
		box(shop,side*8,3.91,-11,.21,7.95,22,Color("afb6b7"))
		box(shop,side*7.85,1.03,-11,.12,2.1,22,INK)
		box(shop,side*7.82,2.23,-11,.15,.22,22,BLUE)
		for j in range(16): box(shop,side*2.4,.021,-6.36-j*.48,.42,.01,.14,WHITE)
		for j in range(5):
			var z=-3-j*4
			box(shop,side*7.63,3.9,z,.39,7.8,.29,INK)
			box(shop,side*7.38,4.1,z,.12,1.9,.24,Color("ffe0a3"))
			box(shop,side*3.3,7.33,z,.45,.19,3.3,INK)
			box(shop,side*3.3,7.21,z,.39,.07,3.17,Color(1.42,1.55,1.68))
			box(shop,side*3.3,7.68,z,.054,.63,.06,METAL)
		# Clear central bay. Side benches, drawer banks, handle rails, tools.
		for j in range(3):
			var z=-6-j*4.7
			box(shop,side*7.12,.67,z,1.13,1.28,3.86,RED if j!=1 else BLUE)
			box(shop,side*7.07,1.36,z,1.29,.13,3.94,Color("cca16b"))
			box(shop,side*7.64,2.43,z,.13,1.82,3.92,Color("434f57"))
			box(shop,side*7.52,3.46,z,.64,.077,3.96,WHITE)
			for k in range(7):
				box(shop,side*6.52,.17+.164*k,z,.05,.038,3.77,INK)
				for s in [-1,1]: box(shop,side*6.46,.24+.164*k,z+s,.05,.03,1.1,METAL)
			for k in range(11):
				var u=z-1.47+.29*k
				box(shop,side*7.51,2.6,u,.06,.33+.08*(k%5),.054,METAL)
				box(shop,side*7.46,2.3,u,.1,.21,.09,LINE if k%3 else RED)
				box(shop,side*7.5,2.82+.042*(k%5),u,.1,.15,.16,METAL)
			for k in range(4):
				box(shop,side*6.98,1.62,z+k*.32,.2,.39,.24,[BLUE,RED,WHITE,LINE][k])
				box(shop,side*6.98,1.84,z+k*.32,.1,.07,.1,INK)
		# Floor jack, lift columns and folded arms, extinguisher.
		box(shop,side*5.91,.18,-17, .7,.32,1.8,LINE)
		box(shop,side*5.91,.72,-17.74,.09,1.22,.09,INK)
		box(shop,side*5.65,2,-18.6,.54,4,.57,BLUE)
		box(shop,side*5.65,.24,-18.6,1.42,.23,.53,LINE)
		box(shop,side*5.4,.84,-.64,.36,1.16,.39,RED)
		box(shop,side*5.4,.82,-.64,.38,.24,.41,WHITE)
		box(shop,side*5.4,1.47,-.64,.29,.12,.14,INK)
	box(shop,0,7.99,-11,16,.25,22,INK)
	box(shop,0,4,-22,16,8,.21,Color("687986"))
	for j in range(6):
		box(shop,0,7.59,-2-j*3.7,16,.21,.12,METAL)
		box(shop,0,.006,-1.1-j*.07,5.6,.01,.04,INK)
	for i in range(3):
		box(shop,0,.38+i*1.28,-21,9.6,.1,1,LINE)
		for j in range(7):
			var t=Vector3(-4+j*1.3,.97+i*1.28,-20.47)
			if i==2:
				shop.box(t,Vector3(.5,.48,.32),Color("bc9465"))
				shop.box(t+Vector3.BACK*.34,Vector3(.2,.09,.015),WHITE)
			else:
				ring(t,.29,.28,Color("161c25"))
				ring(t+Vector3.BACK*.02,.30,.056,METAL)
	for j in range(4): box(shop,-4.84+3.2*j,2,-21,.095,4,1,INK)
	for i in range(4):
		ring(Vector3(5.3,1.8,-.64-.03*i),.41+i*.044,.044,RED)
	for i in range(5):
		box(shop,0,5.3+i*.18,-21.8,6.8-i*.68,.09,.1,BLUE.lightened(i*.11))
	# Horizontal air tank, rubber feet and motor housing.
	for j in range(14):
		var v=Vector3(.47,0,0).rotated(Vector3.BACK,j*TAU/14)
		var a0=Vector3(-6,.71,-2.3)+v
		var a1=Vector3(-6,.71,-2.3)+v.rotated(Vector3.BACK,TAU/14)
		shop.panel(a0,a1,a1-Vector3.BACK*1.7,a0-Vector3.BACK*1.7,RED.lightened(.22*v.y))
	box(shop,-6,.17,-3.1,.63,.34,1.32,INK)
	box(shop,-6,1.35,-3.1,.47,.38,.75,METAL)
	shop.emit(interior,lit)
	lit.albedo_color=Color(1.19,1.16,1.11)
	interior.visible=false

func update(eye,hour,inspection):
	var d=translation.distance_squared_to(eye)
	visible=d<165*165 or inspection
	interior.visible=visible and (parked or shutter.translation.y>.001 or (inspection and d<48*48))
	if visible: mat.albedo_color=Color(.55,.64,.77) if hour==3 else Color.white
