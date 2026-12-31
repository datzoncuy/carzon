extends Reference
# Offline-style batching at map creation. No per-prop nodes or physics bodies.
const B=preload("res://batch.gd")
const UP=Vector3.UP
var land
var rng=RandomNumberGenerator.new()
var meadow=ShaderMaterial.new()
var water=ShaderMaterial.new()
var cross_axis
var count=[0,0,0]
func prepare(v,world):
	land=v
	rng.seed=4056
	cross_axis=v.stream.cross(UP)
	water.shader=preload("res://vale_stream.shader")
	water.set_shader_param("ripples",preload("res://art/wave.png"))
	meadow.shader=preload("res://vale_meadow.shader")
	meadow.set_shader_param("blades",_rushes())
	for mat in [meadow,water]:
		mat.set_shader_param("tint",world.tint)
		world.panels.append(mat)

# A single original cutout texture shared by seed heads and clumps of fescue.
func _rushes():
	var pixels=Image.new()
	pixels.create(256,128,false,Image.FORMAT_RGBA8)
	pixels.fill(Color(1,1,1,0))
	pixels.lock()
	for i in range(137):
		var x=rng.randf_range(6,250)
		var height=int(rng.randf_range(40,118)*(1.0-.5*pow((x-128)*.008,4)))
		var lean=rng.randf_range(-20,20)
		var c=Color(.99,1,.91).darkened(rng.randf()*.31)
		for y in range(height):
			var t=y/float(height)
			var off=int(x+lean*t*t)
			if off<3 or off>252: continue
			var tip=i%13==1 and t>.76
			var ink=Color(1,.95,.78) if tip else c
			pixels.set_pixel(off,127-y,ink)
			if t<.93 or tip: pixels.set_pixel(off+1,127-y,ink)
			if t<.47 or tip: pixels.set_pixel(off-1,127-y,ink)
	pixels.unlock()
	pixels.generate_mipmaps()
	var tex=ImageTexture.new()
	tex.create_from_image(pixels,Texture.FLAG_FILTER|Texture.FLAG_MIPMAPS)
	return tex

func _stone(b,p,r,h):
	count[0]+=1
	var phase=rng.randf()*TAU
	var tone=Color("aaa799").linear_interpolate(Color("666967"),rng.randf())
	var k=rng.randf_range(.55,1.21)
	var wide=r>1.3
	var n=7 if wide else 5
	var outer=[]
	var inner=[]
	for i in range(n):
		var a=phase+TAU*i/n
		var v=Vector3(cos(a),0,sin(a)*k)*r*rng.randf_range(.83,1.19)
		outer.append(p+v-UP*h*.71)
		inner.append(p+v*rng.randf_range(.43,.78)+UP*h*rng.randf_range(.45,.92))
	for j in range(n):
		var u=(j+1)%n
		var shade=tone.darkened(.18+.38*abs(sin(phase+j*.52)))
		b.quad(outer[j],outer[u],inner[u],inner[j],shade)
		b.panel(inner[j],inner[u],p+UP*h,p+UP*h,tone.darkened(.18*rng.randf()))

func _tuft(b,p,scale,tall):
	count[1]+=1
	var shade=sin(p.x*.13+p.z*.37)+.45*cos(p.z*.29-p.x*.37)
	var c=Color("83a448").linear_interpolate(Color("cfb961"),smoothstep(.15,1.52,shade))
	c=c.darkened(rng.randf_range(.03,.22))
	var spin=rng.randf_range(.0,PI)
	for n in range(2 if tall else 1):
		var axis=Vector3(cos(spin),0,sin(spin))*scale*rng.randf_range(1.08,1.70)
		var tip=UP*scale*rng.randf_range(.56,.91)
		var a=p+axis
		var e=p-axis
		a.y=land.surface(a)-.13
		e.y=land.surface(e)-.13
		b.quad(a+tip,e+tip,e,a,c)
		spin+=PI*.52

func _cluster(b,p,big):
	count[2]+=1
	var kind=[1,2,0,1,3][rng.randi()%5]
	for j in range(rng.randi_range(3,6) if big else 2):
		var q=p+Vector3(rng.randf()-.5,0,rng.randf()-.5)*(13 if big else 3)
		q.y=land.surface(q)-.24
		land._tree(b,q,rng.randf_range(7,16) if big else rng.randf_range(2.2,4.1),kind if j else 1,false)

# Additional uneven drifts outside mowing line. Avoid dwellings, creek and gate pylons.
func fringe(i,side,b,trees,brush,straw):
	var c=land.R.pts[i]
	var x=land.R.axes[i]*side
	var z=Vector3(x.z,0,-x.x)
	var patch=.5+.27*sin(i*.036+side)+.23*cos(i*.073-side)
	var rural=land.village.near_lane(i,side)
	for j in range(4 if not rural else 2):
		var dist=rng.randf_range(6.85,9.3) if j==0 else rng.randf_range(11.4,36.7)
		if rural and j: break
		if dist>9 and patch<rng.randf()*.44: continue
		var p=c+x*dist+z*rng.randf_range(-1.12,1.12)
		if j==0:
			# Upper edge follows the actual banked gravel shoulder.
			p.y=c.y+x.y*7.4-.25-max(0.0,dist-7.4)*.22
			var axis=z*rng.randf_range(1.1,1.87)
			var tip=UP*rng.randf_range(.52,.88)
			straw.quad(p-axis+tip,p+axis+tip,p+axis,p-axis,Color("859f4c"))
		else: _tuft(straw,p,rng.randf_range(1,1.92),true)
	if rural: return
	if rng.randf()<.145+.16*patch:
		var p=c+x*rng.randf_range(15.6,39.5)
		_cluster(brush,p,false)
	if i%6==0 and .12+.52*patch>rng.randf():
		var p=c+x*rng.randf_range(31,79)
		if not land.village.reserved(p,19) and abs(land.R.lateral(p))>24 and not near_water(p): _cluster(trees,p,true)
	if rng.randf()<.067:
		var p=c+x*rng.randf_range(15.4,41.3)
		var r=rng.randf_range(.38,1.49) if i%9 else rng.randf_range(1.7,2.48)
		for k in range(1+rng.randi()%4):
			var q=p+z*k*1.47+x*rng.randf_range(-2,2)
			q.y=land.surface(q)
			_stone(b,q,r,r*rng.randf_range(.48,1.13))
			r*=.59

func _bend(t):
	var sweep=smoothstep(12.0,90.0,abs(t))
	return 2.16*sin(t*.081)+sweep*(14*sin(t*.041)+7*sin(t*.094))

func _stage(t):
	# A spring on the north slope, two falls, and a pool on the valley floor.
	return land.creek.y-3.49+.004*t+4.7*smoothstep(61.0,74.0,t)+15.8*smoothstep(82.0,92.0,t)+3.8*smoothstep(100.0,121.0,t)

func _width(t):
	var river=7.53+1.01*cos(t*.11)+1.68*sin(t*.24)
	var fall=1.0-.57*smoothstep(78.0,87.0,t)*(1.0-smoothstep(98.0,128.0,t))
	var pool=13.0*smoothstep(140.0,201.0,-t)+3.0*smoothstep(130.0,165.0,t)
	return (river*fall+pool)*smoothstep(0.0,28.0,min(182.0-t,t+228.0))

func near_water(p):
	var delta=p-land.creek
	var t=delta.dot(land.stream)
	return t>-260 and t<211 and abs(delta.dot(cross_axis)-_bend(t))<48

func carve(delta,height):
	var t=delta.dot(land.stream)
	if t< -290 or t>244: return height
	var width=abs(delta.dot(cross_axis)-_bend(t))
	if width>83: return height
	var bed=_stage(t-16)-2.43
	var bank=_stage(t)+1.35+7.0*smoothstep(65.0,103.0,t)
	var cut=(1.0-smoothstep(_width(t)+18.0,_width(t)+52.0,width))*smoothstep(.0,39.0,min(235.0-t,t+280.0))
	var channel=lerp(bed,max(bank,height),smoothstep(_width(t)+16.0,_width(t)+43.0,width))
	return lerp(height,channel,cut)

func _section(t,side,shape):
	var w=_width(t)
	var c=land.creek+land.stream*t+cross_axis*_bend(t)
	c.y=_stage(t)
	var out=cross_axis*side
	var lip=c+out*w
	var rise=smoothstep(24.0,70.0,abs(t))
	var low=lip+out*(.87+.33*sin(t*.68+side))+UP*(.40+.18*cos(t*.64))
	var high=lip+out*(4.53+1.4*sin(t*.29+side))+UP*(1.29+rise*(1.55+1.36*cos(t*.23+side)))
	var foot=lip+out*13.1
	foot.y=max(land.surface(foot)+1.1,high.y-.9+rise*3.0)
	var base=lip+out*25.8
	base.y=max(land.surface(base)+1,foot.y-.5)
	var rim=lip+out*40.0
	rim.y=land.surface(rim)-1.43
	var shoal=c+out*w*.66
	# Shared vertices for surfaces and shoreline, slight overlap under the water.
	var fall=smoothstep(.23,.66,abs(_stage(t+1.0)-_stage(t-1.0)))
	var surge=(1.0-smoothstep(0.0,7.0,abs(t-81.0)))*.8+(1.0-smoothstep(0.0,5.0,abs(t-62.0)))*.5
	var foam=clamp(fall+surge,.0,1.0)
	var brightness=.66+.34*smoothstep(3.8,9.0,abs(t))
	var a=[c,shoal,lip,lip+out*.8,low,high,foot,base,rim]
	var colors=[Color(foam,.0,brightness),Color(foam,.25,brightness),Color(max(foam,.39),.9,brightness),Color(.6,1.0,brightness)]
	for j in range(3):
		shape.add_color(colors[j])
		shape.add_uv(Vector2(side*w*j*.5,t))
		shape.add_vertex(a[j])
	shape.add_color(colors[3])
	shape.add_uv(Vector2(side*(w+.8),t))
	shape.add_vertex(a[3])
	a[2]=lip-out*.41-UP*.37
	return a

func build_creek(world):
	var rock=B.new()
	var grass=B.new()
	var alder=B.new()
	var bank=B.new()
	var water_mesh=MeshInstance.new()
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.add_normal(UP)
	var tiers=[Color("736955"),Color("8c9362"),Color("85944c"),Color("869c51"),Color("78934b")]
	for side in [-1,1]:
		var last
		var stride=0 if side==-1 else 206*4
		for j in range(206):
			var t=j*2.0-228.0
			var a=_section(t,side,st)
			if j>0:
				for k in range(3):
					for n in [0,1,5,0,5,4]: st.add_index(stride+(j-1)*4+k+n)
				for k in range(5):
					var start=2 if k==0 else 3+k
					var u=Vector2(k*1.4,j*.27)
					bank.quad(last[start],last[k+4],a[k+4],a[start],tiers[k],u,u+Vector2(1.4,.27))
			last=a
			if abs(t)<10: continue
			var fall=t>=61 and t<111
			for k in range(4 if fall else 2):
				if rng.randf()<.33: continue
				var p=a[2].linear_interpolate(a[5],rng.randf())+land.stream*rng.randf_range(-1,1)
				var radius=rng.randf_range(.27,2.85 if fall else 1.33)
				_stone(rock,p,radius,radius*rng.randf_range(.71,1.39))
			if rng.randf()<.31:
				var p=a[5].linear_interpolate(a[6],rng.randf())
				land._tree(alder,p-UP*1.4,rng.randf_range(4.8,12.5),rng.randi()%3,false)
			for k in range(2):
				var p=a[4].linear_interpolate(a[5],rng.randf())
				var axis=land.stream*rng.randf_range(.5,1.9)
				var tip=UP*rng.randf_range(.8,2.25)
				p.y-=.36
				grass.quad(p-axis+tip,p+axis+tip,p+axis,p-axis,Color("94aa54"))
	# Close the bed at both ends. Shorelines converge into a wooded bank.
	for t in [-228.0,182.0]:
		var end=land.creek+land.stream*t+cross_axis*_bend(t)
		end.y=_stage(t)
		for i in range(-8,9):
			_stone(rock,end+cross_axis*i,1.84,1.8)
			if i%3==0: land._tree(alder,end+cross_axis*i-UP*.8,11,1,false)
	st.set_material(world.lake)
	water_mesh.mesh=st.commit()
	water_mesh.cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_OFF
	land.add_child(water_mesh)
	water_mesh.set_surface_material(0,water)
	bank.emit(land,land.field)
	rock.emit(land,world.winter_materials[world.stone] if world.winter_materials.has(world.stone) else world.winter_materials[world.flat])
	alder.emit(land,world.fir)
	grass.emit(land,world.fir).set_surface_material(0,meadow)
