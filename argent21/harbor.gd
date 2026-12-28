extends Spatial
const R=preload("res://velora.gd")
const B=preload("res://batch.gd")
const Y=Vector3.UP
const S=896
const STEEL=Color("233547")
const MILK=Color("e6edf0")
const ORANGE=Color("f77432")
const AQUA=Color("21dac5")
const RED=Color("d34338")
const BOXES=["b54132","176685","e9a434","205e60","e36243","305387","c3d3d5"]
var stone=ShaderMaterial.new()
var lit=B.flat()
var signals=B.new()
var greenery=ShaderMaterial.new()
var sectors=[]
var gates=[]
var blockers
var a
var b
var lamps
var leaves
var origin
var x
var z
var focus=-1
var hoists=[]
var elapsed=0.0
var last_inspection=false
var last=Vector3(999,999,999)
var last_tier=-1
func frame(t,side=0):
	origin=R.at(t,side)
	x=Vector3(cos(t),0,-sin(t))
	z=Vector3(-sin(t),0,-cos(t))
func p(u,v,w):
	return origin+x*u+Y*v+z*w
func block(mesh,u,v,w,dx,dy,dz,c):
	var low=p(u-dx,v-dy,w-dz)
	var h=Y*dy*2
	var span=x*dx*2
	var f=z*dz*2
	mesh.panel(low,low+span,low+span+h,low+h,c.darkened(.16))
	mesh.panel(low+f,low+span+f,low+span+h+f,low+h+f,c.darkened(.32))
	mesh.panel(low,low+f,low+f+h,low+h,c)
	mesh.panel(low+span,low+span+f,low+span+f+h,low+span+h,c.darkened(.26))
	mesh.panel(low+h,low+h+f,low+h+span+f,low+h+span,c.lightened(.08))
func rod(mesh,from,to,w,c):
	var side=(to-from).cross(z).normalized()*w
	if side.length_squared()<.00001: side=x*w
	var back=(to-from).normalized().cross(side)
	mesh.quad(from-side,to-side,to+side,from+side,c)
	mesh.quad(from-back,to-back,to+back,from+back,c.darkened(.26))
func band(mesh,t,n,u,v,y,h,col):
	mesh.panel(R.at(t,u,y),R.at(n,u,y),R.at(n,v,h),R.at(t,v,h),col)

func build(tar):
	stone.shader=preload("res://port.shader")
	greenery.shader=preload("res://port_leaf.shader")
	greenery.set_shader_param("base_tex",preload("res://art/canopy.png"))
	stone.set_shader_param("surface_tex",preload("res://art/asphalt_02-Diffuse.jpg"))
	var barrier=B.new()
	for chunk in range(32):
		a=B.new()
		b=B.new()
		lamps=B.new()
		leaves=B.new()
		var road=B.new()
		for i in range(chunk*28,chunk*28+28):
			var t=TAU*i/S
			var n=TAU*(i+1)/S
			var bridge=t>=2.94 and t<4.17
			var under=R.tunnel(t)
			var yard=t>=.7 and t<2.94
			var shore=t<.7 or t>=5.21
			frame(t)
			road.quad(R.at(t,-8.6),R.at(t,8.6),R.at(n,8.6),R.at(n,-8.6),Color.white,Vector2(-1,i*.32),Vector2(1,(i+1)*.32))
			if not bridge:
				var edge=14 if shore else 80
				band(a,t,n,-107,edge,-.13,-.13,Color("68717a"))
				band(a,t,n,edge,edge,-.13,-4,STEEL)
				if not R.exit_at(t) and not R.apron(t):
					band(a,t,n,-10.1,-13.0,.04,.04,Color("8e999b"))
					band(a,t,n,10.1,13.0,.04,.04,Color("8e999b"))
					band(b,t,n,-10.1,-10.1,-.13,.04,Color("ccd0cc"))
					band(b,t,n,10.1,10.1,-.13,.04,Color("ccd0cc"))
			else:
				band(a,t,n,-10,10,-.45,-.45,STEEL)
				if i%10==0: block(a,0,-origin.y*.51,0,5,origin.y*.51-.17,1.25,Color("91a7b1"))
			if t<.693:
				band(a,t,n,-56.5,-39.5,-.055,-.055,Color("404957"))
				for border in [-55.5,-40.5]:
					if not R.exit_at(t) and not R.apron(t):
						band(b,t,n,border-.12,border+.12,-.039,-.039,ORANGE)
						band(b,t,n,border,border,-.05,.24,STEEL if i%2 else MILK)
				if i%3==0: band(b,t,n,-48.15,-47.85,-.025,-.025,MILK)
				if R.exit_at(t):
					band(a,t,n,-39.55,-8.55,-.055,-.055,Color("454e5a"))
					band(barrier,t,n,-8.5,-8.5,.02,.88,ORANGE if i%2==0 else MILK)
				if R.apron(t):
					band(a,t,n,-84,-14,-.044,-.044,Color("53575e"))
					if i%2==0: band(b,t,t+.00045,-82,-76,-.018,-.018,MILK)
				if i in [6,43,83]:
					block(signals,-10,2,0,.11,2,.11,STEEL)
					block(signals,-10,3.6,0,1.92,.6,.09,AQUA)
					for m in [-1,1]:
						rod(signals,p(-11.4,3.6,-.15),p(-10.63,3.6+m*.43,-.15),.084,STEEL)
					rod(signals,p(-11.4,3.6,-.15),p(-8.78,3.6,-.15),.082,STEEL)
				if i==36:
					block(a,-66,5,0,8,.36,7,RED)
					for k in [-4,4]:
						block(b,-66,2.4,k,.3,2.4,.3,MILK)
						block(b,-66,.77,k,.78,.82,.62,RED)
			for d in [-1,1]:
				if d>0 or not R.exit_at(t):
					band(a,t,n,d*8.55,d*9.0,.08,.08,Color("ccd6da"))
					band(a,t,n,d*8.61,d*8.61,.09,.59,Color("697b84"))
					band(b,t,n,d*8.59,d*8.59,.52,.6,ORANGE if i%4==0 else MILK)
					if i%2==0: block(b,d*8.77,.46,0,.08,.49,.085,STEEL)
				if i%3==0: band(b,t,n,d*3.83,d*3.94,.012,.012,MILK)
				if under:
					band(a,t,n,d*9,d*9,0,6,Color("344657"))
					band(a,t,n,d*9,0,6,7.35,Color("192933"))
					band(a,t,n,d*10.3,0,7.15,8.5,Color("77838b"))
					band(a,t,n,d*10.3,d*10.3,-.13,7.15,Color("60717c"))
					band(a,t,n,d*9,d*10.3,0,0,Color("667680"))
					if i%9==0:
						block(a,d*9.7,3.62,0,.75,3.75,.48,Color("9da7a8"))
						block(a,d*4.6,7.4,0,4.7,.5,.48,Color("9da7a8"))
					band(a,t,n,d*8.95,d*8.95,.92,1.32,AQUA)
					if i%3!=0: band(lamps,t,n,d*5,d*5.42,6.5,6.43,Color("fff3c7"))
					if i%4==0: block(b,d*8.88,3,0,.14,3,.18,STEEL)
				elif i%10==0 and not R.exit_at(t):
					block(a,d*9.35,3.68,0,.084,3.75,.09,STEEL)
					rod(b,p(d*9.35,6.88,0),p(d*7,7.48,0),.084,STEEL)
					block(lamps,d*7.6,7.43,0,.81,.065,.19,Color("fff0b0"))
					block(b,d*9.35,3.8,0,.095,.72,.33,AQUA if i%20 else ORANGE)
			if i%64==0: gate(i/64)
			if i>0 and i%64==0: frame(t)
			if bridge:
				if i in [473,534]:
					for d in [-1,1]:
						block(a,d*10.8,21,0,1.12,22,1.7,Color("d3543b"))
						for k in range(-6,7):
							if k==0: continue
							var q=R.at(t+k*.039,d*9.42,.4)
							rod(a,p(d*10.8,42-abs(k)*2,0),q,.126,MILK)
					block(a,0,39,0,11,1.1,1.45,RED)
				continue
			if yard:
				if i%7==0:
					frame(t,-13)
					for j in range(9): block(b,0,1.18,j*1.33-5.4,.035,1.24,.044,STEEL)
					block(b,0,2.31,0,.04,.054,6,STEEL)
				if i%5==0:
					frame(t,21)
					for bay in range(2):
						for k in range(1+int((i+bay*7)/5)%3): container(k,i+k+bay,bay*4.1)
				if i%29==0:
					frame(t,46)
					crane()
				if i%15==0:
					frame(t,-35)
					warehouse(i)
				if i%43==0:
					frame(t,-65)
					for j in range(3): silo(j*10,i)
			elif shore:
				if i%12==0:
					frame(t,11.5)
					for m in range(4):
						block(b,.3,.58,m-2,.18,.59,.18,STEEL)
						block(b,.3,1.1,m-2,.2,.13,.2,ORANGE)
				if i%13==0 and not R.exit_at(t) and not R.apron(t):
					frame(t,-18)
					street_lot(i)
				if i%9==0:
					frame(t,12)
					palm(i)
				if i%20==0:
					frame(t,28)
					boat(i,t>5)
				if t>.71 or t<.025:
					if i%11==0:
						frame(t,-30)
						tower(i,12+i%16)
				elif i%13==0 and not R.apron(t):
					frame(t,-85)
					tower(i,20+i%31)
			if not yard and not under and not R.exit_at(t) and not R.apron(t):
				if i%8==0:
					frame(t,-23)
					urban_lot(i)
				if t>4.17 and t<5.21 and i%9==0:
					frame(t,23)
					urban_lot(i+3)
			if t>4.2 and i%12==0:
				frame(t,-69)
				tower(i,29+i%74)
				if t<5.21:
					frame(t,39)
					tower(i+11,32+i%60)
			if i%31==0 and not under:
				frame(t,-116)
				block(a,0,-2,0,20,2,18,STEEL)
				tower(i+4,26+i%61)
			if i in [20,81,240,800]:
				frame(t,116)
				vessel()
		var base=Spatial.new()
		var fine=Spatial.new()
		add_child(base)
		base.add_child(fine)
		a.emit(base,stone)
		lamps.emit(base,lit)
		road.emit(base,tar)
		b.emit(fine,stone)
		leaves.emit(fine,greenery)
		sectors.append([R.at((chunk+.5)*TAU/32),base,fine])
	blockers=barrier.emit(self,stone)
	signals=signals.emit(self,lit)

func gate(index):
	var lights=B.new()
	for d in [-1,1]:
		block(a,d*9.6,3,0,.38,3.1,.48,STEEL)
		block(lights,d*9.18,3.1,0,.076,2.78,.33,AQUA)
		for j in range(4):
			var q=p(d*(1.95+j*1.14),5.49,-.59)
			for m in [-1,1]: rod(lights,q,q+x*d*.45+Y*m*.43,.092,MILK)
	block(a,0,5.49,0,9.9,.69,.5,STEEL)
	block(lights,0,6.15,0,9.9,.08,.56,AQUA)
	if index==0:
		for j in range(32):
			for k in range(2): block(a,(j-15.5)*.5,.009,.5*k,.25,.009,.25,STEEL if (j+k)%2 else MILK)
	gates.append(lights.emit(self,lit))

func container(k,i,u=0):
	var col=Color(BOXES[i%7])
	var h=1.16+2.49*k
	block(a,u,h,0,1.28,1.24,5.88,col)
	for j in range(18):
		for side in [-1,1]: block(b,u+side*1.29,h,j*.64-5.44,.045,1.06,.075,col.lightened(.18))
	for d in [-1,1]:
		for end in [-1,1]:
			block(b,u+d*1.23,h,end*5.86,.095,1.27,.105,col.darkened(.46))
			block(b,u+d*.52,h,end*5.92,.055,1.10,.055,MILK)
		for side in [-1,1]: block(b,u+side*1.29,h+d*1.17,0,.07,.065,5.9,col.darkened(.35))
	block(b,u-1.35,h,3.6,.026,.23,.72,MILK)
	block(b,u,h,-5.96,.028,1.07,.035,col.darkened(.5))

func crane():
	var c=Color("db813d")
	for d in [-1,1]:
		for j in [-1,1]:
			block(a,d*7,.48,j*5,1.05,.52,1.55,STEEL)
			rod(a,p(d*7,.9,j*5),p(d*4,24,j*5),.6,c)
			rod(a,p(d*7,.9,j*5),p(d*4,24,-j*5),.14,STEEL)
			rod(a,p(d*4,24,j*5),p(0,34,0),.32,c)
			rod(a,p(0,34,0),p(26*d,24,j*2.3),.12,STEEL)
			rod(a,p(d*6.8,7,j*5),p(d*4.5,18,-j*5),.17,c.darkened(.26))
		block(a,0,24,d*3,29,.54,.5,c)
		block(b,0,25.0,d*3,29,.09,.10,MILK)
		block(a,d*5,13,0,.33,.24,5.3,STEEL)
		for j in range(13): rod(b,p(d*5,j*1.4+1,-5.4),p(d*5,j*1.4+1,-4.5),.055,MILK)
	for j in range(14):
		var u=j*4-26
		rod(b,p(u,24,-3),p(u+3.8,24,3),.19,c)
	block(a,-7,22.7,0,1.8,1.35,2.4,Color("d7dce0"))
	block(b,-8.83,23,0,.04,.82,1.88,Color("32758b"))
	# Hoist/trolley on a fixed safe quay, independent of gameplay physics. Local meshes avoid re-batching.
	var cargo_mesh=B.new()
	cargo_mesh.box(Vector3(0,1.22,0),Vector3(1.26,1.22,5.7),Color("2f7775"))
	cargo_mesh.box(Vector3(0,2.6,0),Vector3(1.6,.16,5.95),Color("ed9044"))
	var node=cargo_mesh.emit(self,stone)
	var start=p(4,.02,0)
	node.translation=start
	node.rotation.y=atan2(-x.z,x.x)
	var rope=B.new()
	for u in [-1.1,1.1]:
		for w in [-2.9,2.9]: rope.box(Vector3(u,10.5,w),Vector3(.028,10.5,.028),STEEL)
	var cables=rope.emit(self,stone)
	cables.translation=start+Y*2.76
	cables.rotation.y=node.rotation.y
	hoists.append([node,start,float(hoists.size())*.23,x,cables])

func warehouse(i):
	var w=11.0
	var l=13.0+float(i%3)*2
	var h=7.8+float(i%4)*.7
	var pale=Color(["9ca9a6","b8ada0","84949f","a8aaae"][int(i/15)%4])
	var roof=Color(["3c6063","9a463b","4e5a66"][int(i/15)%3])
	block(a,0,.23,0,w+.5,.23,l+.44,Color("777f83"))
	block(a,0,h*.5,0,w,h*.5,l,pale)
	if int(i/15)%2==0:
		a.panel(p(-w,h,-l),p(0,h+2.6,-l),p(0,h+2.6,l),p(-w,h,l),roof)
		a.panel(p(0,h+2.6,-l),p(w,h,-l),p(w,h,l),p(0,h+2.6,l),roof.darkened(.12))
		a.panel(p(-w,h,-l),p(w,h,-l),p(0,h+2.6,-l),p(-w,h,-l),pale)
		a.panel(p(-w,h,l),p(0,h+2.6,l),p(w,h,l),p(-w,h,l),pale)
	else:
		block(a,0,h+.32,0,w+.35,.34,l+.35,roof)
		block(a,-4,h+1.1,3,2.7,.65,3.2,STEEL)
	for j in range(3+(i%2)):
		var q=-l+3.5+j*(l*2-7)/3.0
		block(b,w+.07,2.6,q,.14,2.65,2.2,STEEL)
		for k in range(7): block(b,w+.24,k*.7+.33,q,.025,.048,2.1,Color("667b88"))
		block(b,w+1.1,5.45,q,1.35,.21,2.65,roof)
		block(b,w+1.4,.42,q-2.55,.29,.45,.29,ORANGE)
		block(b,w+1.4,.42,q+2.55,.29,.45,.29,ORANGE)
		block(b,w+.16,h-.97,q,.065,.55,2.08,Color("86a9b6"))
	for j in range(8):
		block(b,-w-.02,3.6,-l+1.5+j*(l*2-3)/7,.07,3.6,.12,pale.darkened(.28))

func silo(w,i):
	for j in range(14):
		var d=x.rotated(Y,j*TAU/14)*4.2
		var e=d.rotated(Y,TAU/14)
		var q=p(0,0,w)
		for h in [0,18,19]:
			var u=Y*h
			var v=Y*(18 if h==0 else (19 if h==18 else 25+i%9))
			a.quad(q+d+u,q+e+u,q+e+v,q+d+v,(RED if h==18 else MILK).darkened(.19+.17*d.normalized().x))
func tower(i,h):
	var c=Color(["395569","657b81","a19e94","304153","647783","8c897e"][i%6])
	var d=7.0+float(i%5)
	var l=8.0+float(i%4)
	var kind=int(i/6)%4
	block(a,0,.36,0,d+1,.36,l+1,Color("adb0aa"))
	block(a,0,1.6,0,d,1.25,l,c.darkened(.28))
	var core=h if kind==0 else h*.72
	block(a,0,core*.5+1.9,0,d,core*.5,l,c)
	if kind!=0:
		block(a,0,(h+core)*.5+1.9,0,d*.72,(h-core)*.5,l*.77,c.lightened(.065))
	block(a,0,h+2.25,0,d*.57,.46,l*.62,STEEL)
	for j in range(1,int(h/3.2)):
		var u=d if j*3.2<core else d*.72
		var v=l if j*3.2<core else l*.77
		for side in [-1,1]:
			for k in range(4):
				var choice=int(abs(i*31+j*19+k*7+side*13))%11
				var window=Color("e2ac70") if choice<3 else Color("263e50") if choice<6 else Color("7497a7")
				var target=lamps if choice<3 else b
				block(target,side*(u+.065),j*3.2+1.2,(k-1.5)*v*.46,.07,.75,v*.185,window)
				block(b,(k-1.5)*u*.45,j*3.2+1.2,side*(v+.07),u*.18,.75,.08,window if choice>=3 else Color("7893a1"))
			if j%3==0: block(b,0,j*3.2,side*(v+.12),u,.22,.22,c.lightened(.19))
	for side in [-1,1]:
		block(b,side*(d+.16),1.9,0,.20,1.25,l*.75,Color("384955"))
		block(b,0,2.2,side*(l+.1),1.58,1.45,.12,Color("344a5d"))
	if i%3==0: rod(a,p(0,h+2.5,0),p(0,h+7,0),.095,MILK)
func street_lot(i):
	block(a,0,.02,0,2.7,.16,5.1,Color("9da5a6"))
	block(b,0,.40,0,1.65,.26,1.02,Color("737f83"))
	for j in [-1,1]:
		block(b,j*1.52,.85,0,.17,.48,.16,Color("4e5043"))
		block(b,j*1.52,1.25,0,.82,.33,.72,Color("687e52"))
		block(b,j*1.55,.67,3.4,.42,.50,.45,Color("516d6c"))

func urban_lot(i):
	# Sidewalk plaza with parking spaces, planted beds, service fixtures and shelter.
	var color=Color(["797e80","8d8980","777c82"][i%3])
	block(a,0,.02,0,5.9,.16,7.1,color)
	block(a,-3.8,.21,0,1.8,.2,6.1,Color("707972"))
	block(a,-3.8,.45,0,1.57,.10,5.8,Color("626f4a"))
	for k in [-1,1]:
		var base=p(-3.8,.55,k*3.7)
		rod(b,base,base+Y*2.8,.13,Color("765343"))
		for branch in range(5):
			var arm=x.rotated(Y,branch*TAU/5+i*.31)
			var tip=base+Y*(3.1+.18*(branch%2))+arm*1.15
			var v=arm.cross(Y)*.83
			leaves.quad(tip-v,tip+v,tip+Y*1.15+v*.35,tip+Y*1.15-v*.35,Color("8ba86e"),Vector2(0,.19),Vector2(.25,.82))
	for j in range(4):
		var w=-5.5+j*3.1
		block(b,2.2,.197,w,2.35,.018,.06,MILK)
		block(b,4.52,.22,w+1.2,.085,.03,1.25,Color("a0acae"))
	if i%3==0:
		block(a,-.8,1.65,0,1.2,1.49,1.38,Color("c0c5c7"))
		block(b,.43,2.3,0,.05,.59,1.02,Color("31546c"))
		block(a,-.8,3.22,0,1.55,.14,1.68,Color("476170"))
		for k in [-1,1]: block(b,-.7,.45,k*2.0,.32,.46,.31,ORANGE)
	else:
		for k in [-1,1]:
			block(b,-1.2,.64,k*2.7,.58,.085,1.22,Color("977c56"))
			block(b,-1.66,.87,k*2.7,.10,.29,1.22,Color("977c56"))
			block(b,-1.2,.27,k*2.7,.09,.28,.91,STEEL)
func palm(i):
	var q=p(.86,7+i%4,0)
	rod(a,origin,q,.24,Color("765345"))
	for j in range(11):
		var u=x.rotated(Y,j*2.4+i)
		var v=u.cross(Y)*.95
		var tip=q+u*3.8-Y*(j%3)
		leaves.quad(q-v,q+v,tip+v*.6,tip-v*.6,Color("92ba63"),Vector2(0,.19),Vector2(.25,.82))
func hull(mesh,width,length,base,top,c,bottom_factor=.53,deck=true):
	var stations=[[-1.0,.04],[-.92,.60],[-.66,.98],[.20,1.0],[.77,.88],[1.0,.50]]
	for i in range(stations.size()-1):
		var v=stations[i]
		var n=stations[i+1]
		var l0=v[0]*length
		var l1=n[0]*length
		for side in [-1,1]:
			mesh.panel(p(side*width*v[1]*bottom_factor,base,l0),p(side*width*n[1]*bottom_factor,base,l1),p(side*width*n[1],top,l1),p(side*width*v[1],top,l0),c.darkened(.14 if side<0 else 0))
			if deck: mesh.panel(p(side*width*v[1],top,l0),p(side*width*n[1],top,l1),p(0,top,l1),p(0,top,l0),c.lightened(.22))
	mesh.panel(p(-width*.5,top,length),p(width*.5,top,length),p(width*.265,base,length),p(-width*.265,base,length),c.darkened(.3))
func boat(i,sail):
	var water=-3.42
	# Dock with pilings, berth ladders and small craft. Hull variants share the same tapered stations.
	block(a,0,-3.05,0,8,.24,.92,Color("926b55"))
	for j in range(4): block(b,j*4.8-7.2,-3.6,0,.15,1.5,.15,STEEL)
	var old=origin
	origin=p(4,0,-5.4)
	var w=1.5+float(i%3)*.22
	hull(a,w,4.3+i%2,water-.45,water+.85,Color(["b7c4c6","bd5f3d","294e64"][int(i/20)%3]))
	block(a,0,water+.99,.76,w*.72,.19,1.55,Color("978571"))
	if sail:
		rod(a,p(0,water+.5,0),p(0,water+7.0,0),.067,STEEL)
		a.panel(p(0,water+1,0),p(0,water+6.6,0),p(.58,water+1,3.1),p(0,water+1,0),MILK)
	else:
		block(a,0,water+1.72,1,w*.62,.78,1.23,MILK)
		block(b,0,water+2.0,-.25,w*.51,.36,.065,Color("375870"))
		block(a,0,water+2.54,1,w*.74,.13,1.37,STEEL)
	for d in [-1,1]:
		for j in range(4): rod(b,p(d*w*.83,water+.85,j*1.5-2.3),p(d*w*.83,water+1.5,j*1.5-2.3),.035,MILK)
		rod(b,p(d*w*.83,water+1.5,-2.3),p(d*w*.83,water+1.5,2.2),.035,MILK)
	origin=old

func vessel():
	hull(a,11.0,43,-4.8,-3.0,Color("ae3e33"),.63,false)
	hull(a,11.0,43,-3.0,3.15,Color("31566c"),1.0,true)
	# deck equipment and separated container stacks; bow and stern remain open.
	block(a,0,3.18,0,8.9,.18,33,Color("64737a"))
	# Forecastle tapers with hull rather than another rectangular bow.
	var bow=p(0,4.8,-42.7)
	for side in [-1,1]:
		a.panel(p(0,3.15,-43),p(side*7.4,3.15,-30),p(side*7.0,4.8,-31),bow,Color("365b70"))
		a.panel(bow,p(side*7.0,4.8,-31),p(0,4.8,-31),bow,Color("708b91"))
		block(b,side*5.2,5.25,-33,.57,.45,.58,STEEL)
		rod(b,p(side*2,4.8,-34),p(side*6.2,4.8,-31),.09,MILK)
	block(a,0,3.5,23,4.8,.24,4.5,Color("687b7f"))
	for j in range(5):
		for k in range(4):
			var u=(k-1.5)*3.8
			var w=j*9.6-24
			var c=Color(BOXES[(j*3+k)%7])
			block(a,u,4.65,w,1.72,1.28,4.45,c)
			if (j+k)%3!=0: block(a,u,7.22,w,1.72,1.28,4.45,c.lightened(.09))
			for n in range(7):
				block(b,u-1.75,4.65,w+n*1.15-3.45,.045,1.05,.07,c.lightened(.28))
	block(a,0,6,31,7.6,2.8,5.8,MILK)
	block(a,0,10,32,6.6,1.45,4.5,Color("e8e9e3"))
	for side in [-1,1]:
		for deck in [5.4,7.1]:
			for k in range(4):
				block(b,side*7.65,deck,27.8+k*2.45,.075,.43,.79,Color("253c49"))
		for k in range(6):
			rod(b,p(side*7.8,3.9+k*.65,26+k*.52),p(side*7.8,3.9+k*.65,27.0+k*.52),.063,MILK)
		block(b,side*8.1,8.7,32,1.5,.15,2.8,STEEL)
		block(b,side*8.1,9.3,32,1.25,.45,2.3,Color("d56b36"))
		rod(b,p(side*6.5,11.8,28),p(side*9,11.8,28),.071,MILK)
		rod(b,p(side*9,11.8,28),p(side*9,11.8,36),.071,MILK)
	block(a,0,12.0,32,8.1,.52,5.6,STEEL)
	for d in [-1,1]:
		for j in range(7):
			block(b,(j-3)*1.65,10.3,32+d*4.51,.62,.51,.07,Color("385568"))
		for j in range(15):
			var w=j*5-35
			rod(b,p(d*9.6,3.2,w),p(d*9.6,4.35,w),.045,MILK)
		rod(b,p(d*9.6,4.35,-35),p(d*9.6,4.35,35),.045,MILK)
		block(b,d*7.1,5.3,33,.65,.63,2.35,ORANGE)
	block(a,0,15,36,1.8,2.5,1.55,Color("b15435"))
	block(a,0,17.7,36,1.91,.28,1.67,STEEL)
	rod(b,p(0,12.6,31),p(0,19.8,31),.12,MILK)
	rod(b,p(-2.7,18.6,31),p(2.7,18.6,31),.12,MILK)
	for d in [-1,1]:
		block(b,d*3.6,3.9,-34,.49,.7,.49,STEEL)
		rod(b,p(d*3.4,4.2,-33),p(d*9.1,1,-39),.082,STEEL)

func update(eye,tier,gate,free,tone,hour,inspection=false):
	if signals.visible!=free: focus=-1
	signals.visible=free
	blockers.visible=not free
	stone.set_shader_param("tint",tone)
	greenery.set_shader_param("tint",tone)
	lit.albedo_color=Color(1.15,.92,.7) if hour>=2 else Color(.76,.86,.94)
	if focus!=gate:
		focus=gate
		for i in range(14): gates[i].visible=free or i==gate or i==0
	elapsed += get_process_delta_time()
	for row in hoists:
		var node=row[0]
		var near=node.global_transform.origin.distance_squared_to(eye)<170*170
		node.visible=near
		if near:
			var phase=fposmod(elapsed*.10+row[2],1.0)
			var u=smoothstep(.12,.45,phase)*(1-smoothstep(.68,.95,phase))
			var y=smoothstep(.02,.18,phase)*(1-smoothstep(.52,.68,phase))
			node.translation=row[1]+row[3]*u*9+Y*y*8
			row[4].translation=row[1]+row[3]*u*9+Y*(2.76+y*8)
			row[4].scale.y=max(.12,1-y*8/21.0)
			row[4].visible=true
		else: row[4].visible=false
	if last.distance_squared_to(eye)<9 and last_tier==tier and last_inspection==inspection: return
	last_inspection=inspection
	last=eye
	last_tier=tier
	for row in sectors:
		var d=row[0].distance_to(eye)
		row[1].visible=inspection or d<420+55*tier
		row[2].visible=d<112+24*tier
