extends Spatial
const Quality=preload("res://quality_policy.gd")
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
var garden=preload("res://vale_garden.gd").new()
var village=preload("res://vale_village.gd").new()
var herd=preload("res://vale_herd.gd").new()
var fixtures=[]
var chunks=[]
var gates=[]
var rng=RandomNumberGenerator.new()
var lights
var previous=Vector3(999,999,999)
var preset=-1
var focus=-2
var shore=[]
var heights={}
var dyes={}
var normals={}
var creek
var stream
var field=ShaderMaterial.new()

func build(world,staged=false,observer=null,lo=.22,hi=.48):
	rng.seed=718
	lights=world.bulbs
	creek=R.pts[BRIDGE]
	stream=R.normal(BRIDGE*TAU/R.N)
	field.shader=preload("res://winter.shader")
	field.set_shader_param("textured",true)
	field.set_shader_param("meadow",true)
	field.set_shader_param("base_tex",preload("res://art/aerial_grass_rock-Diffuse.jpg"))
	garden.prepare(self,world)
	village.prepare(self,world)
	var work=_terrain(world,staged,observer,lo,lerp(lo,hi,.65))
	if work is GDScriptFunctionState: yield(work,"completed")
	village.align_footings()
	for i in range(32):
		if staged:
			if observer: observer.stage("SIRKUIT VERDANT VALE %02d/32"%(i+1),lerp(lo,hi,.65+.33*float(i)/32.0))
			yield(Quality.staged_frame(get_tree(),observer),"completed")
		var sector_work=_sector(i*64,world,staged,observer)
		if sector_work is GDScriptFunctionState: yield(sector_work,"completed")
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	_bridge(world)
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	var creek_work=garden.build_creek(world,staged)
	if creek_work is GDScriptFunctionState: yield(creek_work,"completed")
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	var village_work=village.build(world,staged)
	if village_work is GDScriptFunctionState: yield(village_work,"completed")
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	herd.build(self)
	heights.clear()
	dyes.clear()
	normals.clear()
	garden.land=null
	village.land=null

func update_lod(eye,tier):
	herd.tick(eye,tier)
	if tier==preset and previous.distance_squared_to(eye)<4: return
	previous=eye
	if tier!=preset: garden.meadow.set_shader_param("extent",66.0+tier*17.0)
	preset=tier
	var t=clamp((eye-creek).dot(stream),-228.0,182.0)
	var reach=eye.distance_squared_to(creek+stream*t)
	for prop in shore:
		var r=prop[1]+tier*prop[2]+(14 if prop[0].visible else 0)
		prop[0].visible=reach<r*r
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
func _terrain(world,staged=false,observer=null,lo=.22,hi=.38):
	var distances={}
	for i in range(0,R.N,5):
		if staged and i%40==0: yield(Quality.staged_frame(get_tree(),observer),"completed")
		var p=R.pts[i]
		var a=int(round(p.x/16))
		var b=int(round(p.z/16))
		for x in range(a-9,a+10):
			for z in range(b-9,b+10):
				var key=x*256+z
				var d=Vector2(x*16-p.x,z*16-p.z).length_squared()
				distances[key]=min(d,distances.get(key,1e6))
	for x in range(-84,85):
		if staged and x%6==0:
			if observer: observer.stage("MENYIAPKAN KONTUR LEMBAH",lerp(lo,hi,.25+.33*float(x+84)/168))
			yield(Quality.staged_frame(get_tree(),observer),"completed")
		for z in range(-66,67):
			var key=x*256+z
			var d=sqrt(distances.get(key,1e6))
			var y=R.relief(16*x,16*z)-1.62
			y+=smoothstep(20,145,d)*(19+14*sin(x*.26+z*.1)+7*sin(.17*z-.31*x)+3*sin(x*.71+z*.63))
			var delta=Vector3(x*16,0,z*16)-creek
			if abs(delta.x)<322 and abs(delta.z)<330: y=garden.carve(delta,y)
			heights[key]=village.plinth(Vector3(x*16,y,z*16),d)
			# Shared corner colours soften the pasture boundaries. Keep the
			# forest floor dark and desaturate the near shoulder.
			var crop=sin(.41*x+.07*z)*cos(.58*z)+sin(.31*z-.19*x)
			var wheat=smoothstep(.93,1.29,crop)
			var canopy=(1-smoothstep(-.05,.67,crop))*smoothstep(27,56,d)
			var dye=Color("96ae50").linear_interpolate(Color("dac478"),wheat)
			dye=dye.linear_interpolate(Color("405b36"),canopy)
			dyes[key]=dye.darkened(.08-.07*sin(x*.49+z*.42))
	# Use one continuous normal per lattice point so connected pastures
	# and the spring catchment shade alike on both sides of a sector cut.
	for k in heights:
		var h=heights[k]
		normals[k]=Vector3(heights.get(k-256,h)-heights.get(k+256,h),32,heights.get(k-1,h)-heights.get(k+1,h)).normalized()
	for sx in range(-84,84,12):
		if staged:
			if observer: observer.stage("MENYIAPKAN MEDAN DAN VEGETASI",lerp(lo,hi,.58+.4*float(sx+84)/168))
			yield(Quality.staged_frame(get_tree(),observer),"completed")
		for sz in range(-66,66,12):
			var land=B.new()
			var grove=B.new()
			for a in range(sx,sx+12):
				for b in range(sz,sz+12):
					var p=_point(a,b)
					var t=_point(a+1,b+1)
					var key=a*256+b
					var d=distances.get(key,1e6)
					var crop=sin(.41*a+.07*b)*cos(.58*b)+sin(.31*b-.19*a)
					var forest=crop<.28 and d>1600
					var uv=Vector2(a,b)*.86
					for delta in [0,256,257,0,257,1]:
						var du=Vector2(delta/256,delta%256)
						land.vertex(_point(a+int(du.x),b+int(du.y)),uv+du*.86,dyes[key+delta],normals[key+delta])
					if not forest or d>180000 or garden.near_water(p) or village.reserved(p,26): continue
					var base=p.linear_interpolate(t,rng.randf())-UP*.9
					_tree(grove,base,rng.randf_range(9,22),1 if a%3 else 0,false)
			land.emit(self,field)
			grove.emit(self,world.fir)

# Barycentric height on the two triangles of the actual terrain cell. The
# procedural scattering pass uses it only until the last mesh is committed.
func surface(p):
	return sample_grid(p,heights)

func sample_grid(p,lattice):
	var x=int(floor(p.x/16))
	var z=int(floor(p.z/16))
	var u=p.x/16-x
	var v=p.z/16-z
	var index=x*256+z
	var a=lattice[index]
	var c=lattice[index+257]
	if u>v: return a*(1.0-u)+lattice[index+256]*(u-v)+c*v
	return a*(1.0-v)+lattice[index+1]*(v-u)+c*u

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
	if near or h<4.6:
		# Fold a second section through the crown, so the silhouette stays
		# full when seen from the high bridge or an aerial Studio camera.
		var u=Vector3(cos(spin),0,sin(spin))*w*(.44 if h>5 else .59)
		var v=u.cross(UP)
		var top=p+UP*h*.61
		var down=UP*h*.12
		b.quad(top-u-v-down,top+u-v,top+u+v-down,top-u+v,color,Vector2(.25*kind+.023,.17),Vector2(.25*kind+.227,.65))
	if not near or h<8: return
	# Lower lateral crowns occupy different planes to the principal stem.
	for j in range(3):
		var dir=Vector3(cos(spin+2.1*j),0,sin(spin+2.1*j))
		var top=p+UP*h*(.73+.07*j)+dir*w*.43
		var x=dir.cross(UP)*w*.69
		var down=dir*w*.18-UP*h*.39
		b.quad(top-x,top+x,top+x+down,top-x+down,color,Vector2(.25*kind+.005,.13),Vector2(.25*kind+.245,.75))

func _sector(start,world,staged=false,observer=null):
	var tar=B.new()
	var verge=B.new()
	var rail=B.new()
	var blades=B.new()
	var straw=B.new()
	var trees=B.new()
	var under=B.new()
	var lamps=B.new()
	var close=Spatial.new()
	var edge=Spatial.new()
	var detail=Spatial.new()
	add_child(close)
	close.add_child(edge)
	edge.add_child(detail)
	var slice_ms=OS.get_ticks_msec()
	for i in range(start,start+64):
		if staged and OS.get_ticks_msec()-slice_ms>=30:
			yield(Quality.staged_frame(get_tree(),observer),"completed")
			slice_ms=OS.get_ticks_msec()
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
			if i%128==0: continue
			garden.fringe(i,side,blades,trees,under,straw)
			garden.pasture(i,side,blades,trees,straw)
			garden.field_detail(i,side,blades,under,straw)
			if village.near_lane(i,side): continue
			var bend=(R.axes[(i+8)%R.N]-R.axes[i]).dot(Vector3(x.z,0,-x.x))
			if i%5==0 and bend>.20: _arrow(rail,c,x,side)
			var chance=rng.randf()
			if chance<.06+.52*shade and (i<60 or i>100):
				var depth=rng.randf_range(9.6,14.7)
				var base=c+x*depth
				# Leave the rocky meadow across from the first hamlet open.
				if side>0 and i>=17 and i<=45: base+=x*35
				base.y=surface(base)-.34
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
	var sod=straw.emit(detail,world.fir)
	if sod: sod.set_surface_material(0,garden.meadow)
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

func _bridge(world):
	var masonry=B.new()
	var across=stream.cross(UP)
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
			# The return spans from the parapet towards the deck centre.
			# A level creek-height top can cut through the sloping ribbon.
			var inner=a-offset
			var outer=a
			inner.y=min(inner.y,R.floor_at(inner)-.36)
			outer.y=min(outer.y,R.floor_at(outer)-.36)
			masonry.quad(outer,inner,inner-UP*5.7,outer-UP*5.7,Color("655a4f"))
	masonry.emit(self,world.winter_materials[world.flat])
