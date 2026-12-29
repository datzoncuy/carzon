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
	box(shop,0,7.99,-11,16,.25,22,INK)
	box(shop,0,4,-22,16,8,.21,Color("687986"))
	for j in range(6):
		box(shop,0,7.59,-2-j*3.7,16,.21,.12,METAL)
		box(shop,0,.006,-1.1-j*.07,5.6,.01,.04,INK)
	stock()
	service_machines()
	for side in [-1,1]:
		for k in range(3):
			var z=-4.8-5.7*k
			box(shop,side*7.82,5.13,z,.12,1.55,4.24,INK)
			for i in range(4):
				box(shop,side*7.73,5.13,z-1.47+.98*i,.065,1.39,.904,Color("44718a") if k==1 else Color("73909f"))
				for j in range(4):box(shop,side*7.678,4.63+.311*j,z-1.47+.98*i,.083,.05,.92,ALLOY)
			box(shop,side*7.65,4.32,z,.46,.09,4.35,CHROME)
		for i in range(12):
			var u=-4.3-.82*i
			box(shop,side*4.72,.012,u,.32,.009,.798,INK)
			for k in range(5): box(shop,side*4.72,.019,u+.16*k-.32,.34,.009,.053,ALLOY)
	# Low-profile trolley jack with lifting cup and telescoping handle.
	box(shop,5.18,.161,-4.06,.55,.213,1.35,RED)
	for j in [-1,1]:
		for k in [-1,1]:
			var axle=Vector3(5.18+.24*j,.112,-4.06+.52*k)
			rod(axle,axle+X*.09*j,.107,RUBBER)
	rod(Vector3(5.18,.29,-4.1),Vector3(5.18,.42,-4.58),.098,ALLOY)
	rod(Vector3(5.18,.38,-4.58),Vector3(5.18,.46,-4.58),.17,RUBBER)
	rod(Vector3(5.18,.251,-3.52),Vector3(5.18,1.35,-3.22),.047,RED)
	rod(Vector3(4.99,1.35,-3.22),Vector3(5.37,1.35,-3.22),.044,RUBBER)
	var finish=ShaderMaterial.new()
	finish.shader=preload("res://bay.shader")
	shop.emit(interior,finish)
	lit.albedo_color=Color(1.19,1.16,1.11)
	interior.visible=false

func update(eye,hour,inspection):
	var d=translation.distance_squared_to(eye)
	visible=d<165*165 or inspection
	interior.visible=visible and (parked or shutter.translation.y>.001 or (inspection and d<48*48))
	if visible: mat.albedo_color=Color(.55,.64,.77) if hour==3 else Color.white

const RUBBER=Color("19202b")
const CHROME=Color("dae3eb")
const ALLOY=Color("536477")
const BRASS=Color("c9954c")
const PALE=Color("c4d5d2")
const LIME=Color("b5df41")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK

# Lathe a profile around any shaft. Open centres for rims, sockets and pipes.
func lathe(o,axis,rings,col,n=12):
	var a=axis.normalized()
	var r=a.cross(Y if abs(a.y)<.9 else Z).normalized()
	var u=a.cross(r)
	for j in range(n):
		var d=r*cos(j*TAU/n)+u*sin(j*TAU/n)
		var e=r*cos((j+1)*TAU/n)+u*sin((j+1)*TAU/n)
		for k in range(rings.size()-1):
			var h=rings[k]
			var f=rings[k+1]
			var p=o+a*h[0]
			var q=o+a*f[0]
			var tint=col[min(k,col.size()-1)]
			shop.panel(p+d*h[1],p+e*h[1],q+e*f[1],q+d*f[1],tint)

func rod(a,b,r,c,n=7):
	var v=b-a
	if v.length_squared()<.000001: return
	var l=v.length()
	lathe(a,v,[[0,r],[l,r],[l,0]],[c],n)

func hoop(o,d,r,w,c,n=12):
	lathe(o,d,[[0,r],[w*.74,r],[w*.74,r-w],[0,r-w]],[c,c.lightened(.09),c.darkened(.26)],n)

func wheel(o,a,r,style,hub):
	var d=r*[.24,.34,.42,.32][style]
	var bore=r*[.79,.64,.55,.715][style]
	lathe(o,a,[[-d,bore],[-d,r*.94],[-d*.78,r],[d*.78,r],[d,r*.94],[d,bore],[-d,bore]],
		[RUBBER,INK,RUBBER,Color("36404b"),RUBBER,Color("101823")],20)
	hoop(o+a*d,a,r*.9,.012,ALLOY,20)
	var up=Y if abs(a.y)<.9 else Z
	var right=a.cross(up)
	# Knobs, centre rib and directional cuts distinguish the three tread profiles.
	if style==2 or style==3:
		for k in range(24):
			var dir=right.rotated(a,TAU*k/24)
			var t=a.cross(dir)
			var p=o+dir*(r+.003)
			var skew=.038 if k%2 else -.038
			for sign0 in [-1,1]:
				var h=p+a*sign0*d*.84+t*skew
				shop.panel(p-t*.019,p+t*.019,h+t*.025,h-t*.025,ALLOY if style==2 else INK)
				if style==2: shop.panel(h-t*.025,h+t*.025,h+t*.025-dir*.03,h-t*.025-dir*.03,INK)
	elif style==1:
		for split in [-.3,.3]: hoop(o+a*d*split,a,r+.002,.012,INK,20)
	if hub<0:return
	var c=[CHROME,BRASS,ALLOY,METAL][hub]
	var face=o+a*d
	hoop(face-a*.025,a,bore,.042,c,20)
	rod(face-a*.105,face-a*.085,bore*.86,INK,16)
	rod(face-a*.09,face+a*.02,.079,c,10)
	rod(face+a*.02,face+a*.03,.042,RUBBER)
	var spokes=[5,9,7,6][hub]
	for k in range(spokes):
		var u=right.rotated(a,TAU*k/spokes)
		var start=face-a*(.06 if hub==3 else .012)+u*.051
		var dest=face-a*.018+u*(bore-.02)
		if hub==2:
			rod(start,dest+a.cross(u)*.06,.014,c,4)
			rod(start,dest-a.cross(u)*.06,.014,CHROME,4)
		else:
			rod(start,dest,[.042,.018,.02,.031][hub],c,5)
		if k<5: rod(face+u*.061+a*.021,face+u*.061+a*.028,.01,INK,4)

func stock():
	for i in range(3):
		box(shop,-.3,.32+i*1.23,-21,11,.105,1.25,ALLOY)
		box(shop,-.3,.32+i*1.23,-20.34,11,.12,.065,LINE)
	for j in range(5):
		var x=-5.8+j*2.75
		box(shop,x,1.93,-20.31,.096,3.86,.125,INK)
		box(shop,x,.06,-20.31,.23,.12,.28,ALLOY)
		rod(Vector3(x,.18,-21.45),Vector3(x,2.73,-20.4),.044,METAL,4)
	for i in range(8):
		var x=-5.12+i*1.375
		var style=i%4
		var r=[.48,.43,.526,.465][style]
		wheel(Vector3(x,.376+r,-20.78),Z,r,style,style)
		if i<5: wheel(Vector3(x,1.607+r,-20.94),Z,r,(i+2)%4,-1 if i%2==0 else (i+1)%4)
		else: carton(Vector3(x,1.61,-20.9),Vector3(.93,.6,.77),i)
		carton(Vector3(x,2.84,-21.04),Vector3(.92+.18*(i%2),.48+.22*(i%3),.97),i)
	for i in range(4):
		wheel(Vector3(-5.65,.145+i*.286,-18.5),Y,.43,1,-1)
	for i in range(3):
		wheel(Vector3(5.8,.206+i*.404,-18.63),Y,.48,2,2 if i==2 else -1)
	# extraction duct with joins and outlet grille
	rod(Vector3(-7.65,5.88,-21),Vector3(7.6,5.88,-21),.35,ALLOY,10)
	for i in range(8):
		hoop(Vector3(-7.4+i*2,5.88,-21),X,.395,.061,METAL)
	box(shop,-4.2,5.87,-20.58,3.24,.92,.61,INK)
	for i in range(6):box(shop,-4.2,5.56+i*.125,-20.25,3.1,.045,.08,METAL)
	# Section numbers on contrasting enamel panels.
	for i in range(4):
		var x=-4.42+i*2.75
		box(shop,x,4.42,-21.8,2.49,.55,.11,BLUE if i%2 else RED)
		for j in range(i+1):
			box(shop,x-.12*i+j*.24,4.42,-21.72,.128,.32,.05,WHITE)

func carton(p,size,k):
	var c=[Color("936547"),Color("bd8a52"),Color("cda569")][k%3]
	shop.box(p+Y*size.y*.5,size*.5,c)
	shop.box(p+Y*(size.y+.003),Vector3(.072,.005,size.z*.5),PALE)
	shop.box(p+Y*size.y*.56+Z*(size.z*.5+.004),Vector3(.14,.071,.008),WHITE)
	for j in range(4):
		shop.box(p+Y*size.y*.55+Z*(size.z*.5+.016)+X*(.019*j-.09),Vector3(.004,.045,.004),INK)

func bench(side,z,paint):
	var f=Vector3(side*6.75,0,z)
	var inward=-side*X
	var wall=f+side*X*.97
	shop.box(f+Y*.69,Vector3(.56,.64,1.76),paint)
	shop.box(f+Y*.03,Vector3(.52,.04,1.7),RUBBER)
	shop.box(f+Y*1.38,Vector3(.64,.062,1.88),Color("b38757"))
	for j in [-1,1]:
		shop.box(wall+Y*1.84+Z*1.68*j,Vector3(.08,1.82,.064),METAL)
		for h in range(6):
			shop.box(wall+Y*(1.79+.26*h)+Z*1.68*j+inward*.08,Vector3(.013,.024,.026),INK)
	shop.box(wall+Y*2.51,Vector3(.066,1.02,1.87),INK)
	shop.box(wall+Y*3.56+inward*.3,Vector3(.43,.06,1.94),METAL)
	shop.box(wall+Y*3.46+inward*.63,Vector3(.087,.05,1.84),Color("ffffcf"))
	for k in range(5):
		for j in [-1,1]:
			var o=f+Y*(.22+.24*k)+inward*.575+Z*j*.86
			shop.box(o,Vector3(.026,.111,.837),paint.lightened(.025*k))
			shop.box(o+Y*.066+inward*.04,Vector3(.032,.015,.69),CHROME)
			shop.box(o-Z*.66+inward*.036,Vector3(.012,.033,.087),WHITE)
	# Graduated combination spanners, open jaws, sockets and ratchet.
	for i in range(6):
		var a=wall+inward*.155+Y*3.12+Z*(.23*i-1.56)
		var b=a-Y*(.43+.076*i)
		hoop(a,inward,.071,.028,CHROME,9)
		rod(a-Y*.06,b,.033,CHROME,5)
		for j in [-1,1]:
			rod(b,b+Z*.069*j-Y*.061,.032,METAL,6)
			rod(b+Z*.069*j-Y*.061,b+Z*.067*j-Y*.16,.029,CHROME)
		hoop(f+Y*1.449+Z*(.165*i-1.26)+inward*.29,Y,.054+.005*i,.033,CHROME)
	for i in range(4):
		var p=wall+inward*.18+Y*2.36+Z*(.07+i*.21)
		rod(p,p+Y*.28,.055,[RED,BLUE,LINE,LIME][i])
		rod(p+Y*.28,p+Y*.68,.018,CHROME)
	var pliers=wall+inward*.19+Y*2.85+Z*1.19
	for j in [-1,1]:
		rod(pliers,pliers-Y*.43+Z*.16*j,.049,RED)
		rod(pliers,pliers+Y*.27-Z*.094*j,.032,METAL)
	rod(pliers,pliers+inward*.084,.055,CHROME)
	# Impact wrench, battery, bit, trigger.
	var p=f+Y*1.48+inward*.14+Z*1.33
	shop.box(p,Vector3(.135,.05,.13),RUBBER)
	rod(p,p+Y*.3-Z*.06,.08,LINE)
	rod(p+Y*.3+Z*.09,p+Y*.3-Z*.26,.124,LINE,10)
	rod(p+Y*.3-Z*.26,p+Y*.3-Z*.41,.05,METAL)
	for i in range(3):
		var b=f+Y*1.44+Z*(.23*i-.36)
		rod(b,b+Y*(.34+.07*i),.098,[RED,BLUE,LIME][i],8)
		rod(b+Y*(.35+.07*i),b+Y*(.39+.07*i),.081,CHROME)
		rod(b+Y*.13,b+Y*.21,.1,WHITE)

func service_machines():
	# Balancer on the right, cantilevered shaft and split safety hood.
	box(shop,6.98,.62,-7.46,1.06,1.24,1.6,BLUE)
	box(shop,6.89,1.29,-7.46,1.15,.12,1.71,INK)
	rod(Vector3(6.59,.91,-7.47),Vector3(5.78,.91,-7.47),.08,METAL)
	wheel(Vector3(6.14,.91,-7.47),-X,.472,0,1)
	for i in range(10):
		var p=Vector3(5.85,.91,-7.47)+Z.rotated(X,-.24-i*.25)*.63
		var q=Vector3(5.85,.91,-7.47)+Z.rotated(X,-.49-i*.25)*.63
		shop.panel(p,q,q+X*.52,p+X*.52,RED)
		shop.panel(p,q,q+Y*.035,p+Y*.035,INK)
	rod(Vector3(7,1.35,-7.95),Vector3(7,2.1,-7.95),.054,ALLOY)
	box(shop,7,2.14,-7.95,.11,.52,.84,RUBBER)
	box(shop,6.94,2.14,-7.95,.022,.4,.71,Color("125966"))
	for i in range(7): box(shop,6.92,2.07,-8.21+i*.084,.01,.08+i*.021,.042,LIME)
	# Tyre changer with pedestal, clamp table, bead breaker and pedals.
	box(shop,6.71,.43,-10.5,1.27,.86,1.37,RED)
	rod(Vector3(6.55,.86,-10.5),Vector3(6.55,1,-10.5),.5,ALLOY,16)
	wheel(Vector3(6.55,1.12,-10.5),Y,.49,0,-1)
	for j in range(3):
		box(shop,5.95,.12,-10.84+j*.33,.32,.1,.2,RUBBER)
	box(shop,7.24,1.35,-10.5,.22,2.7,.28,RED)
	box(shop,6.88,2.49,-10.5,1.34,.17,.27,RED)
	rod(Vector3(6.32,1.24,-10.5),Vector3(6.32,2.83,-10.5),.054,CHROME)
	box(shop,6.32,1.28,-10.5,.16,.07,.12,INK)
	rod(Vector3(7.19,1.9,-10.5),Vector3(6.63,2.43,-10.5),.046,INK)
	# Component cart: ventilated discs, caliper pair, springs and shocks.
	for j in [-1,1]:
		bench(j,-14.67 if j==1 else -7.06,BLUE if j==1 else RED)
		var z=-3.1 if j==1 else -15.56
		for k in [-1,1]:
			rod(Vector3(j*6.49,.11,z+k*1.19),Vector3(j*6.49,1.19,z+k*1.19),.057,ALLOY)
			for f in [-.47,.47]:rod(Vector3(j*6.49+f,.114,z+k*1.19),Vector3(j*6.57+f,.114,z+k*1.19),.11,RUBBER)
		for f in [.24,1.04]:box(shop,j*6.49,f,z,1.21,.13,2.57,RED if j==1 else BLUE)
		for k in [-1,1]:
			var o=Vector3(j*6.56,1.13,z+.52*k)
			hoop(o,Y,.41,.23,METAL,16)
			hoop(o+Y*.17,Y,.24,.075,INK)
			for i in range(10):
				var d=X.rotated(Y,TAU*i*.1)
				rod(o+d*.346+Y*.17,o+d*.346+Y*.18,.025,RUBBER,5)
			shop.box(o-X*.30*j+Y*.145,Vector3(.11,.15,.19),LINE)
		carton(Vector3(j*6.54,.309,z+.34),Vector3(.72,.58,.73),1)
	# Tool wall opposite the changer, varied coilovers and a polished muffler.
	box(shop,-7.64,1.31,-11.6,.14,2.6,3.89,INK)
	for k in [-1,1]:
		box(shop,-6.56,1.31,-11.6+1.901*k,.094,2.6,.095,INK)
		box(shop,-7.53,1.31,-11.6+1.901*k,.14,2.6,.095,ALLOY)
		box(shop,-6.92,.55,-11.68+.91*k,.51,.24,.11,ALLOY)
	for h in [.4,1.37,2.49]:box(shop,-7.12,h,-11.6,1.29,.087,3.9,LINE)
	for k in range(6):
		var o=Vector3(-6.92,1.42,-13.13+.59*k)
		rod(o,o+Y*.63,.08,RUBBER)
		rod(o+Y*.63,o+Y*.984,.047,CHROME)
		rod(o+Y*.9,o+Y*.99,.17,ALLOY)
		var prev=o+X*.147
		for i in range(1,30):
			var q=o+X.rotated(Y,i*.91)*.147+Y*(.023*i)
			rod(prev,q,.027,RED if k%2 else LINE,4)
			prev=q
	var exhaust=Vector3(-6.94,.704,-13.22)
	rod(exhaust,exhaust+Z*3.07,.092,CHROME)
	rod(exhaust+Z*.48,exhaust+Z*1.78,.24,METAL,12)
	for i in [-1,1]:
		var p=exhaust+Z*2.74
		rod(p,p-X*.29+Z*.25*i,.073,METAL)
		hoop(p-X*.29+Z*.25*i,-X,.125,.043,CHROME)
	# Cylinder tank and hose. Full endcaps face the lane.
	var tank=Vector3(-6.88,.69,-4.42)
	lathe(tank,Z,[[0,0],[.08,.39],[.19,.48],[1.83,.48],[1.95,.37],[2,0]],[RED],16)
	for i in [.35,1.67]:
		hoop(tank+Z*i,Z,.5,.034,INK,16)
		shop.box(tank+Z*i-Y*.56,Vector3(.4,.13,.09),INK)
	box(shop,-6.88,1.31,-3.51,.7,.34,.89,ALLOY)
	for i in range(6):box(shop,-6.52,1.31,-3.8+.116*i,.05,.31,.06,INK)
	for j in range(4):hoop(Vector3(5.53,1.91,-.63-.056*j),-Z,.37+.045*j,.042,RED,18)
	rod(Vector3(5.1,1.87,-.75),Vector3(5.1,.57,-.84),.035,RUBBER)
	# Twin lift posts and telescopic yellow arms in the rear section.
	for side in [-1,1]:
		var c=Vector3(side*4.12,0,-17.72)
		shop.box(c+Y*1.88,Vector3(.24,1.88,.28),BLUE)
		shop.box(c+Y*.075,Vector3(.49,.075,.54),ALLOY)
		shop.box(c-X*side*.23+Y*1.98,Vector3(.05,1.62,.14),INK)
		shop.box(c-X*side*.28+Y*.69,Vector3(.085,.43,.31),LINE)
		for k in [-1,1]:
			var foot=c-X*side*1.1+Z*1.54*k+Y*.27
			rod(c-X*side*.29+Y*.27,foot,.13,LINE,4)
			rod(foot,foot+Y*.08,.173,RUBBER)
		var ext=Vector3(side*4.84,.04,-.76)
		rod(ext,ext+Y*.95,.191,RED,10)
		rod(ext+Y*.44,ext+Y*.66,.192,WHITE)
		rod(ext+Y*.95,ext+Y*1.12,.065,ALLOY)
		shop.box(ext+Y*1.15,Vector3(.18,.046,.04),INK)
		for i in range(6):
			var z=-1.38-i*3.81
			var p=Vector3(side*7.34,5.63,z)
			if i<5:rod(p,p-Z*3.81,.095,RED)
			shop.box(p,Vector3(.12,.137,.06),METAL)
