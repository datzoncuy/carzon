extends Spatial
const Quality=preload("res://quality_policy.gd")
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
var shade_mat=B.flat(preload("res://art/shade.png"))
var shade_batch
func contact_shadow(u,v,w,l,r):
	shade_batch.quad(p(u-l,v,w-r),p(u+l,v,w-r),p(u+l,v,w+r),p(u-l,v,w+r),Color("222b34"))
var beam_mat=ShaderMaterial.new()
var cones
var last_tone=Vector3(-1,-1,-1)
var last_hour=-1
var greenery=ShaderMaterial.new()
var sectors=[]
var gates=[]
var blockers
var a
var b
var lamps
var leaves
var species=[0,0,0]
var active_districts=0
var active_details=0
var facade
var quay
var parking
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
	if pos.y-aim.y>3.5:
		var radius_end=min(radius*.36,(pos.y-aim.y)*.63)
		for k in range(8):
			var u=Vector3.RIGHT.rotated(Y,TAU*k/8)
			var v=Vector3.RIGHT.rotated(Y,TAU*(k+1)/8)
			cones.quad(pos+u*.16,pos+v*.16,aim+v*radius_end,aim+u*radius_end,col)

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
	# Thin battens and trim: keep their true width on two axes, avoid
	# emitting hidden end caps or coplanar back faces for 4–10 cm details.
	if mesh==b or mesh==facade or mesh==quay:
		if dx<=.105 and dz<=.105 and dy>.24:
			var mid=p(u,v,w)
			mesh.quad(mid-x*dx-Y*dy,mid+x*dx-Y*dy,mid+x*dx+Y*dy,mid-x*dx+Y*dy,c)
			mesh.quad(mid-z*dz-Y*dy,mid+z*dz-Y*dy,mid+z*dz+Y*dy,mid-z*dz+Y*dy,c.darkened(.21))
			return
		if dy<=.095 and (dx<=.102 or dz<=.102):
			var r=p(u,v,w)
			var h=Y*dy
			var side=x*dx if dz<dx else z*dz
			var depth=z*dz if dz<dx else x*dx
			mesh.quad(r-side-h,r+side-h,r+side+h,r-side+h,c)
			mesh.quad(r-side-depth,r+side-depth,r+side+depth,r-side+depth,c.lightened(.09))
			return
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

var coast=preload("res://coast.gd").new()
var district=preload("res://district.gd").new()
var bay=preload("res://workshop_art.gd").new()
func build(tar,water,staged=false,observer=null,lo=.22,hi=.48):
	coast.start()
	add_child(bay)
	bay.build()
	shade_mat.flags_transparent=true
	beam_mat.shader=preload("res://cone.shader")
	stone.shader=preload("res://port.shader")
	greenery.shader=preload("res://port_leaf.shader")
	greenery.set_shader_param("pinna",preload("res://art/frond.png"))
	greenery.set_shader_param("base_tex",preload("res://art/coast.png"))
	stone.set_shader_param("surface_tex",preload("res://art/asphalt_02-Diffuse.jpg"))
	var barrier=B.new()
	for chunk in range(32):
		if staged:
			if observer: observer.stage("PELABUHAN %02d/32"%(chunk+1),lerp(lo,hi,float(chunk)/32.0))
			yield(Quality.staged_frame(get_tree(),observer),"completed")
		cones=B.new()
		shade_batch=B.new()
		a=B.new()
		b=B.new()
		lamps=B.new()
		leaves=B.new()
		facade=B.new()
		quay=B.new()
		parking=B.new()
		var road=B.new()
		if chunk<4: district.build(self,chunk)
		if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
		var slice_ms=OS.get_ticks_msec()
		for i in range(chunk*28,chunk*28+28):
			if staged and OS.get_ticks_msec()-slice_ms>=30:
				yield(Quality.staged_frame(get_tree(),observer),"completed")
				slice_ms=OS.get_ticks_msec()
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
				a.quad(R.at(t,inside,-.13),R.at(n,next_inside,-.13),R.at(n,next_edge,-.13),R.at(t,edge,-.13),Color("949695"),Vector2(4,0),Vector2(5,1))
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
						var side=sign(e)
						var inner=side*9.0
						# Match the slanted toe of each retaining wall at both landings.
						var foot=R.at(end,e+side*1.1,-3.9)
						var lip=R.at(end,e,-.13)
						var back=R.at(end,inner,-.13)
						a.panel(back,lip,foot,R.at(end,inner,-3.9),Color("758084"))
						var offset=Vector3(-sin(end),0,-cos(end))*(.40 if end>4 else -.40)
						a.panel(back+Y*.08,lip+Y*.08,lip+offset,back+offset,Color("d1c5ab"))
						a.panel(back,lip,lip+Y*.08,back+Y*.08,Color("a59787"))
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
					if i<426 or i>=587:
						var run=425-i if i<426 else i-587
						var left=-1.3-min(1.0,(run+int(i<426))*.4)*3.7
						var right=-1.3-min(1.0,(run+int(i>=587))*.4)*3.7
						a.panel(R.at(t,d*9.4,-1.3),R.at(n,d*9.4,-1.3),R.at(n,d*9.4,right),R.at(t,d*9.4,left),Color("657584"))
					if i%5==0:
						block(b,d*8.6,-.61,0,.35,.66,.31,Color("acb1ae"))
				if i%10==0:
					block(a,0,-origin.y*.51-.7,0,4.6,origin.y*.51+.4,1.55,Color("91a7b1"))
					block(a,0,-1.71,0,7.2,.54,2.0,Color("586c78"))
					block(a,0,-origin.y+0.35,0,6.4,.65,3.1,Color("78858a"))
			if i==595: coast.beach_end(self)
			if i<99:
				if R.exit_at(t):
					band(barrier,t,n,-8.5,-8.5,.02,.88,ORANGE if i%2==0 else MILK)
				if i in [6,43,83]:
					block(signals,-10,2,0,.11,2,.11,STEEL)
					block(signals,-10,3.6,0,1.92,.6,.09,AQUA)
					for m in [-1,1]:
						rod(signals,p(-11.4,3.6,-.15),p(-10.63,3.6+m*.43,-.15),.084,STEEL)
					rod(signals,p(-11.4,3.6,-.15),p(-8.78,3.6,-.15),.082,STEEL)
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
			if not bridge and not under and not R.exit_at(t) and not R.apron(t):
				for d in [-1,1]:
					band(a,t,n,d*10.11,d*10.31,.065,.065,MILK)
					if i%6==0:
						band(b,t,t+.0016,d*10.39,d*10.84,.055,.055,STEEL)
						for m in range(4):
							var u=t+m*.0004
							band(b,u,u+.000095,d*10.39,d*10.84,.059,.059,Color("9aa2a1"))
					if i%29==13 and not yard:
						frame(t,d*11.08)
						for w in [-.68,0,.68]:
							tube(b,p(0,.06,w),p(0,.95,w),.094,.073,STEEL,6)
							tube(b,p(0,.77,w),p(0,.85,w),.096,.086,MILK,6)
				frame(t)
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
					for d in [-1,1]:
						var foot=p(d*11.58,2.9,0)
						var crown=p(d*10.29,41.8,0)
						for side in [-1,1]:
							block(b,d*10.5,36.1,side*1.31,.43,.16,.42,STEEL)
							block(lamps,d*10.5,36.28,side*1.31,.25,.036,.29,Color("ffd6a0"))
							rod(lamps,foot+z*side*1.15,crown+z*side*1.15,.099,Color("ffba76"))
							block(lamps,0,38.12,side*1.48,10.72,.082,.067,Color("55d9e9"))
							# Local wall washers with a continuous falloff on the arch.
							for k in range(8):
								var f=k/8.0
								var light=Color("ffb367").linear_interpolate(RED,f)
								var h0=38.21+1.81*f
								a.panel(p(0,h0,side*1.46),p(10*d,h0,side*1.46),p(10*d,h0+.23,side*1.46),p(0,h0+.23,side*1.46),light)
						block(lamps,d*10.3,42.83,0,.19,.21,.19,RED)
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
					frame(t,-18.45)
					block(a,0,-.05,0,3.2,.08,4.5,Color("686f71"))
					parking_group(i,0.0,.031,0.0,3)
				if i%43==0:
					frame(t,-65)
					for j in range(3): silo(j*10,i)
			elif shore:
				if i%12==0:
					frame(t,11.5)
					for m in range(4):
						block(b,.3,.58,m-2,.18,.59,.18,STEEL)
						block(b,.3,1.1,m-2,.2,.13,.2,ORANGE)
				if i>=57 and i%13==0 and not R.exit_at(t):
					frame(t,-18)
					street_lot(i)
				if i%9==0:
					frame(t,12)
					palm(i)
				# Additional planted bays outside the rail, clear of dock approaches.
				elif i%9==4 and i%20>2 and i%20<18 and i%12>1 and i%12<11:
					frame(t,12)
					palm(i)
				if i%20==0:
					frame(t,R.outer_edge(t)+14)
					boat(i,t>5)
				if t>.71:
					if i%11==0:
						frame(t-.025 if i==0 else t,-30)
						tower(i,12+i%16)
				elif i>=26 and i%13==0:
					frame(t+.014 if i==26 else t,-85)
					tower(i,20+i%31)
			if not yard and not under and not R.exit_at(t) and not R.apron(t):
				if i>=55 and i!=96 and i%8==0 and (not shore or abs((i+6)%13-6)>3):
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
			if i>=31 and i%31==0 and not under:
				frame(t,-116)
				coast.piers[i/31]=origin
				block(a,0,-2,0,20,2,18,STEEL)
				tower(i+4,26+i%61)
			if i in [20,81,240,800]:
				frame(t,116)
				vessel()
		var base=Spatial.new()
		var fine=Spatial.new()
		add_child(base)
		base.add_child(fine)
		coast.district(base)
		var caster=a.emit(base,stone)
		lamps.emit(base,lit)
		road.emit(base,tar)
		b.emit(fine,stone)
		# Keep narrow street details spatially separate from inland facades and
		# seaward rigging. Native AABB/frustum tests reject whole material batches.
		facade.emit(fine,stone)
		quay.emit(fine,stone)
		parking.emit(fine,stone)
		var foliage=leaves.emit(base,greenery)
		if foliage: foliage.extra_cull_margin=1.4
		shade_batch.emit(fine,shade_mat)
		var shafts=cones.emit(fine,beam_mat)
		base.name="District%02d"%chunk
		fine.name="Street"
		if caster: caster.name="Architecture"
		sectors.append([R.at((chunk+.5)*TAU/32),base,fine,caster,foliage,shafts])
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	coast.contour(self,water)
	coast.finish(self)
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
	coast.warning_lights(self)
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
	contact_shadow(0,-.119,0,16,18)
	var w=11.0
	var l=13.0+float(i%3)*2
	var h=7.8+float(i%4)*.7
	var pale=Color(["9ca9a6","b8ada0","84949f","a8aaae"][int(i/15)%4])
	var roof=Color(["3c6063","9a463b","4e5a66"][int(i/15)%3])
	if i==105:
		# Retain the east loading face and roof. Split the street face at
		# [-6.45,1.15] to make a real open bay instead of hiding a solid box.
		for wall in [-1,1]:
			block(a,wall*(w-.1),h*.5,0,.1,h*.5,l,pale)
		block(a,0,h*.5,l-.1,w,h*.5,.1,pale)
		block(a,-8.725,h*.5,-l+.1,2.275,h*.5,.1,pale)
		block(a,6.075,h*.5,-l+.1,4.925,h*.5,.1,pale)
		block(a,-2.65,(h+5)*.5,-l+.1,3.8,(h-5)*.5,.1,pale)
		block(a,-2.65,-.065,-l-9,9,.051,9.2,Color("49515c"))
	else:
		block(a,0,.23,0,w+.5,.23,l+.44,Color("777f83"))
		block(a,0,h*.5,0,w,h*.5,l,pale)
	for side in [-1,1]:
		if i==105 and side<0: continue
		a.quad(p(w,.5,side*(l+.015)),p(-w,.5,side*(l+.015)),p(-w,h,side*(l+.015)),p(w,h,side*(l+.015)),pale,Vector2(6,0),Vector2(7,1))
		var q=side*(l+.31)
		block(b,-4.12,1.48,q,.83,1.25,.12,STEEL)
		block(b,-4.12,1.46,q+.14*side,.65,1.12,.05,roof)
		block(b,-4.12,1.95,q+.20*side,.54,.39,.032,Color("799eab"))
		block(b,-3.7,1.38,q+.26*side,.14,.026,.026,MILK)
		block(b,-4.12,.21,q+.36*side,1.01,.21,.56,Color("80888b"))
		block(b,-4.12,2.85,q+.35*side,1.06,.10,.58,STEEL)
		block(lamps,-4.12,2.72,q+.48*side,.41,.048,.11,MILK)
		fixture(p(-4.12,2.68,q+.48*side),p(-4.12,.22,q+1.1*side),4.7,Color("ffe6c6"),.86)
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
			if i==105 and side<0 and k<=0: continue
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
	coast.vent(self,w,i)
	for j in range(14):
		var d=x.rotated(Y,j*TAU/14)*4.2
		var e=d.rotated(Y,TAU/14)
		var q=p(0,0,w)
		for h in [0,18,19]:
			var u=Y*h
			var v=Y*(18 if h==0 else (19 if h==18 else 25+i%9))
			a.quad(q+d+u,q+e+u,q+e+v,q+d+v,(RED if h==18 else MILK).darkened(.19+.17*d.normalized().x))
func tower(i,h):
	var street=b
	b=facade
	facade_bays(i,h)
	b=street

func facade_bays(i,h):
	var c=Color(["395569","657b81","a19e94","304153","647783","8c897e"][i%6])
	var d=7.0+float(i%5)
	var l=8.0+float(i%4)
	var kind=int(i/6)%4
	contact_shadow(0,-.118,0,d+6,l+6)
	block(a,0,.36,0,d+1,.49,l+1,Color("adb0aa"))
	block(a,0,1.6,0,d,1.25,l,c.darkened(.28))
	var core=h if kind==0 else h*.72
	block(a,0,core*.5+1.9,0,d,core*.5,l,c)
	if kind!=0:
		block(a,0,(h+core)*.5+1.9,0,d*.72,(h-core)*.5,l*.77,c.lightened(.065))
	block(a,0,h+2.25,0,d*.57,.46,l*.62,STEEL)
	# Fold the repeating window grid into four continuous UV strips per tier.
	# Recessed plinth, roof, raised mullions and balcony nosings retain parallax.
	for story in range(1 if kind==0 else 2):
		var w=d if not story else d*.72
		var span=l if not story else l*.77
		var bottom=3.57 if not story else core+2.0
		var top=core+1.84 if not story else h+1.81
		if top-bottom<1: continue
		for side in [-1,1]:
			var u=side*(w+.047)
			var v=side*(span+.047)
			var uv=Vector2(2,0)
			var v2=Vector2(3,max(1,round((top-bottom)/3.18)))
			a.quad(p(u,bottom,-span),p(u,bottom,span),p(u,top,span),p(u,top,-span),c,uv,v2)
			a.quad(p(-w,bottom,v),p(w,bottom,v),p(w,top,v),p(-w,top,v),c.darkened(.13),uv,v2)
			for k in [-1,0,1]:
				block(b,u,(bottom+top)*.5,span*k*.50,.119,(top-bottom)*.5,.072,c.lightened(.22))
			if kind in [1,3]:
				for floor_no in range(1,int(v2.y),2):
					var cy=lerp(bottom,top,floor_no/v2.y)
					block(b,0,cy,v, w*.7,.12,.62,Color("b6bbb4"))
					block(b,0,cy+.83,v+.58*side,w*.7,.052,.05,STEEL)
					for k in [-1,1]: block(b,k*w*.69,cy+.42,v+.58*side,.05,.4,.05,STEEL)
	for side in [-1,1]:
		var front=side*(d+.44)
		var accent=[AQUA,ORANGE,Color("be996a"),MILK][kind]
		# Folded marquee, brushed surrounds and inset transom above the entrance.
		var lip=front+side*1.88
		block(b,lip,3.32,0,.09,.09,l*.82,c.darkened(.45))
		for k in [-1,1]:
			block(b,front+side*.27,1.84,k*1.42,.09,1.13,.07,accent)
			block(b,front+side*.24,1.27,k*.70,.035,.028,.64,MILK)
			block(b,lip,3.14,k*l*.54,.04,.125,l*.19,STEEL)
			for j in range(3):
				block(b,lip+side*.048,3.14,k*(l*.54+.22*j),.015,.085,.039,accent)
		block(b,front+side*.28,2.79,0,.104,.072,1.50,c.lightened(.34))
		block(b,front,1.78,0,.13,.99,l*.76,Color("203847"))
		for k in range(-3,4):
			block(b,front+.16*side,1.78,k*l*.249,.051,1.07,.058,Color("98a59e"))
		for k in [-1,1]:
			block(b,front+side*.23,1.71,k*.117,.066,.30,.026,MILK)
		block(b,front+side*.74,3.07,0,1.08,.081,l*.81,STEEL)
		block(b,front+side*1.81,3.12,0,.045,.12,l*.81,accent)
		for k in [-1,1]:
			block(b,front+side*1.33,1.5,k*l*.69,.12,1.54,.12,Color("4b5857"))
			block(lamps,front+side*.94,2.94,k*l*.34,.24,.037,.51,Color("ffe4c8"))
		fixture(p(front+side*.94,2.89,0),p(front+side*1.9,.22,0),7.1,Color("ffe1be"),1.02)
		for j in range(3):
			block(b,front+side*(.48+j*.51),.62-j*.17,0,.27,.09+j*.085,l*.43,Color("b8b7a9"))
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
	block(a,0,.02,0,2.7,.16,5.1,Color("a59c8d"))
	a.quad(p(-2.62,.186,-5),p(2.62,.186,-5),p(2.62,.186,5),p(-2.62,.186,5),Color("bcae99"),Vector2(4,0),Vector2(5,1))
	# Waterfront cafe table, foot, contrasting rim, umbrella and ribs.
	tube(b,p(0,.19,-2.98),p(0,1,-2.98),.105,.067,STEEL,8)
	tube(b,p(0,.2,-2.98),p(0,.23,-2.98),.48,.39,STEEL,10)
	tube(b,p(0,.96,-2.98),p(0,1.03,-2.98),.68,.68,Color("8c6843"),14)
	tube(b,p(0,1,-2.98),p(0,3.1,-2.98),.041,.032,STEEL,6)
	for j in range(12):
		var v=x.rotated(Y,j*TAU/12)
		var w=x.rotated(Y,(j+1)*TAU/12)
		var c=p(0,1.03,-2.98)
		b.panel(c,c+v*.68,c+w*.68,c,Color("c2915a"))
		c=p(0,2.58,-2.98)
		var col=MILK if j%2 else (RED if i%2 else Color("218888"))
		a.panel(c+Y*.56,c+v*2,c+w*2,c+Y*.56,col)
		a.panel(c+v*2,c+w*2,c+w*2-Y*.14,c+v*2-Y*.14,col.darkened(.13))
		rod(b,c+Y*.51,c+v*1.96,.026,STEEL)
	block(b,0,.204,3.4,.088,.012,1.04,Color("625f51"))
	contact_shadow(0,.193,-2.8,2.45,2.25)
	for u in [-1.85,1.85]:
		contact_shadow(u,.194,3.4,1.14,1.58)
		contact_shadow(u,.193,0,1.4,2.1)
		block(a,u,.18,0,.63,.22,1.18,Color("99918a"))
		block(a,u,.42,0,.49,.035,1.03,Color("555e3f"))
		for j in range(4):
			shrub(p(u,.83,-.82+j*.55),Vector3(.46,.44,.40),i+j)
		for k in [-1,1]:
			var w=3.4+k*.68
			for dx in [-.23,.23]:
				rod(b,p(u+dx,.19,w),p(u+dx*.8,.57,w),.041,STEEL)
				block(b,u+dx,.206,w,.084,.024,.094,STEEL)
			rod(b,p(u-.36,.48,w),p(u-.36,1.22,w),.035,STEEL)
			block(b,u,.76,w,.31,.031,.04,STEEL)
			block(b,u+.25,.62,w,.04,.15,.04,STEEL)
			block(b,u,.48,w,.32,.032,.048,STEEL)
		for j in range(5):
			block(b,u+(j-2)*.125,.55,3.4,.05,.06,.88,Color("a18b67"))
		for j in range(4):
			block(b,u-.31,.78+j*.12,3.4,.042,.048,.88,Color("be8652") if j%2 else Color("ac7948"))
		for d in [-1,1]:
			block(b,u+.60*d,.44,0,.06,.044,1.19,Color("b8afa3"))
			block(b,u,.44,1.15*d,.63,.044,.052,Color("b8afa3"))
		coastal_tree(p(u,.457,0),3.75+.43*cos(i),i+int(u),2)

func urban_lot(i):
	# Sidewalk plaza with parking spaces, planted beds, service fixtures and shelter.
	contact_shadow(-3.65,.191,0,2.2,6.86)
	var color=Color(["797e80","8d8980","777c82"][i%3])
	block(a,0,.02,0,5.9,.16,7.1,color)
	block(a,-3.8,.21,0,1.8,.2,6.1,Color("707972"))
	block(a,-3.8,.45,0,1.57,.10,5.8,Color("626f4a"))
	for k in [-1,1]:
		var base=p(-3.8,.55,k*3.7)
		coastal_tree(base,3.3+float((i+k+9)%4)*.45,abs(i+k),2 if (i+k)%3 else 1)
		for j in range(3):
			shrub(base+x*(j-1)*.7+Y*.20,Vector3(.44,.32,.38),i+j)
	for j in range(4):
		var w=-5.5+j*3.1
		block(b,2.2,.197,w,2.35,.018,.06,MILK)
		block(b,5.36,.22,w+1.2,.085,.03,1.25,Color("a0acae"))
	parking_group(i+900,2.64,.181,-.65,3)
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
# Static extraction of the selectable Coach loft. No physics, controller or
# per-car texture allocation. Compact ring indices preserve arch, waist and roof.
var fleet={}
var parked=[]
func parked_car(u,y,w,style,paint,flip):
	if not fleet.has(style):
		var car=preload("res://coach.gd").new()
		car.type=style
		car.extent=car.EXTENTS[style]
		var rows=[]
		for axis in [-1,1]:
			var rings=[]
			for m in [-1.0,-.88,-.75,-.62,-.5,-.36,-.14,.09,.30,.47,.61,.74,.87,1]:
				rings.append(car.sections(m*car.extent,axis))
			rows.append(rings)
		fleet[style]=rows
		car.body.free()
		car.free()
	var center=p(u,y,w)
	contact_shadow(u,y-.009,w,3.0,1.58)
	var transform=Transform(Basis(z*flip,Y,-x*flip),center)
	parked.append([style,center])
	var glass=Color("385671")
	var tyre=Color("151c25")
	var indices=[0,2,5,8,9,11,13,15]
	var extent=preload("res://coach.gd").EXTENTS[style]
	for axis in [-1,1]:
		var rings=fleet[style][int(axis>0)]
		for j in range(rings.size()-1):
			var r=rings[j]
			var q=rings[j+1]
			for m in range(indices.size()-1):
				var left=indices[m]
				var right=indices[m+1]
				var c=paint.darkened(.16) if m<2 else paint.lightened(.15 if m==2 else .02)
				if m==4 and j in [4,5,6,8,9]: c=glass
				if m>=5 and j in [4,5,8,9]: c=glass.lightened(.25)
				if m>=5 and j in [6,7]: c=paint.lightened(.18)
				parking.panel(transform*r[left],transform*q[left],transform*q[right],transform*r[right],c)
		for end in [-1,1]:
			var row=rings[0 if end<0 else -1]
			for m in range(indices.size()-1):
				parking.panel(transform*row[indices[m]],transform*row[indices[m+1]],transform*Vector3(0,.34,extent*end),transform*Vector3(0,.34,extent*end),paint)
			var f=u+extent*end*-flip
			if axis==1:
				block(parking,f,.32+y,w,.047,.133,.58,tyre)
				block(parking,f-end*flip*.055,.33+y,w,.014,.071,.18,MILK)
			block(parking,f,.53+y,w+axis*.51,.065,.05,.218,Color("ed2015") if end>0 else Color("d5eef9"))
			var hub=transform*Vector3(.98*axis,.345,end*1.34)
			var normal=z*axis*flip
			tube(parking,hub-normal*.205,hub,.345,.345,tyre,12)
			for k in range(12):
				var d=x.rotated(normal,k*TAU/12)
				var e=x.rotated(normal,(k+1)*TAU/12)
				parking.panel(hub+d*.345,hub+e*.345,hub+e*.221,hub+d*.221,tyre)
				parking.panel(hub+d*.223,hub+e*.223,hub,hub,Color("c7cdd0") if k%2 else STEEL)
	# Contact patch under the parked chassis.
	parking.panel(p(u-1.97,y+.004,w-.92),p(u+1.97,y+.004,w-.92),p(u+1.97,y+.004,w+.92),p(u-1.97,y+.004,w+.92),Color("323b45"))

func parking_group(site,u,y,w,capacity):
	var occupied=occupancy(parking_seed,site,capacity)
	var random=RandomNumberGenerator.new()
	random.seed=int(parking_seed)*5119+site*11939
	for j in range(capacity+1):
		block(b,u,y+.015,w+(j-capacity*.5)*2.75,2.55,.012,.045,Color("dedbca"))
	for j in occupied:
		var shade=Color(["375d7a","b33f3e","c9b39b","d3d7d2","cc5833","54a496","d99b31"][random.randi_range(0,6)])
		parked_car(u,y+.015,w+(j-(capacity-1)*.5)*2.75,random.randi_range(0,6),shade,1 if random.randi_range(0,1) else -1)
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
func spray(center,size,direction,kind,tone):
	var uv=Vector2(kind%2,int(kind/2))*.5
	var dx=direction*size.x
	var dy=(Y+direction.cross(Y)*size.z).normalized()*size.y
	leaves.quad(center-dx+dy,center+dx+dy,center+dx-dy,center-dx-dy,tone,uv,uv+Vector2(.5,.5))

func shrub(center,radius,seed_value):
	for j in range(3):
		spray(center,radius*1.28,x.rotated(Y,j*1.07+seed_value),(seed_value+j)%4,Color("cedbac"))

func coastal_tree(root,h,seed_value,kind):
	species[kind]+=1
	var lean=x.rotated(Y,seed_value*.83)*h*.075
	var top=root+Y*h+lean
	var bark=Color(["806654","665042","88664d"][kind])
	var r0=h*(.048 if kind==0 else .043)
	var mid=root+Y*h*.56+lean*.3
	if kind<2:
		tube(a,root,mid,r0,r0*.68,bark,8)
		tube(a,mid,top,r0*.68,r0*.45,bark,8)
		for j in range(1,9):
			var f=j/9.0
			var at=root.linear_interpolate(mid,f*2) if f<.5 else mid.linear_interpolate(top,(f-.5)*2)
			tube(b,at-Y*.025,at+Y*.025,r0*(1.0-.48*f)+.025,r0*(1.0-.48*f)+.025,bark.darkened(.34),7)
		# Three crown strata. The curve and droop vary with frond age.
		var n=28 if kind==0 else 23
		for j in range(n):
			var age=float(j)/n
			var dir=x.rotated(Y,j*2.39996+seed_value+.13*cos(j))
			var cross=dir.cross(Y)
			var reach=h*(.61 if kind==0 else .53)*(.87+.13*sin(j*4.1+seed_value))*smoothstep(-.22,.45,age)
			var rise=h*(.35-.66*age+.055*cos(j*8.13))
			var tint=Color("eff2bf").linear_interpolate(Color("6b995f"),age)
			if j>n-4: tint=Color("af9251")
			var pivot=top-Y*.24*age
			var span=h*(.078 if kind==0 else .10)*(.93+.15*sin(j))
			var twist=(cross+Y*(.41*sin(j+seed_value))).normalized()*span
			var left=pivot-twist
			var right=pivot+twist
			for k in range(1,6):
				var f=k*.2
				var q=pivot+dir*reach*f+Y*(h*.134*sin(f*PI)+rise*f)+cross*.14*f*f
				var wing=twist.rotated(dir,.54*f*sin(j*2.1))
				leaves.quad(left,right,q+wing,q-wing,tint,Vector2(2.0,f-.2),Vector2(3.0,f))
				left=q-wing
				right=q+wing
			if j<7:
				var collar=top+dir*r0*.56
				tube(b,collar-Y*.41,collar+dir*.23+Y*.2,r0*.29,.042,Color("919647"),4)
	else:
		var high=seed_value%2==0
		var branch=root+Y*h*.43+lean*.26
		tube(a,root,branch,r0,r0*.59,bark,7)
		tube(a,branch,top,r0*.61,r0*.08,bark,6)
		for j in range(8):
			var dir=x.rotated(Y,j*2.399+seed_value*.73)
			var start=branch.linear_interpolate(top,j*.052)
			var joint=start+dir*h*(.15+.05*cos(j))+Y*h*.18
			tube(a,start,joint,r0*.46,r0*.235,bark,5)
			for k in [-1,1]:
				var v=dir.rotated(Y,.51*k)
				var tip=joint+v*h*(.19+.05*sin(j*2.7))+Y*h*(.16+.065*cos(j*7+k))
				tube(b,joint,tip,r0*.23,r0*.052,bark,4)
				var tint=Color("aec6a3").lightened(.12+.12*sin(j+seed_value))
				var size=Vector3(h*.273,h*(.26 if high else .196),k*.63)
				spray(tip,size,v,(j+seed_value)%4,tint)
				spray(tip+Y*.061*h,size*.95,v.cross(Y),(j+seed_value+1)%4,tint)
		for j in range(6):
			var radial=x.rotated(Y,j*2.4+seed_value)
			var limb=top+radial*h*.328-Y*h*(.13+.088*sin(j))
			spray(limb,Vector3(h*.26,h*.17,.47),radial.cross(Y),j%4,Color("b6cc88") if seed_value%4 else Color("efbb65"))
			# Staggered leaf particles use the same cutout draw and a world clock.
			var dx=radial*.085
			var dy=Y*.133
			var tint=Color("ddb94f") if j%2 else Color("89a938")
			tint.a=clamp((limb.y-root.y)/12.0,.01,.98)
			leaves.quad(limb-dx+dy,limb+dx+dy,limb+dx-dy,limb-dx-dy,tint,Vector2(4+j*2+seed_value%35*2,0),Vector2(5+j*2+seed_value%35*2,1))
		for j in range(4):
			spray(top,Vector3(.32*h,.25*h,.7),x.rotated(Y,j*1.2),j,Color("dfedba"))
func palm(i):
	# Roots on the measured quay surface; mature trees alternate by sector.
	contact_shadow(0,.046,0,1.6,2.1)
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
	var street=b
	b=quay
	freighter()
	b=street

func freighter():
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
	coast.tick(self,eye,hour)
	bay.update(eye,hour,inspection)
	if signals.visible!=free: focus=-1
	signals.visible=free
	blockers.visible=not free
	if last_tone!=tone or hour!=last_hour:
		last_tone=tone
		stone.set_shader_param("tint",tone)
		greenery.set_shader_param("tint",tone)
		lit.albedo_color=Color(1.15,.92,.7) if hour>=2 else Color(.76,.86,.94)
	if focus!=gate:
		focus=gate
		for i in range(14): gates[i].visible=free or i==gate or i==0
	elapsed += get_process_delta_time()
	for row in hoists:
		var node=row[0]
		var near=row[1].distance_squared_to(eye)<170*170
		if node.visible!=near: node.visible=near
		if near:
			var phase=fposmod(elapsed*.10+row[2],1.0)
			var u=smoothstep(.12,.45,phase)*(1-smoothstep(.68,.95,phase))
			var y=smoothstep(.02,.18,phase)*(1-smoothstep(.52,.68,phase))
			node.translation=row[1]+row[3]*u*9+Y*y*8
			row[4].translation=row[1]+row[3]*u*9+Y*(2.76+y*8)
			row[4].scale.y=max(.12,1-y*8/21.0)
			row[4].visible=true
		else: row[4].visible=false
	if last_hour==hour and last.distance_squared_to(eye)<9 and last_tier==tier and last_inspection==inspection: return
	last_hour=hour
	beam_mat.set_shader_param("power",.42 if hour==2 else 1.0)
	last_inspection=inspection
	last=eye
	last_tier=tier
	active_districts=0
	active_details=0
	for row in sectors:
		var d=row[0].distance_to(eye)
		row[1].visible=inspection or d<420+55*tier
		row[2].visible=d<82+13*tier+(9 if row[2].visible else 0)
		active_districts+=int(row[1].visible)
		active_details+=int(row[2].visible)
		if row[4]: row[4].visible=d<192+23*tier+(14 if row[4].visible else 0)
		if row[5]: row[5].visible=hour>=2 and tier>=1 and row[2].visible
		if row[3]: row[3].cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_DOUBLE_SIDED if tier>=3 and hour<3 and d<72 else GeometryInstance.SHADOW_CASTING_SETTING_OFF
