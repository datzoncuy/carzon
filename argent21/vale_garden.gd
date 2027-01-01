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
var patch_rng=RandomNumberGenerator.new()
func prepare(v,world):
	land=v
	rng.seed=4056
	patch_rng.seed=57061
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
	var fan=RandomNumberGenerator.new()
	fan.seed=int(abs(p.x*413+p.z*713)*100)+int(scale*100)
	# Consume exactly the old fan generator's samples; retessellation must
	# not silently change the existing placement of every tree/rock.
	for _n in range(2 if tall else 1):
		rng.randf()
		rng.randf()
	# Small intersecting fans with irregular radii, never two long almost
	# parallel strips. Each blade-card foot follows the real terrain.
	for n in range(3 if tall else 2):
		var axis=Vector3(cos(spin),0,sin(spin))*scale*fan.randf_range(.31,.62)
		var tip=UP*scale*fan.randf_range(.27,.57)
		var a=p+axis
		var e=p-axis
		a.y=land.surface(a)-.07
		e.y=land.surface(e)-.07
		b.quad(a+tip-axis*.18,e+tip+axis*.18,e,a,c.darkened(.06*n))
		spin+=fan.randf_range(.83,1.38)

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

# Open boulder pasture opposite the hamlet. The sheltered south slope
# of CP01 gets scattered windbreaks instead of another line of road trees.
func pasture(i,side,rocks,trees,grass):
	if not ((side>0 and i>=17 and i<=50) or (side<0 and i>=122 and i<=152)): return
	var old=rng
	rng=patch_rng
	var checkpoint=i>120
	var root=land.R.pts[i]
	var out=land.R.axes[i]*side
	var along=Vector3(-out.z,0,out.x)
	for j in range(4 if checkpoint else 8):
		var p=root+out*rng.randf_range(11,46)+along*rng.randf_range(-1.5,1.5)
		_tuft(grass,p,rng.randf_range(.7,1.8),true)
	var deposits={24:23,28:34,36:16,46:24,130:25,144:42}
	if deposits.has(i):
		var p=root+out*deposits[i]
		var radius=3.4 if i==28 else rng.randf_range(.64,1.8)
		for n in range(5):
			p.y=land.surface(p)-radius*.07
			_stone(rocks,p,radius,radius*rng.randf_range(.49,.95))
			p+=along*radius*.92+out*rng.randf_range(-1,1)
			radius*=.61
	if i in [126,132,133,138,144,148,151]:
		var tree_seed=land.rng.state
		_cluster(trees,root+out*rng.randf_range(31,68),true)
		land.rng.state=tree_seed
	rng=old

# Small deterministic clusters outside the verge and water. The main
# road/terrain generator remains unchanged. Bound density to one group
# per few stations and use its existing detail chunk/LOD.
func field_detail(i,side,rocks,trees,grass):
	if side==1 and i>=633 and i<=654 and i%3==0:
		var foot=land.R.pts[i]+land.R.axes[i]*19
		foot.y=land.surface(foot)
		var end=land.R.pts[min(654,i+3)]+land.R.axes[min(654,i+3)]*19
		end.y=land.surface(end)
		rocks.box(foot+UP*.34,Vector3(.09,.47,.09),Color("6f5137"))
		for y in [.31,.67]:
			rocks.quad(foot+UP*y,end+UP*y,end+UP*(y+.09),foot+UP*(y+.09),Color("8f6d4a"))
	if i%9!=0: return
	var origin=land.R.pts[i]
	var axis=land.R.axes[i]*side
	var tangent=Vector3(-axis.z,0,axis.x)
	var zone=.5+.5*sin(i*.021+side*1.8)
	var saved=rng
	rng=patch_rng
	var centre=origin+axis*rng.randf_range(17,57)+tangent*rng.randf_range(-5,5)
	if abs(land.R.lateral(centre))<13 or land.village.reserved(centre,14) or near_water(centre):
		rng=saved
		return
	for j in range(2+int(zone*4)):
		var p=centre+tangent*rng.randf_range(-5,5)+axis*rng.randf_range(-4,4)
		if abs(land.R.lateral(p))<11 or land.village.reserved(p,11) or near_water(p): continue
		p.y=land.surface(p)-.13
		var r=rng.randf_range(.36,1.18)*(1.35 if j==0 else .8)
		if j<2 and zone>.30: _stone(rocks,p,r,r*rng.randf_range(.5,1.25))
		_tuft(grass,p+axis*1.7,rng.randf_range(.9,1.6),true)
	if zone>.77 and i%27==0 and not land.village.reserved(centre,25):
		var tree_seed=land.rng.state
		_cluster(trees,centre,false)
		land.rng.state=tree_seed
	rng=saved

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
	foot.y=max(land.surface(foot)+.65,high.y-.8+rise*2.0)
	var base=lip+out*25.8
	base.y=max(land.surface(base)+.33,foot.y-1.2)
	var rim=lip+out*40.0
	rim.y=land.surface(rim)-.72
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

# Use the same projected grain as the adjoining meadow. Shoreline hues
# blend across shared normals and fade into the original terrain dye.
func _bank(b,row,k,t):
	var p=row[k]
	var uv=Vector2(p.x,p.z)*.05375
	var moss=.5+.5*cos(t*.31+p.x*.094)
	var c=Color("706352")
	var n=UP
	if k==4: c=Color("9e9669").linear_interpolate(Color("706a51"),moss)
	elif k>=5:
		var amount=min(1.0,(k-5)*.52)
		c=Color("768e47").linear_interpolate(land.sample_grid(p,land.dyes),amount)
		n=UP.linear_interpolate(land.sample_grid(p,land.normals),amount).normalized()
		c=c.darkened(.15*moss if k<7 else .0)
	b.vertex(p,uv,c,n)

func build_creek(world,staged=false):
	var rock=B.new()
	var shoulder=B.new()
	var grass=B.new()
	var alder=B.new()
	var bank=B.new()
	var water_mesh=MeshInstance.new()
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.add_normal(UP)
	var slice_ms=OS.get_ticks_msec()
	for side in [-1,1]:
		var last
		var stride=0 if side==-1 else 206*4
		for j in range(206):
			if staged and OS.get_ticks_msec()-slice_ms>=30:
				yield(land.get_tree(),"idle_frame")
				slice_ms=OS.get_ticks_msec()
			var t=j*2.0-228.0
			var a=_section(t,side,st)
			if j==0 or j==205:
				var end_dir=land.stream*sign(t)
				for k in [2,4,5,6,7]:
					var left=a[k]
					var right=a[4 if k==2 else k+1]
					var start=left+end_dir*12
					var stop=right+end_dir*12
					start.y=land.surface(start)-.26
					stop.y=land.surface(stop)-.26
					var collar=[left,right,stop,start]
					for n in [0,1,2,0,2,3]:
						var p=collar[n]
						bank.vertex(p,Vector2(p.x,p.z)*.05375,land.sample_grid(p,land.dyes))
			if j>0:
				for k in range(3):
					for n in [0,1,5,0,5,4]: st.add_index(stride+(j-1)*4+k+n)
				for k in range(5):
					var start=2 if k==0 else 3+k
					_bank(bank,last,start,t-2)
					_bank(bank,last,k+4,t-2)
					_bank(bank,a,k+4,t)
					_bank(bank,last,start,t-2)
					_bank(bank,a,k+4,t)
					_bank(bank,a,start,t)
			last=a
			if abs(t)<10: continue
			var fall=t>=61 and t<111
			for k in range(4 if fall else 2):
				if rng.randf()<.33: continue
				var p=a[2].linear_interpolate(a[5],rng.randf())+land.stream*rng.randf_range(-1,1)
				var radius=rng.randf_range(.27,2.85 if fall else 1.33)
				_stone(rock if fall or radius>1.0 else shoulder,p,radius,radius*rng.randf_range(.56,1.21))
			if fall and rng.randf()<.55:
				var p=a[5].linear_interpolate(a[6],rng.randf())
				var r=rng.randf_range(1.7,4.1)
				_stone(rock,p-UP*.76,r,r*.95)
			if rng.randf()<(.53 if fall else .37):
				var p=a[5].linear_interpolate(a[6],rng.randf())
				land._tree(alder,p-UP*1.4,rng.randf_range(4.8,12.5),rng.randi()%3,true)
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
			var p=end+cross_axis*i+land.stream*(1.07*sin(i*1.41))
			_stone(rock,p,1.34+.49*cos(i),1.41+.63*sin(i*1.36))
			if i%3==0: land._tree(alder,p-UP*.86,11+3*cos(i*.84),1,true)
	st.set_material(world.lake)
	water_mesh.mesh=st.commit()
	water_mesh.cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_OFF
	land.add_child(water_mesh)
	# Preserve the Studio inspector's non-solid base-material tag.
	water_mesh.set_surface_material(0,water)
	bank.emit(land,land.field)
	var boulder=world.winter_materials.get(world.stone,world.winter_materials[world.flat])
	rock.emit(land,boulder)
	land.shore.append([shoulder.emit(land,boulder),134,24])
	alder.emit(land,world.fir)
	var reeds=grass.emit(land,world.fir)
	reeds.set_surface_material(0,meadow)
	land.shore.append([reeds,106,17])
