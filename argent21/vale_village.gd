extends Reference
# Roadside hamlets. The station, bank and depth anchor a home to the existing road.
# These are scenery addresses, never a replacement for the road or its collision.
const B=preload("res://batch.gd")
const UP=Vector3.UP
const R=preload("res://vale_route.tres")
const OAK=Color("604333")
const SLATE=Color("384449")
const LIME=Color("ffe8b5")
const GLASS=Color("745e49")
const INK=Color("272e32")
const ROCK=.11
const WOOD=.46
const TILE=.69
const RENDER=1.0
# cottage, longhouse, dairy, hay barn, chalet, stone inn, granary
const SHAPES=[
	[5.5,3.9,3.68,3.5,"f3dbab","a06147","487169"],
	[7.2,3.4,3.48,2.8,"efd5ae","595963","5b4850"],
	[5.7,4.5,6.28,2.94,"dda970","783b30","436666"],
	[5.0,5.7,4.91,3.6,"a2583f","484745","edd3a2"],
	[6.2,4.7,5.39,3.13,"d9b791","6f4844","724739"],
	[5.1,3.8,6.82,3.2,"decaae","414458","47666d"],
	[3.83,3.23,3.4,2.82,"9a754a","554843","6b5337"]]
const ADDRESSES=[
	[23,-1,20.0,0],[15,-1,35.0,4],[31,-1,39.0,1],[9,-1,51.0,6],
	[98,1,20.0,3],[108,-1,22.0,1],[114,-1,42.0,6],
	[288,1,20.0,2],[295,1,39.0,6],
	[481,-1,19.0,4],[475,-1,28.0,3],[489,-1,33.0,6],
	[554,1,19.0,5],[546,-1,22.0,2],
	[938,1,21.0,1],[1145,-1,18.0,0],[1349,-1,20.0,4],
	[1573,-1,20.0,3],[1744,1,21.0,5],[2011,-1,21.0,2]]
const TRAILS=[[0,1],[0,2],[1,3],[5,6],[7,8],[9,10],[9,11]]
var sites=[]
var approach={}
var paint=ShaderMaterial.new()
var land
var vtx
var trim
var glass
var footprint=[]
var min_road=1000.0
func prepare(v,world):
	land=v
	paint.shader=preload("res://vale_wall.shader")
	paint.set_shader_param("stone",preload("res://art/rocky_terrain_02-Diffuse.jpg"))
	paint.set_shader_param("boards",preload("res://art/timber.png"))
	paint.set_shader_param("slate",preload("res://art/slate.png"))
	paint.set_shader_param("tint",world.tint)
	world.panels.append(paint)
	for spec in ADDRESSES:
		var i=spec[0]
		var z=-R.normal(i*TAU/R.N)*spec[1]
		var p=R.pts[i]-z*spec[2]
		p.y=R.relief(p.x,p.z)-1.41+max(0,spec[2]-21)*.066
		sites.append([p,z,spec[3]])
		for j in range(i-7,i+8): approach[2*j+int(spec[1]==1)]=true

func near_lane(i,side):
	return approach.has(2*i+int(side==1))

func reserved(p,radius):
	for site in sites:
		if abs(p.x-site[0].x)>radius: continue
		if Vector2(p.x-site[0].x,p.z-site[0].z).length_squared()<radius*radius: return true
	return false

func plinth(p,road_offset):
	var h=p.y
	for site in sites:
		var center=site[0]
		if abs(center.x-p.x)>31 or abs(center.z-p.z)>31: continue
		var d=Vector2(p.x-center.x,p.z-center.z).length()
		h=lerp(h,center.y-.18,(1.0-smoothstep(11.0,30.0,d))*smoothstep(4.0,14.0,road_offset))
	# Delay raising the surrounding hillside until the terrain lattice
	# is clear of the road, even at the tight bend leading to the barn.
	return min(h,p.y+smoothstep(13.0,27.0,road_offset)*8.0)

func align_footings():
	for site in sites:
		var p=site[0]
		var z=site[1]
		var x=UP.cross(z)
		var spec=SHAPES[site[2]]
		var top=-100.0
		for i in [-1,0,1]:
			for j in [-1,0,1]:
				top=max(top,land.surface(p+x*spec[0]*i+z*spec[1]*j))
		p.y=top+.09
		site[0]=p

# Horizontal and vertical dimensions in metres, independent of texture repeat.
func _plane(q,x,y,c,kind):
	c.a=kind
	vtx.quad(q-x-y,q+x-y,q+x+y,q-x+y,c,Vector2.ZERO,Vector2(x.length(),y.length())*2.0)

func _bar(q,x,y,c):
	trim.quad(q-x-y,q+x-y,q+x+y,q-x+y,c)

func _beam(a,b,width,c):
	var axis=(b-a).normalized()
	var n=UP if abs(axis.y)<.92 else Vector3.RIGHT
	var x=n.cross(axis).normalized()*width
	var y=axis.cross(x).normalized()*width
	trim.quad(a-x-y,b-x-y,b+x-y,a+x-y,c.darkened(.22))
	trim.quad(a+x+y,b+x+y,b-x+y,a-x+y,c)
	trim.quad(a+x-y,b+x-y,b+x+y,a+x+y,c.darkened(.12))
	trim.quad(a-x+y,b-x+y,b-x-y,a-x-y,c.darkened(.17))

func _window(q,x,z,frame,h,shutters):
	# Recess under lintel, projecting sill, paired lights and optional plank shutters.
	_bar(q+z*.035,x*.7,UP*(h+.21),INK)
	_bar(q+z*.052,x*.62,UP*(h+.14),LIME.darkened(.14))
	var off=q+z*.076
	glass.quad(off-x*.5-UP*h,off+x*.5-UP*h,off+x*.5+UP*h,off-x*.5+UP*h,GLASS)
	_bar(off+z*.018,x*.036,UP*h,OAK)
	_bar(off+z*.018,x*.52,UP*.034,OAK)
	_bar(off+z*.02-UP*(h+.09),x*.82,UP*.073,LIME)
	_bar(off+z*.026+UP*(h+.106),x*.86,UP*.076,frame)
	if not shutters: return
	for s in [-1,1]:
		var shutter=q+z*.058+x*.897*s
		_plane(shutter,x*.216,UP*(h+.07),frame,WOOD)
		for k in [-1,1]:
			_bar(shutter+UP*h*.72*k+z*.018,x*.21,UP*.039,frame.darkened(.46))

func _porch(q,x,z,accent,kind):
	_bar(q+z*.066+UP*1.16,x*.986,UP*1.36,INK.darkened(.48))
	_plane(q+z*.11+UP*1.16,x*.75,UP*1.22,accent,WOOD)
	_bar(q+z*.122+UP*1.66,x*.49,UP*.361,INK)
	_bar(q+z*.133+UP*1.66,x*.044,UP*.34,LIME)
	_bar(q+z*.133+UP*1.66,x*.49,UP*.033,LIME)
	_bar(q+z*.145+UP*.97+x*.56,x*.112,UP*.053,IVORY)
	for k in range(3):
		var p=q+z*(.32+.36*k)-UP*(.12*k)
		_bar(p,x*1.11,z*.228,Color("aaa594"))
		var riser=.16 if k<2 else max(.19,(p.y-land.surface(p+z*.22)+.38)*.5)
		_bar(p+z*.223-UP*riser,x*1.11,UP*riser,Color("6f665a"))
		for sign_dir in [-1,1]:
			_bar(p+x*1.11*sign_dir-UP*riser,z*.228,UP*riser,Color("786e62"))
	if kind==4: return
	var peak=q+UP*3.07
	var edge=peak+z*1.91-UP*.5
	_plane((peak+edge)*.5,x*1.68,(edge-peak)*.5,SLATE,TILE)
	_bar(edge-UP*.094,x*1.68,UP*.094,LIME)
	for s in [-1,1]:
		var top=edge+x*s*1.43
		_beam(top,top-UP*3.9,.089,OAK)
		_bar(top-UP*.46-z*.56,z*.6,UP*.062,SLATE)
	land.fixtures.append([edge,edge-UP*2.6,9.3,Color("ffbd74"),.68])

const IVORY=Color("ffefcb")
func _loft(q,x,z,w,h,wall,shutter):
	vtx.panel(q-x*w,q+x*w,q+UP*h,q+UP*h,wall.darkened(.23))
	if w>2.0:
		_bar(q+z*.035,x*w,UP*.083,OAK)
		for s in [-1,1]:
			_beam(q+x*.85*s+z*.036,q+x*(w*.44)*s+UP*(h*.51)+z*.036,.066,OAK)
			_beam(q+x*1.26*s+z*.036,q+x*1.26*s+UP*(h*(1.0-1.26/w))+z*.036,.054,OAK)
	_bar(q+UP*.89+z*.06,x*.54,UP*.48,shutter)
	for k in range(4):
		_bar(q+UP*(.61+k*.18)+z*.09,x*.42,UP*.042,INK)

func _roof(p,x,z,w,d,h,c):
	# Ridge runs along z. Gable caps, fascia, gutters, drip edge.
	var ridge=p+UP*h
	for s in [-1,1]:
		var side=p+x*(w+.70)*s-UP*.32
		var span=z*(d+.8)
		_plane((ridge+side)*.5,span,(ridge-side)*.5,c.darkened(.08+.08*s),TILE)
		_bar(side-UP*.135,span,UP*.135,OAK)
		_bar(side+x*s*.04-UP*.165,span,UP*.062,INK)
		for k in [-1,1]:
			var mid=(side+ridge)*.5+span*k
			_bar(mid-UP*.1,(ridge-side)*.5,UP*.12,LIME)
			_bar(mid-UP*.25,(ridge-side)*.5,UP*.036,OAK)
	_beam(ridge-z*(d+.84),ridge+z*(d+.84),.084,c.lightened(.12))

func _barn(p,x,z,w,d,h,roof,ink):
	for sign_dir in [-1,1]:
		var q=p+z*d*sign_dir
		_plane(q+UP*1.73+z*.039*sign_dir,x*2.3,UP*2.06,ink.darkened(.36),WOOD)
		for side in [-1,1]:
			var a=q+z*.093*sign_dir+x*side*1.11
			_bar(a+x*side*1.07+UP*1.73,x*.102,UP*2.07,IVORY)
			_bar(a+UP*(1.66),x*.068,UP*2.04,IVORY)
			_bar(a+UP*1.75,x*.991+UP*(side*1.82),UP*.113,IVORY)
			_bar(a+UP*1.75,x*.991-UP*(side*1.82),UP*.113,IVORY)
		_bar(q+z*.106*sign_dir+UP*3.78,x*2.6,UP*.13,IVORY)
		var sidewall=p+x*w*sign_dir
		for k in [-.76,-.38,.0,.38,.76]:
			_beam(sidewall+z*k*d-UP*.8,sidewall+z*k*d+UP*h,.09,OAK)
		for k in [-.57,-.19,.19,.57]:
			_window(sidewall+z*k*d+UP*2.82,z,x*sign_dir,roof,.48,false)
	land.fixtures.append([p+z*(d+.3)+UP*3.66,p+z*(d+2),7.0,Color("ffb464"),.72])

func _house(site):
	var p=site[0]
	var z=site[1]
	var x=UP.cross(z)
	var kind=site[2]
	var spec=SHAPES[kind]
	var w=spec[0]
	var d=spec[1]
	var h=spec[2]
	var peak=spec[3]
	var wall=Color(spec[4])
	var roof=Color(spec[5])
	var shade=Color(spec[6])
	var wood=kind==3 or kind==6
	var crosswise=kind in [0,1,5]
	var finish=WOOD if wood else (ROCK if crosswise else RENDER)
	var base=Color("9f8d71")
	var front=p+z*d
	for k in [-1,1]:
		for face in [0,1]:
			var n=(z if face==0 else x)*k
			var reach=x*w if face==0 else z*d
			var q=p+n*(d if face==0 else w)
			min_road=min(min_road,abs(R.lateral(q+reach)))
			min_road=min(min_road,abs(R.lateral(q-reach)))
			_plane(q+UP*h*.5,reach,UP*(.5*h),wall.darkened(.0 if not face else .14),finish)
			_plane(q+n*.021-UP*1.14,reach,UP*1.64,base,ROCK)
			_bar(q+n*.043+UP*.48,reach,UP*.062,SLATE)
			_bar(q+n*.041+UP*(h-.16),reach,UP*.16,OAK.darkened(.24))
			if kind in [2,4]:
				_plane(q+n*.029+UP*((h+3.16)*.5),reach,UP*((h-3.16)*.5),OAK,WOOD)
				_bar(q+n*.08+UP*3.17,reach,UP*.13,INK)
			if bool(face)==crosswise:
				_loft(q+UP*h,reach.normalized(),n,reach.length(),peak,wall,shade)
			if kind==3: continue
			for story in range(2 if h>=5.2 else 1):
				var level=1.78+story*(2.52 if kind==4 else 2.86)
				for shift in [-.67,.67] if reach.length()<6.0 else [-.79,-.40,.4,.79]:
					_window(q+UP*level+reach*shift,reach.normalized(),n,shade,.65,not wood)
		for j in [-1,1]:
			var corner=p+x*w*j+z*d*k
			_beam(corner-UP*.52,corner+UP*h,.128,OAK if wood or kind==4 else IVORY)
			_beam(corner-x*.32*j+z*.12*k,corner-x*.32*j+z*.12*k+UP*(h-.16),.041,SLATE)
	if crosswise: _roof(p+UP*h,z,x,d,w,peak,roof)
	else: _roof(p+UP*h,x,z,w,d,peak,roof)
	if kind==3: _barn(p,x,z,w,d,h,roof,shade)
	else: _porch(front,x,z,shade,kind)
	if kind in [0,1,5]:
		# Two deep dormers interrupt the long slate eave.
		for s in [-1,1]:
			var q=p+x*w*.53*s+z*(d*.64)+UP*(h+.25)
			for j in [-1,1]:
				_bar(q+x*1.11*j-z*1.15+UP*.72,z*1.16,UP*.72,wall.darkened(.24))
			_bar(q+UP*.72,x*1.11,UP*.72,wall)
			_window(q+UP*.93,x,z,shade,.42,false)
			_loft(q+UP*1.44,x,z,1.1,1.07,wall,OAK)
			_roof(q+UP*1.44-z*1.2,x,z,.78,.67,1.04,roof)
	if kind==4:
		var deck=front+UP*3.14
		_plane(deck+z*1.12,x*(w-.43),z*1.21,OAK,WOOD)
		_bar(deck+z*2.33,x*(w-.43),UP*.14,INK)
		_bar(deck+z*2.33+UP*.88,x*(w-.43),UP*.061,OAK)
		for j in range(-16,17):
			_bar(deck+z*2.33+x*j*.35+UP*.445,x*.116,UP*.397,shade.lightened(.18))
		for j in [-5,-1.5,1.5,5]:
			_beam(deck+z*2.12+x*j-UP*4.5,deck+z*2.12+x*j,.11,OAK)
	if not wood:
		var stack=p+x*w*.53-z*d*.37+UP*(h+peak-.73)
		trim.box(stack,Vector3(.43,1.91,.43),Color("9c5039"))
		trim.box(stack+UP*1.87,Vector3(.53,.13,.53),SLATE)
		for s in [-1,1]:
			trim.box(stack+UP*2.13+x*.24*s,Vector3(.15,.20,.15),Color("ac6945"))
	# Short interrupted picket sections. Leave the front walk clear.
	for s in [-1,1]:
		var start=front+x*s*1.54+z*3.2
		for k in range(6):
			var q=start+x*s*k*(w-1.52)*.2
			q.y=land.surface(q)
			_beam(q-UP*.24,q+UP*1.08,.068,OAK)
			if k==0: continue
			for hgt in [.4,.88]:
				var a=q-x*s*(w-1.52)*.2
				a.y=land.surface(a)
				_bar((q+a)*.5+UP*hgt,(q-a)*.5,UP*.058,IVORY.darkened(.27))
	footprint.append(front+z*2.72)

func _walk(path,a,b,c,width):
	var total=max(4,int(ceil((a.distance_to(b)+b.distance_to(c))*1.45)))
	var last=[]
	for j in range(total+1):
		var u=float(j)/total
		var p=a.linear_interpolate(b,u)
		var q=b.linear_interpolate(c,u)
		var mid=p.linear_interpolate(q,u)
		var x=UP.cross(q-p).normalized()*width*(1.0+.085*sin(u*PI*6))
		var row=[]
		for f in [-1.32,-.71,.71,1.32]:
			var pt=mid+x*f
			pt.y=land.surface(pt)+(.052 if abs(f)<1.0 else .017)
			row.append(pt)
		if j:
			for k in range(3):
				_trail_edge(path,last,k)
				_trail_edge(path,last,k+1)
				_trail_edge(path,row,k+1)
				_trail_edge(path,last,k)
				_trail_edge(path,row,k+1)
				_trail_edge(path,row,k)
		last=row

func _trail_edge(batch,row,k):
	var pt=row[k]
	var uv=Vector2(pt.x,pt.z)*.36
	var edge=land.dyes[int(round(pt.x/16))*256+int(round(pt.z/16))]
	var grit=Color("dec493").darkened(.086+.062*sin(pt.x*2.5-pt.z*.32))
	batch.vertex(pt,uv,edge if k==0 or k==3 else grit)

# A planted verge beside the porch breaks the empty space of each
# front garden. Leave the gate open and preserve a legible stone path.
func _garden(site,shrubs):
	var z=site[1]
	var x=UP.cross(z)
	var spec=SHAPES[site[2]]
	var front=site[0]+z*spec[1]
	for side in [-1,1]:
		var start=front+x*side*(spec[0]-.67)+z*1.59
		for j in range(4):
			var pt=start-x*side*(spec[0]-2.82)*j/3
			pt.y=land.surface(pt)-.09
			land._tree(shrubs,pt,1.42+.49*sin(pt.x*2+pt.z),1 if j==2 else 2,false)
			for n in range(4):
				var flower=pt+z*.38+x*(n*.23-.33)+UP*(.83+.16*cos(n*13.8+j))
				var shade=Color("ead574") if j%2 else Color("f9e7c6")
				_bar(flower,x*.083,UP*.069,shade)
		var tree=site[0]+x*side*(spec[0]+2.26)-z*2.73
		tree.y=land.surface(tree)-.34
		land._tree(shrubs,tree,5.12+sin(tree.z)*1.53,0,true)

# Low, purposeful yard details respecting the house footprint and road.
# Barns receive hay rolls; domestic yards have varied wood stacks,
# benches and boundary plantings. Every support is terrain-aligned.
func _yard_detail(site,i,shrubs):
	var root=site[0]
	var z=site[1]
	var x=UP.cross(z)
	var spec=SHAPES[site[2]]
	var rng=RandomNumberGenerator.new()
	rng.seed=77139+i*571
	for side in [-1,1]:
		var start=root+x*side*(spec[0]+2.4)-z*(spec[1]+1.8)
		for j in range(4):
			var p=start-z*j*2.0
			if abs(R.lateral(p))<10 or land.garden.near_water(p): continue
			p.y=land.surface(p)
			var q=p-z*1.85
			q.y=land.surface(q)
			_beam(p-UP*.17,p+UP*.92,.073,OAK)
			if j<3:
				_beam(p+UP*.72,q+UP*.72,.043,OAK)
				_beam(p+UP*.39,q+UP*.39,.04,OAK.darkened(.13))
		for j in range(3):
			var p=root+x*side*(spec[0]+rng.randf_range(3.4,6.8))-z*rng.randf_range(0,4)
			if abs(R.lateral(p))<11 or land.garden.near_water(p): continue
			p.y=land.surface(p)-.14
			land._tree(shrubs,p,rng.randf_range(.85,2.45),[0,1,2][(i+j)%3],false)
	# Add an agricultural cluster beyond the side wall without touching
	# any other building or the race lane.
	if site[2]==3:
		if i==10:
			for j in range(8):
				var p=root+Vector3(-9-j*2.7,0,(-1 if j%2 else 1)*(5+j%3*3))
				if abs(R.lateral(p))<13 or land.garden.near_water(p) or reserved(p,9): continue
				p.y=land.surface(p)
				_hay_roll(p,x.rotated(UP,.17*j),.84+.07*(j%3))
		for j in range(7):
			var p=root-z*rng.randf_range(9,26)+x*rng.randf_range(-15,15)
			if abs(R.lateral(p))<12 or land.garden.near_water(p) or reserved(p,8): continue
			p.y=land.surface(p)
			_hay_roll(p,x.rotated(UP,rng.randf_range(-.35,.35)),rng.randf_range(.64,.94))
	else:
		var p=root+x*(spec[0]+1.45)-z*.6
		if abs(R.lateral(p))>10 and not land.garden.near_water(p):
			p.y=land.surface(p)
			for j in range(3):
				trim.box(p+UP*(.12+j*.24),Vector3(.63,.116,.40),Color("93613c").darkened(j*.06))
			trim.box(p+UP*.88,Vector3(.71,.07,.48),Color("55443a"))

	# Small kitchen gardens and front-side gravel/stone borders visible
	# from the road, with central original access path left open.
	if site[2] in [0,1,2,4,5]:
		for side in [-1,1]:
			var plot=root+x*side*(spec[0]*.62)+z*(spec[1]+3.7)
			if abs(R.lateral(plot))<11 or land.garden.near_water(plot): continue
			for row in range(3):
				var q=plot+x*(row-1)*1.02
				for col in range(3):
					var pt=q+z*(col-1)*.75
					pt.y=land.surface(pt)
					trim.box(pt+UP*.06,Vector3(.48,.12,.33),Color("736049").darkened(.045*row))
					var plant=pt+UP*.13
					land._tree(shrubs,plant,.45+.19*rng.randf(),2 if (i+col)%3 else 1,false)
			for j in range(4):
				var pt=plot+x*(j-1.5)*.85+z*1.25
				pt.y=land.surface(pt)
				land.garden._stone(trim,pt,.36,.21)

func _hay_roll(p,axis,r):
	var tangent=axis.cross(UP).normalized()
	var half=r*.75
	var c=p+UP*(r-.05)
	for i in range(12):
		var a=TAU*i/12.0
		var b=TAU*(i+1)/12.0
		var u=(UP*cos(a)+tangent*sin(a))*r
		var v=(UP*cos(b)+tangent*sin(b))*r
		var tone=Color("d4b56c").darkened(.075*(i%3))
		trim.quad(c+u-axis*half,c+u+axis*half,c+v+axis*half,c+v-axis*half,tone)
		for side in [-1,1]:
			trim.panel(c+axis*half*side,c+u+axis*half*side,c+v+axis*half*side,c+v+axis*half*side,tone.darkened(.1))

func build(world,staged=false):
	var groups={}
	var slice_ms=OS.get_ticks_msec()
	for i in range(sites.size()):
		if staged and OS.get_ticks_msec()-slice_ms>=30:
			yield(land.get_tree(),"idle_frame")
			slice_ms=OS.get_ticks_msec()
		var s=sites[i]
		var idx=ADDRESSES[i][0]/64
		if not groups.has(idx): groups[idx]=[B.new(),B.new(),B.new(),B.new(),B.new()]
		var lane=groups[idx][3]
		vtx=groups[idx][0]
		trim=groups[idx][1]
		glass=groups[idx][2]
		_house(s)
		if not s[2] in [3,6]: _garden(s,groups[idx][4])
		var yard_seed=land.rng.state
		_yard_detail(s,i,groups[idx][4])
		land.rng.state=yard_seed
		# Entry path to front gate. No path crosses the guardrail.
		var front=footprint[i]-s[1]*2.72
		_walk(lane,front,front+s[1]*1.91,footprint[i]+s[1]*1.03,1.04)
	for pair in TRAILS:
		var a=pair[0]
		var b=pair[1]
		var lane=groups[ADDRESSES[a][0]/64][3]
		var start=footprint[a]+sites[a][1]*.8
		var end=footprint[b]+sites[b][1]*.8
		var toward=UP.cross(sites[a][1])
		var across=toward*sign((end-start).dot(toward))
		var elbow=start+across*(SHAPES[sites[a][2]][0]+5.0)
		var mid=elbow-sites[a][1]*4.0
		_walk(lane,start,elbow+sites[a][1]*1.5,mid,.91)
		_walk(lane,mid,elbow.linear_interpolate(end,.51)-sites[a][1]*3.0,end,.86)
	for idx in groups:
		if staged and OS.get_ticks_msec()-slice_ms>=30:
			yield(land.get_tree(),"idle_frame")
			slice_ms=OS.get_ticks_msec()
		var chunk=land.chunks[idx]
		var group=groups[idx]
		world.casters.append(group[0].emit(chunk[1],paint))
		group[1].emit(chunk[2],world.winter_materials[world.flat])
		group[2].emit(chunk[1],world.bulbs)
		group[3].emit(chunk[3],land.field)
		group[4].emit(chunk[2],world.fir)
