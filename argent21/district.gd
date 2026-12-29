extends Reference
# Port service court. All horizontal coordinates are metres in the x,-z
# frame of district_plan. Reuse the district's material and foliage batches.
const R=preload("res://velora.gd")
const D=R.PLAN
const Y=Vector3.UP
const X=Vector2.RIGHT
const Z=Vector2.DOWN
const WHITE=Color("fcf6db")
const INK=Color("27394a")
const PAINT=Color("ffb544")
const PAVER=Color("cbbeab")
const METAL=Color("95adb1")
const RED=Color("d94734")
const SOIL=Color("64793d")
const TEAL=Color("28c4bb")

func orient(h,p,angle=0.0):
	h.origin=D.world(p)
	h.x=Vector3.RIGHT.rotated(Y,angle)
	h.z=Vector3.FORWARD.rotated(Y,angle)

func build(h,chunk):
	D.prepare(R)
	orient(h,D.ring)
	if chunk==0:
		street(h)
		green(h)
		for base in [Vector2(359,16),Vector2(359,49)]:
			orient(h,base,.08)
			h.tower(int(base.x),18+int(base.y)%17)
		terrace(h,Vector2(447,65),-.21,2)
		terrace(h,Vector2(437,12),-.41,5)
	elif chunk==1:
		parking(h)
		terrace(h,Vector2(418.6,109),PI,3)
		terrace(h,Vector2(440,94),0,4)
		terrace(h,Vector2(415,140),PI,6)
		terrace(h,Vector2(452,144),-PI*.5,1)
	elif chunk==2:
		for i in [57,69,79]:
			h.frame(i*D.STATION,-66)
			terrace(h,D.flat(h.origin),i*D.STATION,2+i%4)
	else:
		terrace(h,D.shop(-12,-14),R.BAY,7)
		terrace(h,D.shop(15,-10),R.BAY+PI,8)
		# Final guidance follows the actual dock frame.
		for s in [-1,1]:
			for j in range(6):
				stripe(h,D.shop(s*3.36,-1-j*2),D.shop(s*3.36,-2-j*2),.17,PAINT)
		arrow(h,D.shop(0,-10),D.inward)

func stripe(h,a,b,width,col,height=.021):
	var v=(b-a).normalized().tangent()*width*.5
	h.a.panel(D.world(a+v,height),D.world(b+v,height),D.world(b-v,height),D.world(a-v,height),col)

func arrow(h,p,way):
	stripe(h,p-way*1.7,p+way*.99,.34,WHITE)
	var corner=p+way*.23
	h.a.panel(D.world(corner+way.tangent()*.9,.024),D.world(corner-way.tangent()*.9,.024),D.world(p+way*1.84,.024),D.world(p+way*1.84,.024),WHITE)

func offset(i):
	var n=D.outline.size()
	var p=D.outline[i]
	var u=(p-D.outline[(i+n-1)%n]).normalized().tangent()
	var v=(D.outline[(i+1)%n]-p).normalized().tangent()
	return (u+v)/max(.64,1.0+u.dot(v))

func street(h):
	# One triangulation, continuous world-space grain (port.shader). No
	# overlapping asphalt strips at the junctions, or kerbs across a mouth.
	for i in D.triangles:
		var p=D.outline[i]
		h.a.vertex(D.world(p),Vector2.ZERO,Color("4b5361"))
	for i in range(D.outline.size()):
		var j=(i+1)%D.outline.size()
		var p=D.outline[i]
		var q=D.outline[j]
		var mid=(p+q)*.5
		if R.lateral(D.world(mid))> -9: continue
		if abs((mid-D.door).dot(D.inward))<.1: continue
		if D.ROOF.grow(.1).has_point(mid): continue
		var u=offset(i)
		var v=offset(j)
		var a=D.world(p,.17)
		var b=D.world(q,.17)
		var c=D.world(q+v*.36,.17)
		var d=D.world(p+u*.36,.17)
		h.a.panel(D.world(p,-.09),D.world(q,-.09),b,a,Color("a29d91"))
		h.a.panel(a,b,c,d,WHITE if i%5 else PAINT)
		h.a.panel(d,c,D.world(q+v*1.22,-.128),D.world(p+u*1.22,-.128),PAVER)
		h.a.panel(D.world(p-u*.18,.018),D.world(q-v*.18,.018),D.world(q-v*.32,.018),D.world(p-u*.32,.018),PAINT)
		if i%7==0 and p.distance_to(q)>2.2:
			var forward=(q-p).normalized()
			var inlet=mid-forward.tangent()*.68
			stripe(h,inlet-forward*.5,inlet+forward*.5,.37,INK)
			for m in range(-3,4):
				var t=inlet+forward*m*.136
				stripe(h,t-forward*.024,t+forward*.024,.32,METAL,.027)
	for i in range(0,96,4):
		for j in range(2):
			var u=X.rotated((i+j)*TAU/96)
			var v=X.rotated((i+j+1)*TAU/96)
			stripe(h,D.ring+u*19,D.ring+v*19,.19,WHITE)
	for i in range(0,D.route.size()-1,2):
		var p=D.route[i]
		var q=D.route[i+1]
		if p.distance_to(D.ring)<34 or p.distance_to(D.door)<16: continue
		if p.y>106 and p.y<127: continue
		stripe(h,p,p.linear_interpolate(q,.77),.17,WHITE)
		if i in [14,32,54,68]:
			var way=(q-p).normalized()
			for side in [-1,1]:
				arrow(h,p+way.tangent()*side*3.8,way*side)
	for pair in D.edges:
		var t=(pair[0]+pair[1])*.5*D.STATION
		var way=X.rotated(t)
		for side in [-1,1]:
			arrow(h,D.flat(R.at(t,-21))+way.tangent()*side*4.2,way*side)
		for i in range(pair[0]+1,pair[1]-1):
			stripe(h,D.flat(R.at(i*D.STATION,-11.7)),D.flat(R.at(i*D.STATION,-15.5)),.57,WHITE)

func green(h):
	var p=D.ring
	var r=D.ISLAND
	for i in range(56):
		var a=X.rotated(TAU*i/56)
		var b=X.rotated(TAU*(i+1)/56)
		var u=D.world(p+a*r,.22)
		var v=D.world(p+b*r,.22)
		var x=D.world(p+a*(r-.32),.22)
		var z=D.world(p+b*(r-.32),.22)
		h.a.panel(u,v,v-Y*.22,u-Y*.22,Color("b9b39e"))
		h.a.panel(u,v,z,x,WHITE)
		h.a.panel(x,z,D.world(p,.55),D.world(p,.55),SOIL.lightened(.036*sin(i*2)))
		if i%2==0:
			h.shrub(D.world(p+a*(3.89+.36*cos(i)),.6),Vector3(.72,.53,.7),i)
	h.coastal_tree(D.world(p,.48),11.8,138,2)
	h.contact_shadow(0,.57,0,3.7,3.7)

func light(h,u,w):
	var aim=h.p(u+1.35,.06,w)
	var base=h.p(u,0,w)
	var tip=base+Y*5.75
	h.tube(h.a,base-Y*.12,tip,.12,.069,INK)
	h.tube(h.a,base,base+Y*.54,.23,.18,INK)
	h.rod(h.a,tip,tip+h.x*1.44+Y*.43,.079,INK)
	h.block(h.a,u+1.49,6.18,w,.68,.105,.25,INK)
	h.block(h.lamps,u+1.49,6.055,w,.58,.048,.195,WHITE)
	h.fixture(h.p(u+1.49,6,w),aim,11.7,Color("ffd9a4"),1.25)

func terrace(h,where,angle,seed_id):
	orient(h,where,angle)
	h.block(h.a,0,-.05,0,1.76,.14,4.63,PAVER)
	h.block(h.a,0,.28,-2.62,1.5,.215,1.73,METAL)
	h.block(h.a,0,.51,-2.62,1.36,.034,1.57,SOIL)
	h.coastal_tree(h.p(0,.54,-2.77),4.65+seed_id*.27,seed_id,seed_id%3)
	for j in range(5):
		var a=j*TAU/5
		h.shrub(h.p(cos(a)*1.03,.79,-2.64+sin(a)*1.16),Vector3(.65,.43,.47),j+seed_id)
	light(h,-.97,3.78)
	# Timber bench, steel end supports and a slatted litter bin.
	for s in [-1,1]:
		var w=1+s
		h.block(h.b,0,.31,w,.32,.24,.07,INK)
		h.block(h.b,-.34,.77,w,.05,.47,.067,INK)
	for j in range(5):
		var wood=Color("b97746").lightened(.044*j)
		h.block(h.b,-.305+j*.152,.56,1,.069,.05,1.19,wood)
		h.block(h.b,-.29,.67+j*.135,1,.041,.054,1.18,wood)
	var root=h.p(.55,.1,3.15)
	h.tube(h.b,root,root+Y*.92,.32,.37,INK,12)
	h.tube(h.b,root+Y*.88,root+Y*.98,.39,.37,METAL,12)
	for j in range(12):
		var side=h.x.rotated(Y,j*TAU/12)
		h.rod(h.b,root+side*.33,root+side*.37+Y*.86,.038,PAVER)
	h.b.box(root+Y*.95,Vector3(.22,.015,.22),INK)
	h.contact_shadow(0,.098,1,1.3,2.33)

func parking(h):
	orient(h,Vector2(D.AISLE,95))
	# Single 21.6 m span, with the entire central frontage permanently clear.
	h.block(h.a,0,5.82,0,12.95,.29,10.38,RED)
	h.a.panel(h.p(-12.92,5.51,-10.36),h.p(12.92,5.51,-10.36),h.p(12.92,5.51,10.36),h.p(-12.92,5.51,10.36),INK)
	h.block(h.a,0,5.26,9.87,12.81,.29,.38,INK)
	h.block(h.a,0,2.76,-9.88,12.5,2.82,.13,METAL)
	h.block(h.a,0,1.28,-9.65,12.36,.23,.14,TEAL)
	h.block(h.a,0,.19,-8.89,12.42,.19,1.09,INK)
	h.block(h.a,0,5.31,10.29,1.21,.99,.09,TEAL)
	for v in [4.74,5.32,5.89]:
		h.block(h.lamps,.39 if v<5 else -.02,v,10.395,.093 if v<5 else .51,.082,.036,WHITE)
	for u in [-.41,.43]:
		h.block(h.lamps,-u,5.605,10.395,.09,.26,.036,WHITE)
	h.block(h.lamps,.41,5.02,10.395,.09,.28,.036,WHITE)
	for i in range(17):
		h.block(h.b,(i-8)*1.5,6.17,0,.051,.081,10.3,RED.darkened(.18))
	for i in [-7,-2,3,8]:
		h.block(h.a,0,5.37,i,12.4,.13,.18,METAL)
		for u in [-6,6]:
			h.block(h.lamps,u,5.19,i,1.73,.067,.14,WHITE)
			if i==-2 or i==8: h.fixture(h.p(u,5.12,i),h.p(u,.01,i),10.4,Color("d2eaff"),.88)
	for s in [-1,1]:
		h.block(h.a,s*12.32,2.74,0,.18,2.83,10,Color("859ca5"))
		h.block(h.a,s*11.65,.17,0,.84,.17,10,INK)
		h.block(h.a,s*11.6,2.65,9.69,.77,2.66,.31,Color("bdc7c7"))
		for j in range(6):
			h.block(h.b,s*11.65,.54+j*.24,10.02,.74,.115,.028,INK if j%2 else PAINT)
		for j in range(3):
			h.block(h.a,s*11.72,2.72,-5+j*6,.4,2.78,.27,INK)
		for j in range(6):
			var w=-6+j*2.62
			if (j+s)%3==0:
				tyres(h,s*11.42,w,4+j%3)
			else:
				h.block(h.b,s*11.5,.89,w,.57,.55,.86,RED if j%2 else TEAL)
				for k in range(3): h.block(h.b,s*10.907,.66+k*.29,w,.033,.052,.63,METAL)
	for j in range(7):
		var u=(j-3)*3.42
		h.block(h.b,u,1.01,-8.88,1.28,.63,.75,Color("aa8052") if j%3 else Color("597b87"))
		h.block(h.b,u,1.12,-8.12,.29,.19,.04,WHITE)
		h.block(h.a,u,.015,-4.42,.065,.012,3.12,WHITE)
	for j in range(4):
		var u=(j-1.5)*5.42
		h.block(h.b,u,3.43,-9.68,2.53,.96,.09,Color("4b7890"))
		h.block(h.b,u,3.43,-9.58,.059,.96,.03,INK)
	for s in [-1,1]:
		for j in range(9):
			var w=11.25+j*3.5
			if s<0 and w>14.8 and w<30.3: continue
			h.block(h.a,s*9,.014,w,3,.011,.057,WHITE)
	for i in range(D.BAYS.size()):
		var p=D.BAYS[i]
		h.parked_car(p.x-D.AISLE,.017,p.y-95,[3,1,4,6][i],Color(["d56830","219995","d2dedf","295ea2"][i]),1 if i%2 else -1)
	# A narrow planted splitter separates arrivals and departures.
	var c=D.MEDIAN.position+D.MEDIAN.size*.5
	orient(h,c)
	h.block(h.a,0,.19,0,D.MEDIAN.size.x*.5,.2,.54,METAL)
	h.block(h.a,0,.41,0,4.45,.04,.46,SOIL)
	for j in range(-5,6):
		h.shrub(h.p(.77*j,.72,0),Vector3(.49,.4,.41),j+8)
	for side in [-1,1]:
		arrow(h,c+Z*side*3.67,-X*side)

func tyres(h,u,w,count):
	for j in range(count):
		var start=h.p(u,.34+j*.257,w)
		var end=start+Y*.237
		h.tube(h.b,start,end,.443,.445,Color("1d2732"),12)
		for k in range(12):
			var p=h.x.rotated(Y,k*TAU/12)
			var q=p.rotated(Y,TAU/12)
			h.b.panel(end+p*.445,end+q*.445,end+q*.24,end+p*.24,Color("39414a"))
