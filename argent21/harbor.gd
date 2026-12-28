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
var greenery=B.flat(preload("res://art/canopy.png"),true)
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
	mesh.quad(low,low+span,low+span+h,low+h,c.darkened(.16))
	mesh.quad(low+f,low+span+f,low+span+h+f,low+h+f,c.darkened(.32))
	mesh.quad(low,low+f,low+f+h,low+h,c)
	mesh.quad(low+span,low+span+f,low+span+f+h,low+span+h,c.darkened(.26))
	mesh.quad(low+h,low+h+f,low+h+span+f,low+h+span,c.lightened(.08))
func rod(mesh,from,to,w,c):
	var side=(to-from).cross(z).normalized()*w
	if side.length_squared()<.00001: side=x*w
	var back=(to-from).normalized().cross(side)
	mesh.quad(from-side,to-side,to+side,from+side,c)
	mesh.quad(from-back,to-back,to+back,from+back,c.darkened(.26))
func band(mesh,t,n,u,v,y,h,col):
	mesh.quad(R.at(t,u,y),R.at(n,u,y),R.at(n,v,h),R.at(t,v,h),col)

func build(tar):
	stone.shader=preload("res://port.shader")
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
					for k in range(1+(i/5)%4): container(k,i+k)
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

func container(k,i):
	var col=Color(BOXES[i%7])
	var h=1.17+2.56*k
	block(a,0,h,0,1.29,1.26,5.9,col)
	for j in range(19):
		block(b,-1.32,h,j*.61-5.5,.034,1.13,.068,col.lightened(.17))
	for d in [-1,1]:
		block(b,-1.32,h+d*1.21,0,.059,.06,5.91,col.darkened(.45))
		block(b,.46*d,h,-5.93,.045,1.15,.05,MILK)
	block(b,-1.39,h,3,.02,.36,1.07,MILK)
func crane():
	for d in [-1,1]:
		for j in [-1,1]:
			rod(a,p(d*8,0,j*5),p(d*3,24,j*5),.74,ORANGE)
			rod(a,p(d*3,24,j*5),p(0,39,0),.48,ORANGE)
			rod(a,p(0,39,0),p(34*d,24,j*2),.17,STEEL)
		block(a,4,24,d*3,38,.64,.62,ORANGE)
		block(a,-14,18,d*2,.07,6,.07,STEEL)
	block(a,-14,12,0,2,.58,3.2,RED)
	block(a,-7,22.3,0,2,1.25,3,Color("23516c"))
	for j in range(18): block(b,j*4-32,24,0,.16,.39,3,ORANGE)
func warehouse(i):
	for j in range(11):
		block(b,11.08,9,j*2.74-13.7,.11,1.86,.061,Color("748797"))
	for j in range(4):
		block(b,12,.53,j*7-10,1,.58,.23,ORANGE)
	block(a,0,6,0,11,6.1,15,Color("a5a9a7"))
	block(a,0,11.4,0,11.5,.7,15.4,RED if i%2 else AQUA)
	for j in range(4):
		block(a,11.1,3.3,j*7-10,.15,3.4,2.6,STEEL)
		for k in range(9): block(b,11.3,k*.67,j*7-10,.03,.047,2.52,Color("586979"))
		block(lamps,11.25,8,j*7-10,.12,.64,2.8,Color("93bfce"))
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
	var c=Color(["395569","548099","526479","304153","647783"][i%5])
	var d=8+i%4
	block(a,0,h*.5,0,d,h*.5+.22,10,c)
	block(a,0,h+1,0,d*.64,1,7,STEEL)
	for j in range(1,int(h/3.1)):
		var col=Color("ffce8a") if (i+j)%5==1 else Color("92bed0")
		for s in [-1,1]:
			block(lamps,s*(d+.04),j*3.1,0,.06,.63,9.25,col)
			block(b,0,j*3.1,s*10.12,d,.23,.22,MILK)
	for j in range(7):
		for s in [-1,1]: block(b,s*(d+.22),h*.5,j*3-9,.12,h*.5,.22,STEEL)
	if i%2: block(a,0,h+4,0,.15,4,.15,MILK)
func palm(i):
	var q=p(.86,7+i%4,0)
	rod(a,origin,q,.24,Color("765345"))
	for j in range(11):
		var u=x.rotated(Y,j*2.4+i)
		var v=u.cross(Y)*.95
		var tip=q+u*3.8-Y*(j%3)
		leaves.quad(q-v,q+v,tip+v*.6,tip-v*.6,Color("92ba63"),Vector2(0,.19),Vector2(.25,.82))
func boat(i,sail):
	block(a,0,-3,0,14,.24,.83,Color("926b55"))
	for j in range(5): block(b,j*6-12,-3,0,.15,1.32,.15,STEEL)
	block(a,5,-3,-5,1.76,.8,4.8,MILK)
	block(a,5,-2,-4,1.31,.53,2.12,Color("32688c"))
	if sail or i%3==0:
		rod(a,p(5,-2,-5),p(5,10,-5),.064,STEEL)
		a.quad(p(5,-1,-5),p(5,9,-5),p(5,-1,-9.4),p(5,-1,-5),MILK)
func vessel():
	block(a,0,-2,0,11,4.1,43,Color("142e44"))
	block(a,0,-3.3,0,11.1,1,43.2,RED)
	block(a,0,8,31,8,6,6,MILK)
	block(a,0,13,31,10,1.16,7,STEEL)
	for j in range(6):
		for k in range(5): block(a,k*3.6-7.2,5,j*10-33,1.7,3,4.86,Color(BOXES[(j*3+k)%7]))
func update(eye,tier,gate,free,tone,hour):
	if signals.visible!=free: focus=-1
	signals.visible=free
	blockers.visible=not free
	stone.set_shader_param("tint",tone)
	greenery.albedo_color=Color(tone.x,tone.y,tone.z)
	lit.albedo_color=Color(1.15,.92,.7) if hour>=2 else Color(.76,.86,.94)
	if focus!=gate:
		focus=gate
		for i in range(14): gates[i].visible=free or i==gate or i==0
	if last.distance_squared_to(eye)<9 and last_tier==tier: return
	last=eye
	last_tier=tier
	for row in sectors:
		var d=row[0].distance_to(eye)
		row[1].visible=d<340+50*tier
		row[2].visible=d<112+24*tier
