extends Spatial
# Vale's ribbon, field boundaries, orchards and hamlets share a distance index.
# One immutable set of meshes, grouped by material and by 170 m sector.
const R=preload("res://vale_route.tres")
const B=preload("res://batch.gd")
const UP=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const INK=Color("172e37")
const IVORY=Color("fff4ce")
const OAK=Color("865135")
const SEA=Color("31e1be")
const BRIDGE=256
const FARMS=[23,98,288,481,554,938,1145,1349,1573,1744,2011]
var fixtures=[]
var chunks=[]
var gates=[]
var rng=RandomNumberGenerator.new()
var lights
var previous=Vector3(999,999,999)
var preset=-1
var focus=-2
var heights={}
var creek
var stream
var field=ShaderMaterial.new()

func build(world):
	rng.seed=718
	lights=world.bulbs
	creek=R.pts[BRIDGE]
	stream=R.normal(BRIDGE*TAU/R.N)
	field.shader=preload("res://winter.shader")
	field.set_shader_param("textured",true)
	field.set_shader_param("meadow",true)
	field.set_shader_param("base_tex",preload("res://art/aerial_grass_rock-Diffuse.jpg"))
	_terrain(world)
	for i in range(32): _sector(i*64,world)
	_bridge(world)
	heights.clear()

func update_lod(eye,tier):
	if tier==preset and previous.distance_squared_to(eye)<4: return
	previous=eye
	preset=tier
	for chunk in chunks:
		var d=eye.distance_squared_to(chunk[0])
		for i in range(1,4):
			var node=chunk[i]
			var limit=[0,213,148,117][i]+[0,37,35,19][i]*tier
			node.visible=d<pow(limit+(12 if node.visible else 0),2)

func select(next):
	if next==focus: return
	focus=next
	for i in range(gates.size()):
		gates[i].mesh.surface_get_material(0).albedo_color=SEA if i==next else Color("ec9255")
		gates[i].visible=next>=0 or i==0

# A low-resolution distance field keeps the rolling relief safely below the
# ribbon near racing lines and lifts distant wooded ridges above the horizon.
func _terrain(world):
	var distances={}
	var dyes={}
	for i in range(0,R.N,5):
		var p=R.pts[i]
		var a=int(round(p.x/16))
		var b=int(round(p.z/16))
		for x in range(a-9,a+10):
			for z in range(b-9,b+10):
				var key=x*256+z
				var d=Vector2(x*16-p.x,z*16-p.z).length_squared()
				distances[key]=min(d,distances.get(key,1e6))
	for x in range(-84,85):
		for z in range(-66,67):
			var key=x*256+z
			var d=sqrt(distances.get(key,1e6))
			var y=R.relief(16*x,16*z)-1.62
			y+=smoothstep(20,145,d)*(19+14*sin(x*.26+z*.1)+7*sin(.17*z-.31*x)+3*sin(x*.71+z*.63))
			var delta=Vector3(x*16,0,z*16)-creek
			var cut=(1-smoothstep(14,43,abs(delta.dot(stream.cross(UP)))))*(1-smoothstep(64,100,abs(delta.dot(stream))))
			heights[key]=lerp(y,creek.y-5,cut)
			# Shared corner colours soften the pasture boundaries. Keep the
			# forest floor dark and desaturate the near shoulder.
			var crop=sin(.41*x+.07*z)*cos(.58*z)+sin(.31*z-.19*x)
			var wheat=smoothstep(.93,1.29,crop)
			var canopy=(1-smoothstep(-.05,.67,crop))*smoothstep(27,56,d)
			var dye=Color("96ae50").linear_interpolate(Color("dac478"),wheat)
			dye=dye.linear_interpolate(Color("405b36"),canopy)
			dyes[key]=dye.darkened(.08-.07*sin(x*.49+z*.42))
	for sx in range(-84,84,12):
		for sz in range(-66,66,12):
			var land=B.new()
			var grove=B.new()
			for a in range(sx,sx+12):
				for b in range(sz,sz+12):
					var p=_point(a,b)
					var q=_point(a+1,b)
					var s=_point(a,b+1)
					var t=_point(a+1,b+1)
					var key=a*256+b
					var d=distances.get(key,1e6)
					var crop=sin(.41*a+.07*b)*cos(.58*b)+sin(.31*b-.19*a)
					var forest=crop<.28 and d>1600
					var uv=Vector2(a,b)*.86
					var normal=(s-p).cross(q-p).normalized()
					for delta in [0,256,257,0,257,1]:
						var du=Vector2(delta/256,delta%256)
						land.vertex(_point(a+int(du.x),b+int(du.y)),uv+du*.86,dyes[key+delta],normal)
					if not forest or d>180000 or (p-creek).length_squared()<12000: continue
					var base=p.linear_interpolate(t,rng.randf())-UP*.9
					_tree(grove,base,rng.randf_range(9,22),1 if a%3 else 0,false)
			land.emit(self,field)
			grove.emit(self,world.fir)

func _point(x,z):
	return Vector3(x*16,heights[x*256+z],z*16)

func _tree(b,p,h,kind,near):
	var spin=rng.randf_range(0,PI)
	var w=h*rng.randf_range(.31,.51)
	var color=[Color("c4db9b"),Color("f2ed95"),Color("9ac8a1"),Color("f1f5b4")][kind].darkened(rng.randf()*.24)
	for j in range(3 if near else 2):
		var a=spin+j*(1.047 if near else 1.57)
		var x=Vector3(cos(a),0,sin(a))*w
		b.quad(p-x+UP*h,p+x+UP*h,p+x,p-x,color,Vector2(.25*kind+.003,0),Vector2(.25*kind+.247,1))
	if not near or h<8: return
	# Lower lateral crowns occupy different planes to the principal stem.
	for j in range(3):
		var dir=Vector3(cos(spin+2.1*j),0,sin(spin+2.1*j))
		var top=p+UP*h*(.73+.07*j)+dir*w*.43
		var x=dir.cross(UP)*w*.69
		var down=dir*w*.18-UP*h*.39
		b.quad(top-x,top+x,top+x+down,top-x+down,color,Vector2(.25*kind+.005,.13),Vector2(.25*kind+.245,.75))

func _sector(start,world):
	var tar=B.new()
	var verge=B.new()
	var rail=B.new()
	var blades=B.new()
	var trees=B.new()
	var under=B.new()
	var lamps=B.new()
	var close=Spatial.new()
	var edge=Spatial.new()
	var detail=Spatial.new()
	add_child(close)
	close.add_child(edge)
	edge.add_child(detail)
	for i in range(start,start+64):
		var j=(i+1)%R.N
		var c=R.pts[i]
		var d=R.pts[j]
		var shade=.5+.5*sin(i*.037+1.1*sin(i*.025))
		var bridge=i>=BRIDGE-7 and i<BRIDGE+7
		if i%128==0: _gate(i,rail,lamps,close)
		for side in [-1,1]:
			var x=R.axes[i]*side
			var y=R.axes[j]*side
			var a=c+x*5.22
			var b=d+y*5.22
			# Repeat every 512 stations. This keeps half-precision UVs below
			# 100 and both the asphalt (86 tiles) and grit (195) continuous.
			var step_uv=100.0/512
			var v=(i%512)*step_uv
			tar.quad(c,a,b,d,Color(float(side<0),shade,1),Vector2(0,v),Vector2(1,v+step_uv))
			var u=c+x*7.4-UP*.13
			var w=d+y*7.4-UP*.13
			verge.quad(a,u,w,b,Color("ada676"),Vector2(0,v),Vector2(.38,v+step_uv))
			var foot=c+x*5.69
			var end=d+y*5.69
			if bridge:
				rail.quad(foot-UP*.48,end-UP*.48,end+UP*.73,foot+UP*.73,Color("91897c"))
				rail.quad(foot+UP*.74,end+UP*.74,end+UP*.74+y*.48,foot+UP*.74+x*.48,IVORY)
				rail.quad(foot+UP*.74+x*.48,end+UP*.74+y*.48,end-UP*1.1+y*.48,foot-UP*1.1+x*.48,Color("736755"))
				continue
			var e=c+x*16
			var f=d+y*16
			e.y=R.relief(e.x,e.z)-2.36
			f.y=R.relief(f.x,f.z)-2.36
			if abs(i-BRIDGE)<17:
				e.y=min(e.y,creek.y-5.5)
				f.y=min(f.y,creek.y-5.5)
			verge.quad(u,e,f,w,Color("829443"),Vector2(0,v),Vector2(.91,v+step_uv))
			var fence=shade<.43 or i<50
			var wood=OAK if fence else Color("81919b")
			var top=foot+UP*.71
			var next=end+UP*.71
			rail.quad(top,next,next-UP*.17,top-UP*.17,wood)
			rail.quad(top,next,next+y*.13,top+x*.13,Color("c5996f") if fence else Color("cad1d4"))
			rail.quad(top-UP*.28,next-UP*.28,next-UP*.39,top-UP*.39,wood.darkened(.22))
			if i%2==0:
				var z=Vector3(x.z,0,-x.x)*.10
				var height=UP*(.94 if fence else .79)
				foot-=UP*.12
				rail.quad(foot-z+x*.11,foot+z+x*.11,foot+z+x*.11+height,foot-z+x*.11+height,wood.darkened(.38))
				rail.quad(foot+x*.03,foot+x*.22,foot+x*.22+height,foot+x*.03+height,wood)
				if i%8==0:
					rail.quad(top-x*.02,top+x*.2,top+x*.2+UP*.16,top-x*.02+UP*.16,Color("ffbb48"))
			if abs(i-BRIDGE)<21: continue
			var near_house=false
			for k in FARMS:
				if abs(i-k)<7: near_house=true
				if k==i and side==(-1 if k%2 else 1): _cottage(i,side,rail,lamps)
			if i%128==0 or near_house: continue
			var bend=(R.axes[(i+8)%R.N]-R.axes[i]).dot(Vector3(x.z,0,-x.x))
			if i%5==0 and bend>.20: _arrow(rail,c,x,side)
			var chance=rng.randf()
			if chance<.06+.52*shade and (i<60 or i>100):
				var depth=rng.randf_range(9.6,14.7)
				var base=c+x*depth
				base.y=R.relief(base.x,base.z)-2.1
				_tree(trees,base,rng.randf_range(10,20),[1,1,2,0][i%4],true)
				var trunk=UP*6
				for k in range(3):
					var arm=Vector3(cos(k*PI/3),0,sin(k*PI/3))*.27
					blades.quad(base-arm,base+arm,base+arm*.49+trunk,base-arm*.49+trunk,Color("544335"))
			if rng.randf()<.35: _tree(under,u+x*.53-UP*.66,rng.randf_range(1.6,3.6),1 if i%3 else 2,false)
			for k in range(2):
				var root=u.linear_interpolate(w,rng.randf())-x*rng.randf_range(.1,1.15)-UP*.06
				var color=Color("b5b659") if k else Color("75923f")
				for j2 in range(3):
					var tip=root+UP*rng.randf_range(.28,.67)+Z*(j2-1)*.36
					blades.panel(root-X*.19,root+X*.19,tip,tip,color)
					if k==1 and i%4==0:
						var axis=x*.073
						blades.quad(tip-axis,tip+axis,tip+axis-UP*.11,tip-axis-UP*.11,Color("fff5ba") if i%8 else Color("ec7c85"))
	tar.emit(self,world.asphalt)
	verge.emit(self,field)
	rail.emit(close,world.winter_materials[world.flat])
	lamps.emit(close,lights)
	var grove=trees.emit(close,world.fir)
	if grove: world.casters.append(grove)
	under.emit(edge,world.fir)
	blades.emit(detail,world.winter_materials[world.flat])
	chunks.append([R.pts[start+32],close,edge,detail])

func _arrow(b,p,x,s):
	var center=p+x*6.32+UP*1.64
	var dir=-x
	b.box(center-UP*.87,Vector3(.058,.98,.058),INK)
	b.quad(center-x*.67-UP*.55,center+x*.67-UP*.55,center+x*.67+UP*.55,center-x*.67+UP*.55,Color("ffbc28"))
	var q=center-Vector3(x.z,0,-x.x)*s*.026
	for k in [-1,1]:
		b.quad(q-dir*.14,q+dir*.46,q+UP*.49*k-dir*.11,q+UP*.49*k-dir*.64,INK)

func _gate(i,b,lamps,group):
	var p=R.pts[i]
	var x=R.normal(i*TAU/R.N)
	var z=Vector3(-x.z,0,x.x)
	var glyph=B.new()
	for s in [-1,1]:
		var a=p+x*6.15*s
		b.box(a+UP*2.4,Vector3(.14,2.94,.14),INK)
		var top=a+UP*5.08
		var reach=x*s*1.52
		b.quad(top,top-reach,top-reach+UP*.15,top+UP*.15,INK)
		lamps.box(top-reach,Vector3(.25,.083,.25),IVORY)
		fixtures.append([top-reach,p+x*2.3*s,14.0,Color("ffe6ad"),1.2])
		for j in range(4):
			var q=a+UP*(1.1+j*.63)+z*.23
			glyph.quad(q-x*.18,q+x*.18,q+x*.18+UP*.43,q-x*.18+UP*.43,Color.white)
		if i>0:
			var center=top-UP*1.1+z*.26
			b.quad(center-x*.88-UP*.67,center+x*.88-UP*.67,center+x*.88+UP*.67,center-x*.88+UP*.67,INK)
			for digit in range(2):
				var num=int(i/128)
				var bits=[63,6,91,79,102,109,125,7,127,111][num/10 if digit==0 else num%10]
				for k in range(7):
					if not (bits & (1<<k)): continue
					var y=center+z*.032+x*((digit-.5)*.67+[0,.22,.22,0,-.22,-.22,0][k])+UP*[.44,.22,-.22,-.44,-.22,.22,0][k]
					var dx=x*(.22 if k%3==0 else .045)
					var dy=UP*(.042 if k%3==0 else .22)
					b.quad(y-dx-dy,y+dx-dy,y+dx+dy,y-dx+dy,IVORY)
	if i==0:
		var a=p+UP*4.78
		b.quad(a-x*6.4,a+x*6.4,a+x*6.4+UP*1.43,a-x*6.4+UP*1.43,INK)
		b.quad(a-x*6.4,a+x*6.4,a+x*6.4-UP*.13,a-x*6.4-UP*.13,SEA)
		for j in range(30):
			for k in range(2):
				var q=p+R.axes[i]*((j-15)*.32)+UP*.038+z*k*.32
				var step=R.axes[i]*.32
				b.quad(q,q+step,q+step+z*.32,q+z*.32,INK if (j+k)%2 else IVORY)
				if j<7 or j>=23:
					q=a+x*((j-15)*.42)+UP*(.28+k*.42)+z*.03
					b.quad(q,q+x*.42,q+x*.42+UP*.42,q+UP*.42,SEA if (j+k)%2 else IVORY)
		var label=B.new()
		var letters=preload("res://markers.gd").new()
		for k in range(6): letters._letter(label,X*((k-2.5)*.72),"CARZON"[k])
		letters.free()
		var node=label.emit(group,lights)
		node.transform=Transform(Basis(x,UP,z).scaled(Vector3.ONE*1.52),a+UP*.72+z*.08)
	gates.append(glyph.emit(group,B.flat()))

# Road-facing plaster, shutters, tiled gable ends and glazed porch.
func _cottage(i,s,b,lamps):
	var z=-R.normal(i*TAU/R.N)*s
	var x=UP.cross(z)
	var p=R.pts[i]-z*18
	p.y=R.relief(p.x,p.z)-1.2
	var w=4.9+float(i%3)
	var h=3.9 if i%3 else 6.7
	var plaster=[Color("fac68a"),Color("efdabe"),Color("e9a489")][i%3]
	var tile=Color("a24c35") if i%2 else Color("485464")
	var shutter=Color("286557") if i%2 else Color("755443")
	for side in [-1,1]:
		var q=p+z*3.8*side
		var e=q+UP*h
		b.quad(q-x*w-UP*2,q+x*w-UP*2,e+x*w,e-x*w,plaster)
		var corner=p+x*w*side
		b.quad(corner-z*3.8-UP*2,corner+z*3.8-UP*2,corner+z*3.8+UP*h,corner-z*3.8+UP*h,plaster.darkened(.25))
		for k in [-1,1]:
			var sill=corner+z*k*1.64+x*side*.048+UP*1.77
			b.quad(sill-z*.87-UP*.89,sill+z*.87-UP*.89,sill+z*.87+UP*.89,sill-z*.87+UP*.89,shutter)
			sill+=x*side*.027
			lamps.quad(sill-z*.53-UP*.77,sill+z*.53-UP*.77,sill+z*.53+UP*.77,sill-z*.53+UP*.77,IVORY)
			sill+=x*side*.035
			b.quad(sill-z*.06-UP*.83,sill+z*.06-UP*.83,sill+z*.06+UP*.83,sill-z*.06+UP*.83,OAK)
			b.quad(sill-z*.68-UP*.049,sill+z*.68-UP*.049,sill+z*.68+UP*.049,sill-z*.68+UP*.049,OAK)
			b.box(corner+z*k*3.74+UP*(h*.5-.44),Vector3(.17,h*.5+.44,.17),IVORY.darkened(.14))
		var g=corner+UP*h
		var ridge=p+UP*(h+2.2)
		b.panel(e-x*w,e+x*w,ridge+z*3.8*side,ridge+z*3.8*side,plaster.darkened(.15))
		var shutter_pos=e+UP*.78+z*.032*side
		b.quad(shutter_pos-x*.48-UP*.38,shutter_pos+x*.48-UP*.38,shutter_pos+x*.48+UP*.38,shutter_pos-x*.48+UP*.38,shutter)
		for k in range(5):
			var slat=shutter_pos+UP*(k-2)*.14+z*.032*side
			b.quad(slat-x*.43,slat+x*.43,slat+x*.43+UP*.041,slat-x*.43+UP*.041,INK)
		var lip=g+x*side*.58-UP*.19
		for end in [-1,1]:
			var a=lip+z*(4.42*end)
			var r=ridge+z*(4.42*end)
			b.quad(a,r,r-UP*.21,a-UP*.21,IVORY.darkened(.11))
		b.quad(lip-z*4.42,lip+z*4.42,lip+z*4.42-UP*.22,lip-z*4.42-UP*.22,OAK)
		b.quad(lip-z*4.42,lip+z*4.42,ridge+z*4.42,ridge-z*4.42,tile.darkened(.13-.13*side))
		for k in range(10):
			var row=lip.linear_interpolate(ridge,k*.1)
			var eave=row.linear_interpolate(ridge,.055/(10-k))
			b.quad(row-z*4.42+UP*.033,row+z*4.42+UP*.033,eave+z*4.42+UP*.033,eave-z*4.42+UP*.033,tile.darkened(.29))
		for j in range(1 if h<6 else 2):
			for k in [-2,-1,1,2]:
				var m=q+x*k*w*.382+UP*(1.83+2.7*j)+z*.038*side
				b.quad(m-x*.93-UP*.74,m+x*.93-UP*.74,m+x*.93+UP*.74,m-x*.93+UP*.74,shutter)
				m+=z*.027*side
				lamps.quad(m-x*.51-UP*.65,m+x*.51-UP*.65,m+x*.51+UP*.65,m-x*.51+UP*.65,IVORY)
				m+=z*.025*side
				b.quad(m-x*.045-UP*.69,m+x*.045-UP*.69,m+x*.045+UP*.69,m-x*.045+UP*.69,OAK)
				b.quad(m-x*.52-UP*.052,m+x*.52-UP*.052,m+x*.52+UP*.052,m-x*.52+UP*.052,OAK)
		var door=q+z*.065*side
		var porch=q+UP*3.23
		var edge=porch+z*2.03*side-UP*.52
		b.quad(porch-x*2,porch+x*2,edge+x*2,edge-x*2,tile)
		b.quad(edge-x*2,edge+x*2,edge+x*2-UP*.21,edge-x*2-UP*.21,IVORY)
		b.quad(door-x*.94-UP*.46,door+x*.94-UP*.46,door+x*.94+UP*2.62,door-x*.94+UP*2.62,INK.darkened(.31))
		door+=z*side*.07
		b.quad(door-x*.64-UP*.41,door+x*.64-UP*.41,door+x*.64+UP*2.39,door-x*.64+UP*2.39,OAK)
		b.box(door+x*.41+UP*1.37,Vector3(.096,.056,.096),IVORY)
		for k in [-1,1]:
			b.box(edge+x*k*1.66-UP*2.23,Vector3(.088,2.25,.088),OAK)
		fixtures.append([edge,edge-UP*2.59,8.6,Color("ffad62"),.81])
	b.box(p+x*2+UP*(h+1.27),Vector3(.43,1.75,.47),Color("94513c"))
	b.box(p+x*2+UP*(h+3.0),Vector3(.51,.14,.56),INK)
	for k in range(10):
		var q=p+z*6.4+x*w*(k-4.5)*.19
		b.box(q,Vector3(.065,1.39,.065),IVORY.darkened(.22))
		if k in [0,5]: continue
		var end=q-x*w*.19
		for height in [.58,1.13]:
			b.quad(q+UP*height,end+UP*height,end+UP*(height+.1),q+UP*(height+.1),IVORY)

func _bridge(world):
	var masonry=B.new()
	var water=B.new()
	var trees=B.new()
	var across=stream.cross(UP)
	# Creek winds across the low meadow beneath the stone viaduct.
	for j in range(-23,23):
		var a=creek+stream*(j*4)+across*sin(j*.34)*3-UP*3.49
		var b=creek+stream*((j+1)*4)+across*sin((j+1)*.34)*3-UP*3.49
		water.quad(a-across*9,a+across*9,b+across*9,b-across*9,Color.white)
		for s in [-1,1]:
			var bank=across*s
			var lip=a+bank*7-UP*.68
			var next=b+bank*7-UP*.68
			var high=lip+UP*1.93+bank*3
			var far=next+UP*1.93+bank*3
			masonry.quad(lip,next,far,high,Color("6e7658"))
			masonry.quad(high,far,far+bank*11-UP*3.5,high+bank*11-UP*3.5,Color("8c9c55"))
			if abs(j)>3 and j%3==0: _tree(trees,high-UP*.71,rng.randf_range(4.5,11.5),1,false)
			for k in range(4):
				var p=lip.linear_interpolate(high,k*.25)+stream*rng.randf_range(-1.5,1.5)
				masonry.box(p,Vector3(.43,.39,.61),Color("aca68a").darkened(rng.randf()*.37))
	for s in [-1,1]:
		var offset=stream*s*6.14
		for i in range(-9,9):
			var x=i*1.0
			var a=creek+offset+across*x
			var b=a+across
			var p=a-UP*(3.9-2.49*sqrt(1-pow(x/9.0,2)))
			var q=b-UP*(3.9-2.49*sqrt(1-pow((x+1)/9.0,2)))
			masonry.quad(a,b,q,p,Color("a99c81"))
			masonry.quad(p,q,q-offset,p-offset,Color("534e46"))
			masonry.quad(p+offset*.01,q+offset*.01,q+offset*.01+UP*.36,p+offset*.01+UP*.36,IVORY.darkened(.13*(i%2+1)))
		for side in [-1,1]:
			var a=creek+offset+across*9*side
			var b=a+across*side*10
			masonry.quad(a+UP*.15,b+UP*.15,b-UP*5.7,a-UP*5.7,Color("89775d"))
			masonry.quad(a,a-offset,a-offset-UP*5.7,a-UP*5.7,Color("655a4f"))
	masonry.emit(self,world.winter_materials[world.flat])
	water.emit(self,world.lake)
	trees.emit(self,world.fir)
