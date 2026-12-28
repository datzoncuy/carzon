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
var parking_seed=32
var parking_sites=[]
# Static fixtures record real aperture, ground impact, color, spread.
var fence_lines=[]
var fixtures=[]
func fixture(pos,aim,radius,col,strength=1.0):
	fixtures.append([pos,aim,radius,col,strength])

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
				var edge=R.outer_edge(t)
				var next_edge=R.outer_edge(n)
				var inside=R.inner_edge(t)
				var next_inside=R.inner_edge(n)
				# Solid, closed retaining quay with continuously interpolated land boundaries.
				# The road/AI ribbon is unchanged; legitimate bridge channel stays open.
				a.panel(R.at(t,inside,-.13),R.at(n,next_inside,-.13),R.at(n,next_edge,-.13),R.at(t,edge,-.13),Color("899091"))
				for d in [-1,1]:
					var e=edge if d==1 else inside
					var ne=next_edge if d==1 else next_inside
					var ca=R.at(t,e,-.13)
					var cb=R.at(n,ne,-.13)
					var foota=R.at(t,e+d*1.1,-3.9)
					var footb=R.at(n,ne+d*1.1,-3.9)
					a.panel(ca,cb,footb,foota,Color("778489"))
					var ra=R.at(t,e+d*1.1,-3.9)
					var rb=R.at(n,ne+d*1.1,-3.9)
					a.panel(ra,rb,R.at(n,ne+d*6,-5.5),R.at(t,e+d*6,-5.5),Color("7b7770"))
					a.panel(R.at(t,e-d*.38,-.10),R.at(n,ne-d*.38,-.10),cb,ca,Color("b9b6a8"))
					if i%3==0:
						var q=ca.linear_interpolate(cb,.5)
						b.box(q-Y*1.01,Vector3(.31,1.12,.31),Color("414950"))
						b.box(q+Y*.09,Vector3(.29,.11,.29),Color("b99a53"))
				if i==int(2.94*S/TAU) or i==int(4.17*S/TAU)+1:
					var end=n if i==int(2.94*S/TAU) else t
					for e in [R.inner_edge(end),R.outer_edge(end)]:
						var inner=-10.0 if e<0 else 10.0
						a.panel(R.at(end,inner,-.13),R.at(end,e,-.13),R.at(end,e,-5.2),R.at(end,inner,-5.2),Color("758084"))
				if not R.exit_at(t) and not R.apron(t):
					band(a,t,n,-10.1,-13.0,.04,.04,Color("8e999b"))
					band(a,t,n,10.1,13.0,.04,.04,Color("8e999b"))
					band(b,t,n,-10.1,-10.1,-.13,.04,Color("ccd0cc"))
					band(b,t,n,10.1,10.1,-.13,.04,Color("ccd0cc"))
			else:
				band(a,t,n,-10,10,-.45,-.45,Color("75818a"))
				for d in [-1,1]:
					band(a,t,n,d*9.4,d*9.4,-.42,-1.3,Color("455762"))
					band(a,t,n,d*9.4,d*7.7,-1.3,-1.55,Color("53646c"))
					band(a,t,n,d*7.7,0,-1.55,-1.55,Color("344651"))
					if i%5==0:
						block(b,d*8.6,-.61,0,.35,.66,.31,Color("acb1ae"))
				if i%10==0:
					block(a,0,-origin.y*.51-.7,0,4.6,origin.y*.51+.4,1.55,Color("91a7b1"))
					block(a,0,-1.71,0,7.2,.54,2.0,Color("586c78"))
					block(a,0,-origin.y+0.35,0,6.4,.65,3.1,Color("78858a"))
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
					if i%3!=0:
						band(lamps,t,n,d*5,d*5.42,6.5,6.43,Color("fff3c7"))
						fixture(p(d*5.21,6.43,0),p(d*4.0,.02,0),6.9,Color("fff0cf"),.77)
					if i%4==0: block(b,d*8.88,3,0,.14,3,.18,STEEL)
				elif i%10==0 and not R.exit_at(t):
					block(a,d*9.35,3.68,0,.084,3.75,.09,STEEL)
					rod(b,p(d*9.35,6.88,0),p(d*7,7.48,0),.084,STEEL)
					block(lamps,d*7.6,7.43,0,.81,.065,.19,Color("fff0b0"))
					fixture(p(d*7.6,7.37,0),p(d*3.6,.025,0),13.0,Color("ffe3bb"),1.26)
					block(b,d*9.35,3.8,0,.095,.72,.33,AQUA if i%20 else ORANGE)
			if i%64==0: gate(i/64)
			if i>0 and i%64==0: frame(t)
			if bridge:
				if i in [473,534]:
					for d in [-1,1]:
						# Tapered pylon legs with outline flanges and actual cable anchor plates.
						rod(a,p(d*12.3,-1.1,0),p(d*10.3,42.7,0),1.08,Color("bf4e37"))
						block(a,d*12.3,-1.55,0,2.6,.75,3.0,Color("8a938f"))
						for y in range(3,41,5):
							block(b,d*(12.25-y*.046),y,0,1.15,.14,1.25,Color("9f4638"))
						for k in range(-6,7):
							if k==0: continue
							var q=R.at(t+k*.039,d*9.42,.4)
							var anchor=p(d*(10.3+abs(k)*.091),42-abs(k)*2,0)
							rod(a,anchor,q,.086,Color("c0c9c9"))
							b.box(q+Y*.15,Vector3(.31,.15,.31),Color("6a747a"))
					block(a,0,39,0,11,1.1,1.45,RED)
				continue
			if yard:
				# Eight to fifteen metres for truck access opposite each loading court.
				if not i%15 in [14,0,1]:
					yard_fence(t,n,i%15==13 or n>=2.94)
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
					frame(t,-19)
					parking_group(i,0.0,0.13,0.0,3)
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
					frame(t,R.outer_edge(t)+14)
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
		var caster=a.emit(base,stone)
		lamps.emit(base,lit)
		road.emit(base,tar)
		b.emit(fine,stone)
		leaves.emit(fine,greenery)
		sectors.append([R.at((chunk+.5)*TAU/32),base,fine,caster])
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
			for wh in [-1,1]:
				tube(b,p(d*7-1.06,.37,j*5+wh*.92),p(d*7+1.06,.37,j*5+wh*.92),.32,.32,Color("37454d"),10)
			block(a,d*7,.05,j*5,.16,.066,7.5,Color("43545b"))
			rod(a,p(d*7,.9,j*5),p(d*4,24,j*5),.6,c)
			rod(a,p(d*7,.9,j*5),p(d*4,24,-j*5),.14,STEEL)
			rod(a,p(d*4,24,j*5),p(0,34,0),.32,c)
			rod(a,p(0,34,0),p(26*d,24,j*2.3),.12,STEEL)
			rod(a,p(d*6.8,7,j*5),p(d*4.5,18,-j*5),.17,c.darkened(.26))
		block(a,0,24,d*3,29,.54,.5,c)
		block(b,0,25.0,d*3,29,.09,.10,MILK)
		block(a,d*5,13,0,.33,.24,5.3,STEEL)
		for j in range(5):
			var v=j*2.35-4.7
			rod(b,p(d*5,13.2,v),p(d*5,14.2,v),.042,MILK)
		rod(b,p(d*5,14.2,-5.0),p(d*5,14.2,5.0),.055,MILK)
		for j in range(8):
			rod(b,p(d*5,j*1.4+9,-5.45),p(d*5,j*1.4+9,-4.50),.048,Color("dce3df"))
		for j in range(13): rod(b,p(d*5,j*1.4+1,-5.4),p(d*5,j*1.4+1,-4.5),.055,MILK)
	for j in range(14):
		var u=j*4-26
		rod(b,p(u,24,-3),p(u+3.8,24,3),.19,c)
	block(a,-7,22.7,0,1.8,1.35,2.4,Color("d7dce0"))
	block(b,-8.83,23,0,.04,.82,1.88,Color("32758b"))
	for d in [-1,1]:
		block(lamps,d*3.5,23.37,-2.8,.52,.085,.30,Color("d7edff"))
		fixture(p(d*3.5,23.3,-2.8),p(d*6,0,0),27.0,Color("d2e5ff"),1.16)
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

func yard_fence(t,n,terminal):
	var side=-13.52
	var span=R.at(t,side).distance_to(R.at(n,side))
	var pieces=int(ceil(span/2.65))
	for j in range(pieces):
		var left=R.at(lerp(t,n,j/float(pieces)),side,-.13)
		var right=R.at(lerp(t,n,(j+1.0)/pieces),side,-.13)
		fence_lines.append([left,right])
		var along=right-left
		var normal=along.cross(Y).normalized()
		for k in range(2 if terminal and j==pieces-1 else 1):
			var root=right if k else left
			a.box(root+Y*1.11,Vector3(.055,1.11,.055),STEEL)
			b.box(root+Y*.11,Vector3(.135,.11,.135),Color("828989"))
		for height in [.26,2.11]:
			var l=left+Y*height
			var r=right+Y*height
			a.panel(l,r,r+Y*.074,l+Y*.074,STEEL)
			a.panel(l,l+normal*.056,r+normal*.056,r,Color("516675"))
		for k in range(1,8):
			var root=left+along*(k/8.0)
			var w=along.normalized()*.015
			b.panel(root-w+Y*.26,root+w+Y*.26,root+w+Y*2.15,root-w+Y*2.15,Color("3a5159"))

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
		block(b,w+.54,5.84,q,.33,.12,.32,STEEL)
		block(lamps,w+.60,5.70,q,.26,.045,.26,Color("ffe8ca"))
		fixture(p(w+.60,5.70,q),p(w+3.3,.02,q),11.2,Color("ffe1bb"),1.28)
		block(b,w+.16,h-.97,q,.065,.55,2.08,Color("86a9b6"))
	for j in range(8):
		var q=-l+1.5+j*(l*2-3)/7
		block(b,-w-.05,h*.5,q,.12,h*.48,.16,pale.darkened(.28))
		if j%2==0:
			block(b,-w-.17,h-.98,q,.10,.53,.87,Color("566d79"))
			block(b,-w-.27,h-.98,q,.035,.42,.74,Color("9bb6bd"))
			block(b,-w-.29,h-.98,q,.04,.42,.035,STEEL)
	for side in [-1,1]:
		block(b,0,h-.25,side*(l+.07),w+.19,.11,.12,Color("a7a9a0"))
		for k in [-1,0,1]:
			block(b,5.8*k,h*.5,side*(l+.06),.12,h*.47,.12,pale.darkened(.21))
			block(b,5.8*k,h*.81,side*(l+.18),.72,.38,.11,STEEL)
			for j in range(4):
				block(b,5.8*k,h*.81-.23+j*.15,side*(l+.31),.64,.045,.04,Color("8c9e9f"))
		tube(b,p(w-.3,.24,side*(l+.25)),p(w-.3,h-.13,side*(l+.25)),.074,.068,Color("55636c"),6)
		block(b,w+1.3,.03,side*(l-1.6),1.1,.06,.65,Color("777c72"))
	for j in [-1,1]:
		block(a,3.6*j,h+(.52 if int(i/15)%2 else 1.8),0,.64,.56,.62,Color("7d8c91"))
		block(b,3.6*j,h+(.96 if int(i/15)%2 else 2.24),0,.78,.13,.74,Color("b6bfbd"))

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
				# Glazing is a facade-mounted surface, not an opaque 5-sided solid.
				# Keep the exact outer face/colour of the former shallow block;
				# inset bays, balcony structures and structural trim retain volume.
				var cy=j*3.2+1.2
				var wz=(k-1.5)*v*.46
				var fx=side*(u+.135)
				target.panel(p(fx,cy-.75,wz-v*.185),p(fx,cy-.75,wz+v*.185),p(fx,cy+.75,wz+v*.185),p(fx,cy+.75,wz-v*.185),window.darkened(.26) if side>0 else window)
				var wx=(k-1.5)*u*.45
				var fz=side*(v+.15)
				var side_window=window if choice>=3 else Color("7893a1")
				b.panel(p(wx-u*.18,cy-.75,fz),p(wx+u*.18,cy-.75,fz),p(wx+u*.18,cy+.75,fz),p(wx-u*.18,cy+.75,fz),side_window.darkened(.32 if side>0 else .16))
			if j%3==0: block(b,0,j*3.2,side*(v+.12),u,.22,.22,c.lightened(.19))
			# Bay reveals use different patterns by building type, not identical flat window slabs.
			if kind in [1,3] and j%3==1:
				for k in [-1,1]:
					var q=k*u*.52
					block(b,q,j*3.2+.05,side*(v+.63),u*.28,.12,.62,Color("8b999a"))
					for sub in [-1,1]:
						block(b,q+sub*u*.26,j*3.2+.63,side*(v+1.03),.07,.57,.06,STEEL)
					block(b,q,j*3.2+.91,side*(v+1.06),u*.28,.065,.055,Color("c0c6c1"))
	for side in [-1,1]:
		block(b,side*(d+.16),1.9,0,.20,1.25,l*.75,Color("384955"))
		block(b,0,2.2,side*(l+.1),1.58,1.45,.12,Color("344a5d"))
		block(b,0,4.1,side*(l+.58),1.99,.18,.69,STEEL)
		block(lamps,0,3.9,side*(l+.66),.47,.045,.16,Color("ffe0b0"))
		fixture(p(0,3.9,side*(l+.66)),p(0,.04,side*(l+2.1)),8.5,Color("ffdcb0"),1.12)
	for side in [-1,1]:
		# Continuous structural pilasters and contrasting base stone/plinth.
		for k in [-1,1]:
			block(a,d*.91*k,core*.5+1.9,side*(l+.055),.18,core*.5,.22,c.darkened(.20))
			block(b,side*(d+.11),3.55,k*l*.67,.13,.12,l*.26,Color("c0bbae"))
		block(b,0,.32,side*(l+.1),d+.40,.31,.27,Color("88949a"))
	for k in [-1,1]:
		block(a,k*d*.32,h+2.98,k*l*.26,1.12,.65,.92,Color("7f9195"))
		block(b,k*d*.32,h+3.63,k*l*.26,1.24,.09,1.02,Color("b0bfc0"))
	if i%3==0: rod(a,p(0,h+2.5,0),p(0,h+7,0),.095,MILK)
func street_lot(i):
	block(a,0,.02,0,2.7,.16,5.1,Color("9da5a6"))
	for u in [-1.85,1.85]:
		block(a,u,.18,0,.63,.22,1.18,Color("99918a"))
		block(a,u,.42,0,.49,.035,1.03,Color("555e3f"))
		for j in range(4):
			crown_blob(b,p(u,.67,-.82+j*.55),Vector3(.48,.34,.40),Color("537346"),i+j)
		for k in [-1,1]:
			block(b,u,.29,3.4+k*.68,.31,.22,.08,STEEL)
		for j in range(5):
			block(b,u+(j-2)*.125,.55,3.4,.05,.06,.88,Color("a18b67"))
		for j in range(4):
			block(b,u-.31,.78+j*.12,3.4,.06,.044,.88,Color("a18b67"))

func urban_lot(i):
	# Sidewalk plaza with parking spaces, planted beds, service fixtures and shelter.
	var color=Color(["797e80","8d8980","777c82"][i%3])
	block(a,0,.02,0,5.9,.16,7.1,color)
	block(a,-3.8,.21,0,1.8,.2,6.1,Color("707972"))
	block(a,-3.8,.45,0,1.57,.10,5.8,Color("626f4a"))
	for k in [-1,1]:
		var base=p(-3.8,.55,k*3.7)
		coastal_tree(base,3.3+float((i+k+9)%4)*.45,abs(i+k),2 if (i+k)%3 else 1)
		for j in range(3):
			crown_blob(b,base+x*(j-1)*.7+Y*.20,Vector3(.42,.22,.38),Color("758759"),i+j)
	for j in range(4):
		var w=-5.5+j*3.1
		block(b,2.2,.197,w,2.35,.018,.06,MILK)
		block(b,4.52,.22,w+1.2,.085,.03,1.25,Color("a0acae"))
	parking_group(i+900,2.2,.20,-.65,3)
	if i%3==0:
		# Glazed harbor security kiosk with a recessed plinth, wrap glazing and roof trim.
		block(a,-.8,.32,0,1.36,.31,1.52,Color("898d8b"))
		block(a,-.8,1.38,0,1.18,.73,1.30,Color("c0c5c7"))
		block(a,-.8,2.82,0,1.18,.29,1.30,Color("b7c2c2"))
		for side in [-1,1]:
			for j in [-1,1]:
				block(a,-.8+j*1.12,2.33,side*1.26,.075,.53,.075,STEEL)
			block(b,-.8,2.33,side*1.26,1.02,.43,.045,Color("578c9f"))
			block(b,-.8,2.32,side*1.32,.045,.53,.045,STEEL)
		block(b,.43,2.33,0,.05,.43,1.02,Color("578c9f"))
		block(b,.44,1.12,.71,.053,.75,.42,Color("667c85"))
		block(b,.50,1.2,.99,.06,.07,.03,STEEL)
		block(a,-.8,3.22,0,1.55,.14,1.68,Color("476170"))
		block(b,-.8,3.37,0,1.34,.062,1.49,Color("82928c"))
		for k in [-1,1]: block(b,-.7,.45,k*2.0,.32,.46,.31,ORANGE)
	else:
		for k in [-1,1]:
			block(b,-1.2,.64,k*2.7,.58,.085,1.22,Color("977c56"))
			block(b,-1.66,.87,k*2.7,.10,.29,1.22,Color("977c56"))
			block(b,-1.2,.27,k*2.7,.09,.28,.91,STEEL)
# Three coastal silhouettes: feather palm, compact fan palm, umbrella/evergreen.
# Connected stems, tapered branching and layered foliage. No crossed single-stick sprites.
# Per-site seed_value is reproducible; each valid small lot has 0-3 static cars.
# Position is authored outside barriers and never in the service lane.
func occupancy(seed_value,site,capacity):
	var random=RandomNumberGenerator.new()
	random.seed=int(seed_value)*807697+site*37997
	var candidates=[]
	for i in range(capacity): candidates.append(i)
	for i in range(capacity-1,0,-1):
		var j=random.randi_range(0,i)
		var saved=candidates[i]
		candidates[i]=candidates[j]
		candidates[j]=saved
	var count=random.randi_range(0,capacity)
	return candidates.slice(0,count-1) if count>0 else []
func parked_car(u,y,w,style,paint,flip):
	var l=2.15+style*.11
	var h=.60+style*.095
	var half=.94+style*.025
	var body=paint
	var nose=u+l*flip
	var tail=u-l*flip
	# Side belt, chamfered bumper, rising hood and sloped passenger greenhouse.
	for d in [-1,1]:
		a.panel(p(tail,y+.27,w+d*half*.91),p(nose,y+.27,w+d*half*.91),p(nose-flip*.15,y+h+.28,w+d*half*.87),p(tail+flip*.14,y+h+.25,w+d*half),body.darkened(.12))
		a.panel(p(u-l*.59*flip,y+h+.27,w+d*half),p(u+l*.43*flip,y+h+.27,w+d*half),p(u+l*.08*flip,y+h+.77,w+d*half*.77),p(u-l*.38*flip,y+h+.77,w+d*half*.77),Color("34515f"))
		for j in [-1,1]:
			tube(a,p(u+j*l*.67,y+.32,w+d*half*.93),p(u+j*l*.67,y+.32,w+d*(half+.07)),.34,.34,Color("343a3e"),10)
			tube(b,p(u+j*l*.67,y+.32,w+d*(half+.072)),p(u+j*l*.67,y+.32,w+d*(half+.087)),.20,.19,Color("a6afb0"),8)
		block(b,u,y+h+.49,w+d*half*.89,.027,.21,.025,STEEL)
		block(b,nose-flip*.035,y+.65,w+d*half*.67,.047,.12,.20,Color("deded1"))
		block(b,tail+flip*.035,y+.69,w+d*half*.67,.047,.10,.21,Color("ba3b36"))
		block(b,u+l*.12*flip,y+h+.35,w+d*half*.91,.16,.06,.13,paint.darkened(.06))
	a.panel(p(tail+flip*.14,y+h+.25,w-half),p(nose-flip*.15,y+h+.28,w-half*.87),p(nose-flip*.15,y+h+.28,w+half*.87),p(tail+flip*.14,y+h+.25,w+half),paint.lightened(.07))
	a.panel(p(u-l*.38*flip,y+h+.77,w-half*.77),p(u+l*.08*flip,y+h+.77,w-half*.77),p(u+l*.08*flip,y+h+.77,w+half*.77),p(u-l*.38*flip,y+h+.77,w+half*.77),paint.lightened(.12))
	a.panel(p(u+l*.43*flip,y+h+.27,w-half),p(u+l*.43*flip,y+h+.27,w+half),p(u+l*.08*flip,y+h+.77,w+half*.77),p(u+l*.08*flip,y+h+.77,w-half*.77),Color("4f7484"))
	a.panel(p(u-l*.59*flip,y+h+.27,w-half),p(u-l*.38*flip,y+h+.77,w-half*.77),p(u-l*.38*flip,y+h+.77,w+half*.77),p(u-l*.59*flip,y+h+.27,w+half),Color("3b5969"))
	for end in [tail,nose]:
		block(a,end,y+.46,w,.095,.19,half*.92,body.darkened(.25))
		block(b,end,y+.39,w,.11,.12,half*.44,STEEL)
func parking_group(site,u,y,w,capacity):
	var occupied=occupancy(parking_seed,site,capacity)
	var random=RandomNumberGenerator.new()
	random.seed=int(parking_seed)*5119+site*11939
	for j in range(capacity+1):
		block(b,u,y+.015,w+(j-capacity*.5)*2.75,2.55,.012,.045,Color("dedbca"))
	for j in occupied:
		var shade=Color(["375d7a","b33f3e","c9b39b","d3d7d2","304950","5b7d68","b67d35"][random.randi_range(0,6)])
		parked_car(u,y+.015,w+(j-(capacity-1)*.5)*2.75,random.randi_range(0,3),shade,1 if random.randi_range(0,1) else -1)
	var lamp=p(u-2.9,y+4.8,w)
	block(a,u-2.9,y+2.4,w,.11,2.4,.11,STEEL)
	rod(b,lamp,lamp+x*.8,.085,STEEL)
	block(b,u-2.12,y+4.8,w,.48,.085,.27,STEEL)
	if not occupied.empty():
		block(lamps,u-2.12,y+4.7,w,.38,.037,.21,Color("ffe3b2"))
		fixture(p(u-2.12,y+4.7,w),p(u,y,w),8.4,Color("ffd6a2"),1.12)
	else:
		block(b,u-2.12,y+4.7,w,.38,.037,.21,Color("8c9699"))
	parking_sites.append({"id":site,"capacity":capacity,"occupied":occupied,"lit":not occupied.empty(),"position":p(u,y,w)})
func crown_blob(mesh,center,radius,col,seed_value):
	var rings=[[-.65,.58],[-.28,1.0],[.32,.86],[.74,.42]]
	for j in range(rings.size()-1):
		for k in range(7):
			var d=x.rotated(Y,k*TAU/7)
			var e=x.rotated(Y,(k+1)*TAU/7)
			var q=[]
			for row in [rings[j],rings[j+1]]:
				for v in [d,e]:
					var jitter=1.0+.12*sin(seed_value+k*5.2+j*1.72+(0 if v==d else 1.3))
					q.append(center+Vector3(v.x*radius.x,0,v.z*radius.z)*row[1]*jitter+Y*(radius.y*row[0]))
			mesh.panel(q[0],q[1],q[3],q[2],col.lightened(.08*sin(seed_value+k+j*2.4)))
	for k in range(7):
		var d=x.rotated(Y,k*TAU/7)
		var e=x.rotated(Y,(k+1)*TAU/7)
		mesh.panel(center+d*radius.x*.4+Y*radius.y*.74,center+e*radius.z*.4+Y*radius.y*.74,center+Y*radius.y,center+Y*radius.y,col.lightened(.14))
func coastal_tree(root,h,seed_value,kind):
	var lean=x.rotated(Y,seed_value*.83)*h*.075
	var top=root+Y*h+lean
	var bark=Color(["806654","665042","88664d"][kind])
	var r0=h*(.068 if kind==0 else .087)
	var mid=root+Y*h*.56+lean*.3
	if kind<2:
		tube(a,root,mid,r0,r0*.68,bark,8)
		tube(a,mid,top,r0*.68,r0*.45,bark,8)
		for j in range(1,9):
			var f=j/9.0
			var at=root.linear_interpolate(mid,f*2) if f<.5 else mid.linear_interpolate(top,(f-.5)*2)
			tube(b,at-Y*.025,at+Y*.025,r0*(1.0-.48*f)+.025,r0*(1.0-.48*f)+.025,bark.darkened(.34),7)
		var foliage=Color("426d42") if kind==0 else Color("587e46")
		for j in range(15 if kind==0 else 12):
			var dir=x.rotated(Y,j*2.4+seed_value)
			var cross=dir.cross(Y)
			var reach=h*(.58 if kind==0 else .44)*(.80+.22*sin(j*4.1+seed_value))
			var rise=h*(.14+.13*sin(j*4.3))
			var root_fr=top+Y*.12
			var last=root_fr
			for k in range(1,7):
				var f=k/6.0
				var q=root_fr+dir*reach*f+Y*(rise*sin(f*PI)-h*.16*f*f)
				var w=reach*.13*sin(f*PI)+.025
				var oldw=reach*.13*sin((k-1)*PI/6)+.025
				a.panel(last-cross*oldw,last+cross*oldw,q+cross*w,q-cross*w,foliage.lightened(.12*cos(j+f*6)))
				# Folded leaflets express palm frond structure instead of a green horizontal plank.
				for d in [-1,1]:
					var tip=q+cross*d*(w*1.65)+dir*reach*.09-Y*(h*.045+f*h*.025)
					b.panel(last,q,tip,tip,foliage.darkened(.13+.10*d))
				last=q
	else:
		# Rounded umbrella form also has an upright broadleaf variant by seed_value.
		tube(a,root,mid,r0,r0*.62,bark,8)
		tube(a,mid,top-Y*h*.14,r0*.62,r0*.19,bark,7)
		var palette=Color("42673f").linear_interpolate(Color("68864a"),abs(sin(seed_value*2.1)))
		for j in range(6):
			var dir=x.rotated(Y,j*TAU/6+seed_value*.73)
			var lift=(.74+.21*abs(sin(j*2.34+seed_value)))*h
			var tip=root+Y*lift+dir*h*(.27+.07*sin(j*4.7))+lean
			tube(a,mid+Y*h*.10,tip,r0*.44,r0*.12,bark,6)
			var crown=Vector3(h*.25,h*(.26 if seed_value%2==0 else .16),h*.22)
			crown_blob(a,tip+Y*h*.10,crown,palette.lightened(.055*sin(j*5.3)),seed_value+j)
		crown_blob(a,top,Vector3(h*.28,h*.21,h*.25),palette.lightened(.06),seed_value+4)
func palm(i):
	# Roots on the measured quay surface; mature trees alternate by sector.
	var kind=int(i/9)%3
	var h=5.1+float(i%5)*.72 if kind!=1 else 3.9+float(i%5)*.52
	block(a,0,.04,0,.81,.17,.81,Color("767e70"))
	block(a,0,.22,0,.64,.075,.64,Color("5d6041"))
	coastal_tree(p(0,.29,0),h,i,kind)

# Editable longitudinal loft. Every station has keel, bilge, waterline and sheer.
# The stem rakes forward above water; continuous color band at actual waterline.
func hull(mesh,width,length,base,top,c,bottom_factor=.53,deck=true):
	var stations=[[-1.0,.045],[-.94,.32],[-.86,.59],[-.74,.79],[-.55,.94],[-.25,1.0], [.22,1.0],[.55,.95],[.79,.84],[.94,.69],[1.0,.49]]
	var rise=top-base
	for i in range(stations.size()-1):
		var prev=stations[i]
		var next=stations[i+1]
		for side in [-1,1]:
			var ring0=[]
			var ring1=[]
			for v in [prev,next]:
				var stem=max(0.0,-v[0]-.60)/.4
				var stern=max(0.0,v[0]-.78)/.22
				var sheer=rise*(stem*stem*.27+stern*.085)
				var half=width*v[1]
				var local=[]
				for band in range(5):
					var w=[.14,bottom_factor*.75,bottom_factor, .93,1.0][band]
					var h=[0.0,.17,.40,.73,1.0][band]
					var length_shift=rise*(.20*stem*(1.0-h)-.12*stern*(1.0-h))
					local.append(p(side*half*w,base+rise*h+sheer*h*h,v[0]*length+length_shift))
				if ring0.empty(): ring0=local
				else: ring1=local
			for band in range(4):
				var paint=c.darkened(.15 if side<0 else .02)
				if band==0: paint=Color("733b36").linear_interpolate(c,.25)
				if band==1: paint=Color("973f35").linear_interpolate(c,.24)
				if band==2: paint=paint.darkened(.15)
				mesh.panel(ring0[band],ring1[band],ring1[band+1],ring0[band+1],paint)
			if deck:
				var v0=ring0[4]
				var v1=ring1[4]
				mesh.panel(v0,v1,Vector3(v1.x,v1.y,v1.z)-x*side*width*next[1],Vector3(v0.x,v0.y,v0.z)-x*side*width*prev[1],Color("617375").linear_interpolate(c,.38))
	# Bow/stern bulkheads close the loft instead of relying on a pair of open strips.
	for v in [stations[0],stations[-1]]:
		var aft=v[0]*length
		var sheer=rise*(.27 if v[0]<0 else .085)
		mesh.panel(p(-width*v[1]*.16,base,aft),p(width*v[1]*.16,base,aft),p(width*v[1],top+sheer,aft),p(-width*v[1],top+sheer,aft),c.darkened(.2))
func tube(mesh,start,end,r0,r1,col,sides=8):
	var f=(end-start).normalized()
	if start.distance_squared_to(end)<.00001: return
	var side=f.cross(Y if abs(f.y)<.92 else x).normalized()
	var other=f.cross(side)
	for j in range(sides):
		var v=side*cos(j*TAU/sides)+other*sin(j*TAU/sides)
		var n=side*cos((j+1)*TAU/sides)+other*sin((j+1)*TAU/sides)
		mesh.panel(start+v*r0,start+n*r0,end+n*r1,end+v*r1,col.lightened(.05*cos(j*TAU/sides)))
func curved_sail(mesh,base,h,width,col):
	# Cambered sail, triangular planform with five luff-to-leech and loft levels.
	for j in range(7):
		var u=j/7.0
		var v=(j+1)/7.0
		for k in range(5):
			var l=k/5.0
			var m=(k+1)/5.0
			var q=[]
			for row in [u,v]:
				for t in [l,m]:
					q.append(base+Y*(h*row)+z*(width*pow(1.0-row,1.1)*t)+x*(.40*sin(t*PI)*(1.0-row)*sin(row*PI+.3)))
			mesh.panel(q[0],q[1],q[3],q[2],col.darkened(.055 if j%2 else .0))
	# Luff/leech seam and foot supported by boom.
	rod(b,base,base+Y*h,.025,Color("bdc9c9"))
	rod(b,base,base+z*width,.05,STEEL)
	rod(b,base+z*width,base+Y*h,.022,MILK)
func boat(i,sail):
	var water=-3.42
	# Continuous land-to-pier stairs. Landing overlaps the actual quay and reaches the floating dock.
	block(a,0,-3.05,0,8,.24,1.18,Color("926b55"))
	for j in range(10):
		var u=-14.7+j*.71
		var top=lerp(-.13,-2.81,(j+1)/10.0)
		block(a,u,top-.19,0,.40,.19,1.18,Color("b3a38a"))
		for d in [-1,1]:
			block(b,u,top+.36,d*1.11,.055,.58,.055,STEEL)
			if j<9:
				var y2=lerp(-.13,-2.81,(j+2)/10.0)
				rod(b,p(u,top+.89,d*1.11),p(u+.71,y2+.89,d*1.11),.045,STEEL)
	for j in range(9):
		var u=j*1.9-7.6
		block(b,u,-2.77,0,.035,.022,1.15,Color("55463b"))
		for d in [-1,1]:
			block(a,u,-4.88,d*.86,.17,2.05,.17,Color("5a655e"))
			block(b,u,-2.60,d*.88,.24,.1,.24,STEEL)
	for j in [-1,1]:
		for k in [0,1]:
			block(b,j*6.6,-2.38,k*.55-.4,.18,.4,.18,Color("39434a"))
			block(b,j*6.6,-1.98,k*.55-.4,.22,.08,.22,Color("bfc4b5"))
	var old=origin
	origin=p(4,0,-5.4)
	var w=1.5+float(i%3)*.22
	hull(a,w,4.3+i%2,water-.45,water+.85,Color(["b7c4c6","bd5f3d","294e64"][int(i/20)%3]))
	block(a,0,water+.99,.76,w*.72,.19,1.55,Color("978571"))
	if sail:
		tube(a,p(0,water+.5,0),p(0,water+7.1,0),.105,.044,STEEL)
		curved_sail(a,p(0,water+1.32,0),5.55,3.6,Color("f2ecdc"))
		curved_sail(a,p(0,water+1.22,-3.1),4.7,3.05,Color("bfcdd0"))
		for d in [-1,1]:
			rod(b,p(0,water+6.95,0),p(d*w*.75,water+1.1,.52),.019,STEEL)
			block(b,d*.61,water+1.16,-.4,.2,.11,1.1,Color("b59b78"))
		block(b,0,water+1.15,1.8,.45,.14,.6,Color("334854"))
		tube(b,p(0,water+1.25,2.45),p(0,water+1.83,2.45),.042,.034,STEEL)
	else:
		# Wheelhouse has raked glazing and rounded bow cabin instead of a rectangular block.
		var lower=water+1.23
		var upper=water+2.56
		for d in [-1,1]:
			a.panel(p(d*w*.7,lower,-1.30),p(d*w*.7,lower,1.95),p(d*w*.52,upper,1.6),p(d*w*.52,upper,-.73),Color("dce3df"))
			b.panel(p(d*w*.704,lower+.43,-1.12),p(d*w*.704,lower+.43,1.7),p(d*w*.57,upper-.18,1.46),p(d*w*.57,upper-.18,-.63),Color("355c72"))
			rod(b,p(d*w*.58,lower+.38,.30),p(d*w*.515,upper-.1,.38),.04,MILK)
		b.panel(p(-w*.69,lower,-1.31),p(w*.69,lower,-1.31),p(w*.52,upper,-.73),p(-w*.52,upper,-.73),Color("477c8c"))
		a.panel(p(-w*.52,upper,-.73),p(w*.52,upper,-.73),p(w*.52,upper,1.60),p(-w*.52,upper,1.60),Color("d1d9d6"))
		rod(b,p(-w*.52,upper+.09,.72),p(w*.52,upper+.09,.72),.055,STEEL)
		tube(b,p(0,upper,.9),p(0,upper+.9,.9),.045,.021,STEEL)
		for d in [-1,1]:
			block(b,d*.52,water+1.12,2.35,.32,.15,.65,Color("b69e7e"))
		tube(b,p(0,water+.10,4.12),p(0,water+.88,4.12),.25,.24,STEEL,8)
		block(b,0,water+.98,4.12,.31,.33,.36,Color("455764"))
	for d in [-1,1]:
		for j in range(4): rod(b,p(d*w*.83,water+.85,j*1.5-2.3),p(d*w*.83,water+1.5,j*1.5-2.3),.035,MILK)
		rod(b,p(d*w*.83,water+1.5,-2.3),p(d*w*.83,water+1.5,2.2),.035,MILK)
	for d in [-1,1]:
		block(lamps,d*w*.72,water+1.31,-1.4,.10,.075,.12,Color("dc553d") if d<0 else Color("42ba82"))
		block(b,d*w*.61,water+1.10,2.3,.10,.055,.22,STEEL)
	rod(b,p(-w*.65,water+1.1,-2.55),old+x*4+Y*(-2.55),.035,Color("8d8267"))
	block(lamps,0,water+2.2,1.8,.19,.063,.17,Color("ffd8ae"))
	fixture(p(0,water+2.22,1.8),p(0,water+.88,1.0),4.2,Color("ffdcb1"),1.15)
	origin=old
	for d in [-1,1]:
		tube(b,p(d*6.4,-2.81,0),p(d*6.4,.02,0),.10,.084,STEEL,6)
		rod(b,p(d*6.4,.02,0),p(d*6.4,.17,1.1),.06,STEEL)
		block(lamps,d*6.4,.15,1.0,.15,.06,.12,Color("ffe6bc"))
		fixture(p(d*6.4,.1,1.0),p(d*5.4,-2.78,.4),5.5,Color("ffe2bb"),.78)

func vessel():
	hull(a,11.0,43,-5.1,3.15,Color("31566c"),.64,true)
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
	block(a,0,5.4,31,7.9,2.15,6.2,Color("b5c5c5"))
	block(a,0,7.9,31,7.2,1.2,5.7,MILK)
	for d in [-1,1]:
		for h in [4.1,6.0,8.7]:
			block(b,d*7.2,h,31,.27,.11,6.0,Color("647b81"))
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
	block(a,0,11.65,32,7.55,.20,5.3,Color("c5cdca"))
	block(a,0,12.0,32,8.1,.18,5.6,STEEL)
	for d in [-1,1]:
		for h in [5.8,8.1]:
			for k in range(4):
				block(lamps,d*7.22,h,27.8+k*2.2,.045,.259,.47,Color("f3d7a2"))
		block(lamps,d*8.13,10.8,28.4,.09,.14,.16,Color("ce5337") if d<0 else Color("3cb583"))
		for w in [-29.0,-8.0,14.0,33.0]:
			block(b,d*9.0,5.8,w,.09,2.6,.09,STEEL)
			block(lamps,d*8.89,8.18,w,.19,.078,.13,Color("ffddb1"))
			fixture(p(d*8.89,8.1,w),p(d*6.9,3.4,w),10.2,Color("ffddb1"),1.45)
	for d in [-1,1]:
		for j in range(7):
			block(b,(j-3)*1.65,10.3,32+d*4.51,.70,.58,.06,Color("708589"))
			block(b,(j-3)*1.65,10.3,32+d*4.60,.58,.47,.045,Color("385568"))
			block(b,(j-3)*1.65,9.72,32+d*4.69,.74,.07,.13,MILK)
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
		tube(b,p(d*3.6,4.6,-35.8),p(d*3.6,5.18,-35.8),.43,.29,STEEL)
		block(b,d*3.8,5.2,-34.0,.7,.14,1.05,Color("788887"))
		for j in range(4):
			var w=-40+j*2.5
			var u=d*(1.5+j*1.75)
			rod(b,p(u,4.6,w),p(u,5.38,w),.065,MILK)
			if j<3: rod(b,p(u,5.38,w),p(u+d*1.75,5.38,w+2.5),.045,MILK)
		block(b,d*3.6,4.8,-34,.49,.7,.49,STEEL)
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
		if row[3]: row[3].cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_DOUBLE_SIDED if tier>=3 and hour<3 and d<72 else GeometryInstance.SHADOW_CASTING_SETTING_OFF
