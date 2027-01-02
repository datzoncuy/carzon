extends Spatial
const Quality=preload("res://quality_policy.gd")

const B=preload("res://batch.gd")
const R=preload("res://road.gd")
const SKY=preload("res://art/specular.png")
const SEGMENTS=320
const UP=Vector3.UP
var sky
var lake
var chunks=[]
var flat=B.flat()
var stone=B.flat(preload("res://art/granite.png"))
var fir=ShaderMaterial.new()
var asphalt=ShaderMaterial.new()
# Exact equality only: don't dirty road material state for unchanged values.
# Both gameplay and Inspector route their writes through these helpers.
var low_beams_value=null
var light_focus_value=null
var opponent_beam_value=null
func set_low_beams(value):
	if low_beams_value==value: return
	low_beams_value=value
	asphalt.set_shader_param("low_beams",value)
func set_light_focus(value):
	if light_focus_value==value: return
	light_focus_value=value
	asphalt.set_shader_param("focus_point",value)
func set_opponent_beam(value):
	if opponent_beam_value==value: return
	opponent_beam_value=value
	asphalt.set_shader_param("car_b",value)

var thicket=B.flat(preload("res://art/rocky_terrain_02-Diffuse.jpg"))
var grassbank=B.flat(preload("res://art/aerial_grass_rock-Diffuse.jpg"))
var dirt=B.flat(preload("res://art/brown_mud_leaves_01-Diffuse.jpg"))
var extra=[]
var crown_detail=[]
var alpine=preload("res://alpine.gd").new()
var shade=B.flat(preload("res://art/shade.png"))
var needles=B.flat(preload("res://art/canopy.png"))
var rng=RandomNumberGenerator.new()
var quality=2
var sunlight=DirectionalLight.new()
var environment=Environment.new()
var casters=[]
var gl3=false
var beacon=preload("res://lighthouse.gd").new()
var hour=1
var tint=Vector3.ONE
var sun_dir=Vector3.UP
var panels=[]
var flake_texture
var winter_materials={}
var last_snow=-1.0
var natural=[]
var windows=B.new()
var bulbs=B.flat()
const LightField=preload("res://lightfield.gd")
var lake_lighting=LightField.new()
var port_lighting=LightField.new()
var lake_fixtures=[]
var light_root=Spatial.new()
var dynamic_lights=[]
var last_light_eye=Vector3(9999,9999,9999)
var last_light_hour=-1
var previous_light_map=-1
func fixture(pos,aim,radius,color,strength=1.0):
	lake_fixtures.append([pos,aim,radius,color,strength])

var last_lod=Vector3(999,999,999)
const NEAR=[32,44,64,80,110]
const FAR=[104,128,148,177,218]


var defer_base=false
func _ready():
	if not defer_base: build_base(false)
func build_base(staged=false,observer=null):
	rng.seed=12891
	shade.flags_transparent=true
	needles.flags_transparent=true
	needles.albedo_color=Color(0.08,0.11,0.18,0.26)
	fir.shader=preload("res://forest.shader")
	fir.set_shader_param("leaves",preload("res://art/canopy.png"))
	asphalt.shader=preload("res://tarmac.shader")
	asphalt.set_shader_param("tar",preload("res://art/asphalt_02-Diffuse.jpg"))
	asphalt.set_shader_param("relief",preload("res://art/asphalt_02-nor_gl.jpg"))
	asphalt.set_shader_param("occluders",preload("res://art/canopy.png"))
	asphalt.set_shader_param("grit",preload("res://art/brown_mud_leaves_01-Diffuse.jpg"))
	sky=Spatial.new()
	add_child(sky)
	var tiles=[preload("res://art/sky0.png"),preload("res://art/sky1.png")]
	for half in range(2):
		var horizon=B.new()
		for i in range(128):
			var a=PI*(i/128.0-1.0+half)
			var b=PI*((i+1)/128.0-1.0+half)
			var p=Vector3(sin(a),0,-cos(a))*552
			var q=Vector3(sin(b),0,-cos(b))*552
			var roof_y=552*tan(0.786)-44
			horizon.quad(p+UP*roof_y,q+UP*roof_y,UP*(roof_y+38),UP*(roof_y+38),Color.white,Vector2(i/128.0,0),Vector2((i+1)/128.0,.001))
			for h in range(12):
				var y=552*tan(0.786*(1.0-h/12.0))-44
				var v=552*tan(0.786*(1.0-(h+1)/12.0))-44
				if h==11: v=-74
				horizon.quad(p+UP*y,q+UP*y,q+UP*v,p+UP*v,Color.white,Vector2(i/128.0,h/12.0),Vector2((i+1)/128.0,(h+1)/12.0))
		var clouds=ShaderMaterial.new()
		clouds.shader=preload("res://basin_sky.shader")
		clouds.render_priority=1
		clouds.set_shader_param("panorama",tiles[half])
		clouds.set_shader_param("vapor",preload("res://art/granite.png"))
		horizon.emit(sky,clouds)
	lake=ShaderMaterial.new()
	lake.shader=preload("res://water.shader")
	# Keep both backgrounds at the same priority after opaque land. Reject covered fragments
	# before reflection, wave, foam, fog and night lighting calculations.
	lake.render_priority=1
	lake.set_shader_param("ripples",preload("res://art/wave.png"))
	lake.set_shader_param("viewmap",SKY)
	var water=B.new()
	for a in range(-24,24):
		for b in range(-24,24):
			var p=Vector3(a*28,0,b*28)
			water.quad(p,p+Vector3.RIGHT*28,p+Vector3(28,0,28),p+Vector3.BACK*28,Color.white)
	water_node=water.emit(self,lake)
	precipitation_pool()
	add_child(alpine)
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	alpine.peaks()
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	alpine.lift()
	for sector in range(20):
		if staged:
			if observer: observer.stage("LAKE ARGENT %02d/20"%(sector+1),.48+.17*float(sector)/20)
			yield(Quality.staged_frame(get_tree(),observer),"completed")
		_sector(sector)
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	casters.append(alpine.gallery())
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	_landmarks()
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	_lake_illumination()
	if staged: yield(Quality.staged_frame(get_tree(),observer),"completed")
	var lake_work=lake_lighting.build(lake_fixtures,245.0,get_tree() if staged else null)
	if lake_work is GDScriptFunctionState: yield(lake_work,"completed")
	add_child(light_root)
	for i in range(6):
		var spot=SpotLight.new()
		spot.spot_angle=54
		spot.spot_attenuation=1.1
		spot.shadow_enabled=false
		spot.light_specular=.12
		spot.visible=false
		light_root.add_child(spot)
		dynamic_lights.append(spot)
	var weather=WorldEnvironment.new()
	weather.environment=environment
	add_child(weather)
	environment.background_mode=Environment.BG_COLOR
	environment.background_color=Color("92b5cf")
	environment.ambient_light_color=Color("dce4ff")
	environment.ambient_light_energy=0.42
	environment.fog_color=Color("aec6d2")
	environment.fog_depth_begin=118
	environment.fog_depth_end=1080
	environment.fog_depth_curve=2.75
	environment.fog_sun_amount=0.08
	sunlight.rotation_degrees=Vector3(-37,-153,0)
	sunlight.light_color=Color("ffebce")
	sunlight.light_energy=1.04
	sunlight.directional_shadow_max_distance=53
	sunlight.shadow_bias=0.031
	add_child(sunlight)
	_collect(self)
	build_banks()

# Index materials once. Presets change the lighting inputs, not a screen overlay.
func _collect(node):
	if node==beacon:
		for child in node.get_children():
			if child is MeshInstance and child.mesh and child.mesh.get_surface_count()>0 and child.mesh.surface_get_material(0) in [beacon.plinth,beacon.walls]:
				_collect(child)
		return
	if node is MeshInstance:
		var mat=node.mesh.surface_get_material(0)
		if mat is SpatialMaterial and mat!=bulbs and mat!=shade and mat!=needles and mat!=alpine.cabin_light:
			if mat.flags_unshaded and not mat.flags_transparent and not mat.params_use_alpha_scissor:
				if not winter_materials.has(mat):
					var winter=ShaderMaterial.new()
					winter.shader=preload("res://winter.shader")
					winter.set_shader_param("textured",mat.albedo_texture!=null)
					if mat.albedo_texture: winter.set_shader_param("base_tex",mat.albedo_texture)
					winter_materials[mat]=winter
					panels.append(winter)
				node.set_surface_material(0,winter_materials[mat])
			elif not natural.has(mat): natural.append(mat)
		elif mat is ShaderMaterial and not panels.has(mat): panels.append(mat)
	for child in node.get_children(): _collect(child)

func set_time(index):
	last_weather=-1.0
	hour=index
	beacon.light(hour)
	alpine.set_time(hour)
	lake.set_shader_param("lantern",Vector3(0,-500,0) if map_id!=0 else beacon.origin)
	tint=[Vector3(1.1,.928,.817),Vector3(1,.997,.994),Vector3(1.055,.714,.535),Vector3(.34,.405,.565)][index]
	var fog=[Color("f6dcc2"),Color("b2cddb"),Color("e4a07c"),Color("203955")][index]
	environment.ambient_light_color=[Color("ffe7d2"),Color("deebff"),Color("edb597"),Color("a3c4ff")][index]
	environment.ambient_light_energy=[.52,.45,.48,.37][index]
	environment.fog_color=fog
	environment.background_color=fog
	environment.fog_depth_begin=[68,137,92,72][index]
	environment.fog_depth_end=[780,1120,890,644][index]
	environment.fog_depth_curve=[1.62,2.65,1.84,1.8][index]
	environment.fog_sun_amount=.0 if index==3 else .1
	sunlight.rotation_degrees=[Vector3(-18,128,0),Vector3(-49,-153,0),Vector3(-14,-58,0),Vector3(-40,156,0)][index]
	sun_dir=sunlight.transform.basis.z
	sunlight.light_color=[Color("ffcca6"),Color("fff2db"),Color("ffad73"),Color("a1c8ff")][index]
	sunlight.light_energy=[1.3,1.03,1.46,.54][index]
	for mat in natural:
		mat.albedo_color=Color(tint.x,tint.y,tint.z)
	for mat in panels:
		mat.set_shader_param("tint",tint)
		if mat.shader==preload("res://basin_sky.shader"):
			mat.set_shader_param("hour",float(hour))
			mat.set_shader_param("source",sun_dir)
	bulbs.albedo_color=Color("ffc46f") if hour>=2 else Color("a9bfcd")
	asphalt.set_shader_param("hour",float(hour))
	lake.set_shader_param("hour",float(hour))
	_refresh_light_materials()


func _sector(sector):
	var tar=B.new()
	var paint=B.new()
	var cliffs=B.new()
	var meadow=B.new()
	var bank=B.new()
	var bark=B.new()
	var boughs=B.new()
	var trees=B.new()
	var grass=B.new()
	var ao=B.new()
	var shade_cards=B.new()
	var sprays=B.new()
	var fill=B.new()
	var verge=B.new()
	for i in range(sector*16,(sector+1)*16):
		var t=TAU*i/SEGMENTS
		var n=TAU*(i+1)/SEGMENTS
		var v=i*0.25
		var col=Color.white
		for side in [-1,1]:
			# UV keeps the surveyed station. Red encodes the inward side for verge shading.
			col.r=1.0 if side==-1 else 0.0
			tar.quad(R.at(t,0),R.at(t,5.22*side),R.at(n,5.22*side),R.at(n,0),col,Vector2(0,v),Vector2(1,v+0.25))
			# Recessed fasteners and alternating runoff kerbs on the raised bends.
			var bend=i%80
			if bend>=23 and bend<49 and (side==1 if i<160 else side==-1):
				var stripe=Color("e3dfce") if i%2==0 else Color("cb4828")
				_strip(paint,t,n,side*4.89,side*5.213,.025,stripe)
			elif i%6==0:
				_strip(paint,t,n,side*4.96,side*5.1,0.022,Color("e7ddbb"))
			# Shoulder and continuous folded steel barriers.
			verge.quad(R.at(t,5.2*side,-0.006),R.at(t,8*side,-0.12),R.at(n,8*side,-0.12),R.at(n,5.2*side,-0.006),Color("e2d9bd"),Vector2(0,v),Vector2(1,v+0.25))
			var a=R.at(t,5.68*side)
			var b=R.at(n,5.68*side)
			paint.quad(a+UP*0.42,b+UP*0.42,b+UP*0.68,a+UP*0.68,Color("384453"))
			for h in [0.44,0.6]:
				var lip=Vector3(cos(t),0,-sin(t))*0.051*side
				paint.quad(a+UP*h-lip,b+UP*h-lip,b+UP*(h+0.06)-lip,a+UP*(h+0.06)-lip,Color("86939c"))
			var offset=Vector3(cos(t),0,-sin(t))*0.13*side
			paint.quad(a+UP*0.683,b+UP*0.683,b+UP*0.683+offset,a+UP*0.683+offset,Color("b5c1c3"))
			paint.quad(a+UP*.5,b+UP*.5,b+UP*.565-offset*.33,a+UP*.565-offset*.33,Color("606870"))
			if i%2==0:
				paint.box(a+UP*.55-offset*.49,Vector3(.034,.032,.038),Color("53595e"))
				paint.box(a+offset+UP*0.32,Vector3(0.07,0.42,0.067),Color("757978"))
			if i%12==0:
				windows.box(a+UP*.59-offset*.58,Vector3(.085,.05,.085),Color("ffe2aa"))
			if i%6==0:
				paint.box(a+UP*0.577,Vector3(0.092,0.068,0.092),Color("ff9c32"))
			if i%16==0:
				var marker=R.at(t,6.16*side)
				paint.box(marker+UP*0.55,Vector3(0.082,0.72,0.082),Color("f2edda"))
				paint.box(marker+UP*1.058,Vector3(0.09,0.125,0.09),Color("262c37"))
				paint.box(marker+UP*1.06,Vector3(0.097,0.046,0.097),Color("ff6443"))
		# Detailed rocky cut on the inside. Shared vertices across sector seams.
		for row in range(10):
			var p=_ledge(t,row)
			var q=_ledge(n,row)
			var u=_ledge(n,row+1)
			var w=_ledge(t,row+1)
			var norm=(q-p).cross(w-p).normalized()
			var l=clamp(0.24+0.56*abs(norm.dot(Vector3(-0.6,0.68,0.41)))+0.14*sin(54*t),0.18,1.0)
			var c=Color("ede4ce")
			if row==9:
				c=Color("59795b")
			var surface=meadow if row<2 else (bank if row>7 else cliffs)
			surface.quad(p,q,u,w,c.darkened(0.60*(1-l)),Vector2(v,row*0.5),Vector2(v+0.25,row*0.5+0.5))
		cliffs.quad(_ledge(t,10),_ledge(n,10),R.at(n,-76,-24),R.at(t,-76,-24),Color("7b9764"))
		var coast=R.at(t,8,-0.12)
		var next=R.at(n,8,-0.12)
		cliffs.quad(coast,next,R.at(n,17,-28),R.at(t,17,-28),Color("967955"),Vector2(v,0),Vector2(v+0.25,3))
		for j in range(2):
			var row=1 if j==0 else 8
			var base=_ledge(t,row)-UP*0.5
			var h=rng.randf_range(4.6,15.2)
			if (i+2*j)%7!=0 and (i%54<35 or j>0):
				var species=(13*i+7*j+int(sin(i*8.21)*7+8))%4
				if species==3 and i%2==0: species=1
				_tree(trees,base,h,species)
				if j==0:
					_crowns(sprays,base,h,species,i)
					bark.box(base+UP*h*.18,Vector3(.105,h*.18,.105),Color("49332a"))
					if i%3==0: _tree(trees,base+Vector3(0.25,0.0,1.75),2.2+sin(t*74),2)
					for b in range(7):
						var branch=base+UP*h*(.22+.045*b)
						var az=b*2.39+i
						var twig=branch+Vector3(sin(az),.33,cos(az))*h*.126
						boughs.quad(branch,branch+UP*.094,twig+UP*.025,twig,Color("483c30"))
					if i%2==0:
						_tree(trees,base+Vector3(.58,0,1.2),h*.43,(species+1)%4)
				if j==0 and i%4==0:
					var reach=min(4.9,h*0.72-4.0)
					shade_cards.quad(R.at(t,reach,0.037),R.at(n,reach,0.037),R.at(n,-5.2,0.037),R.at(t,-5.2,0.037),Color.white,Vector2(0.25,0.02),Vector2(0.49,0.96))
			if j==0 and i%5==0:
				var p=R.at(t,-5,0.036)
				var q=R.at(n,-5,0.036)
				ao.quad(p,q,R.at(n,-0.7,0.036),R.at(t,-0.7,0.036),Color(1,1,1,0.43))
		if int(i/19)%3==1 and i%2==0:
			_tree(trees,(R.at(t+.048,8,-.12) if i==94 else coast)-UP*0.54,rng.randf_range(5,10),i%4)
		for j in range(23):
			var s=1 if j%2==0 else -1
			var p=R.at(rng.randf_range(t,n),s*rng.randf_range(5.95,7.96),-0.13)
			var g=rng.randf_range(0.24,0.72)
			if s==1 and abs(p.x+29.03)<1.12 and p.z< -98: continue
			var dx=Vector3(cos(t),0,-sin(t))*g*0.112
			var c=Color("d6af67").linear_interpolate(Color("6e9849"),rng.randf())
			for axis in [dx,dx.rotated(UP,1.57)]:
				var tip=p+axis*(sin(j*2+i)*2.5)+UP*g
				grass.vertex(p-axis,Vector2.ZERO,c.darkened(0.44))
				grass.vertex(p+axis,Vector2.ZERO,c.darkened(0.35))
				grass.vertex(tip,Vector2.ZERO,c.lightened(0.15))
			if j%6==0:
				_rock(fill,p,g*0.85)
		if i%3==0:
			for k in range(4):
				var cliff=R.at(t+.004*k,-8.91-.28*k,.17)
				_rock(fill,cliff-UP*.61,.67+.63*abs(sin(i+k*6.72)))
				var foot=R.at(t+.006*k,8+R.height(t)*.322+.72*k)
				foot.y=-.37
				_rock(cliffs,foot,.64+1.1*abs(sin(i*1.21+k)))
		if i%40==5:
			_sign(paint,t)
	tar.emit(self,asphalt)
	casters.append(paint.emit(self,flat))
	verge.emit(self,dirt)
	meadow.emit(self,grassbank)
	bank.emit(self,thicket)
	bark.emit(self,flat)
	crown_detail.append([R.at((sector+.5)*TAU/20),boughs.emit(self,flat)])
	casters.append(cliffs.emit(self,stone))
	var detail=Spatial.new()
	add_child(detail)
	grass.emit(detail,flat)
	var fronds=sprays.emit(detail,fir)
	if fronds: alpine.fine.append([R.at((sector+.5)*TAU/20),fronds,65])
	fill.emit(detail,stone)
	ao.emit(detail,shade)
	shade_cards.emit(detail,needles)
	var forest=trees.emit(self,fir)
	casters.append(forest)
	chunks.append([R.at((sector+0.5)*TAU/20),detail,forest])

func _ledge(t,row):
	if row==0: return R.at(t,-8,-0.12)
	var j=sin(39*t+row*6.75)+0.6*sin(79*t-row*2.73)
	var y=max(0,row-2)*(1.86+1.38*sin(7*t)+0.55*sin(17*t))
	return R.at(t,-8-row*1.4+0.62*j,y+0.55*j+0.42*row)

func _strip(mesh,t,n,x1,x2,y,c):
	mesh.quad(R.at(t,x1,y),R.at(t,x2,y),R.at(n,x2,y),R.at(n,x1,y),c)

func _tree(mesh,p,h,i):
	var w=h*rng.randf_range(.225,.405)*(1.16 if i==2 else 1.0)
	var spin=fmod(abs(p.x*7+p.z*5),PI)
	if i==2 and h>3.4 and h<17:
		for j in range(4):
			var radial=Vector3.RIGHT.rotated(UP,spin+1.57*j)
			var at=p+UP*h*(.6+.06*j)+radial*w*.58
			var a=radial*.085
			var b=UP*.126
			var tint=Color("ffc753") if j%2 else Color("e38c3c")
			tint.a=h*(.55+.06*j)/14
			var u=2+2*((int(spin*18)+j)%56)
			mesh.quad(at-a+b,at+a+b,at+a-b,at-a-b,tint,Vector2(u,0),Vector2(u+1,1))
	for a in [spin,spin+1.047,spin+2.094] if i==2 else [spin,spin+1.57]:
		var dx=Vector3(cos(a),0,sin(a))*w
		mesh.quad(p-dx+UP*h,p+dx+UP*h,p+dx,p-dx,Color("fff5d7").darkened(rng.randf()*0.29),Vector2(i*0.25+0.003,0),Vector2((i+1)*0.25-0.003,1))

func _crowns(mesh,p,h,species,index):
	# Radial boughs break up the crossed distant silhouettes. Crop a canopy lobe.
	for k in range(7):
		var az=k*2.4+index*.6
		var radius=h*(.13-.009*k)
		var arm=Vector3(cos(az),0,sin(az))*radius
		var axis=Vector3(-sin(az),0,cos(az))*radius*1.1
		var root=p+UP*h*(.247+.073*k)
		var edge=root+arm
		var rise=UP*radius*1.39
		var tint=Color("ddd6ae").darkened(.15-.13*cos(az))
		mesh.quad(root-axis+rise,root+axis+rise,edge+axis-rise*.51,edge-axis-rise*.51,tint,Vector2(species*.25+.015,.19),Vector2(species*.25+.235,.78))

func _rock(mesh,p,size):
	var top=p+UP*size*(.71+.21*sin(p.x))+Vector3(.12,0,-.12)*size
	for i in range(5):
		var a=Vector3.RIGHT.rotated(UP,i*TAU/5)*size
		var b=Vector3.RIGHT.rotated(UP,(i+1)*TAU/5)*size
		mesh.quad(p+a,p+b,top+b*.53,top+a*.53,Color("928976").darkened(.21+.18*sin(i*1.256+p.x)))
		mesh.quad(top+a*.53,top+b*.53,top,top,Color("d1c8ae"))

func _sign(mesh,t):
	var pos=R.at(t,6.05)
	var x=Vector3(cos(t+0.15),0,-sin(t+0.15))
	var face=Vector3(sin(t+0.15),0,cos(t+0.15))*0.016
	mesh.box(pos+UP*0.92,Vector3(0.06,1.02,0.06),Color("898c8e"))
	mesh.box(pos+UP*1.85,Vector3(.093,.38,.074),Color("494e50"))
	mesh.box(pos+UP*.23,Vector3(.135,.23,.135),Color("b0a992"))
	pos+=UP*1.97
	var rear=pos-face
	mesh.quad(rear-x*.65-UP*.71,rear+x*.65-UP*.71,rear+x*.65+UP*.71,rear-x*.65+UP*.71,Color("30353c"))
	mesh.quad(pos-x*0.6-UP*0.66,pos+x*0.6-UP*0.66,pos+x*0.6+UP*0.66,pos-x*0.6+UP*0.66,Color("ffb322"))
	pos+=face
	for s in [-1,1]:
		mesh.quad(pos-x*0.46,pos-x*0.05,pos+x*0.43+UP*s*0.56,pos+x*0.02+UP*s*0.56,Color("1a222c"))

func configure(driver,tier):
	if quality!=tier: last_lod=Vector3(999,999,999)
	quality=tier
	gl3=driver=="GLES3"
	var lit=gl3 and tier>=2
	asphalt.set_shader_param("lit",lit)
	asphalt.set_shader_param("grade",float(tier))
	fir.set_shader_param("wind",0.25+0.22*tier)
	sunlight.directional_shadow_max_distance=[24,32,39,52,62][tier]
	for item in extra: item.visible=map_id==0 and tier>=2
	environment.fog_enabled=tier>0
	sunlight.shadow_enabled=lit and tier>=3 and hour!=3
	sunlight.visible=lit
	environment.glow_enabled=false
	environment.glow_intensity=0.24
	environment.glow_bloom=0.018
	lake.set_shader_param("rich",lit)
	lake.set_shader_param("detail",[0.26,0.47,0.68,0.9,1.0][tier])
	for mesh in casters:
		if is_instance_valid(mesh): mesh.cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_DOUBLE_SIDED if lit else GeometryInstance.SHADOW_CASTING_SETTING_OFF

func _landmarks():
	var cabins=B.new()
	var walls=B.new()
	var shingles=B.new()
	var fine=B.new()
	var rock=B.new()
	var woods=B.new()
	var warm=Color("ffd89b")
	var roof=Color("354052")
	var pine=Color("734d34")
	for i in range(14):
		if i in [4,8,11]:
			extra.append(fine.emit(self,flat))
			fine=B.new()
		var t=0.32+i*0.37
		var side=-17 if i%2 else (21 if i%4 else 28)
		var p=R.at(t,side)
		p.y=0.28 if side>0 else _ledge(t,6).y-1.4
		var w=3.5+rng.randf()*2.2
		if i==12:
			add_child(beacon)
			beacon.build(p,alpine)
			var talus=B.new()
			for band in [0,1]:
				for n in range(39):
					var radial=Vector3.BACK.rotated(UP,n*TAU/39+.076*band)
					var boulder=beacon.base+radial*(9.58-band*2.47+.6*sin(n*2.16))+UP*(.97*band-.45)
					_rock(talus,boulder,1.66+.64*cos(n*5.175+band))
			talus.emit(self,stone)
			continue
		if side>0:
			alpine.pontoon(p,w,i,windows)
			for j in range(-3,4):
				cabins.box(p+Vector3(j,0,0),Vector3(0.47,0.27,7),pine)
			cabins.box(p-Vector3(0,0.2,0),Vector3(w+1,0.45,4.3),Color("504f43"))
		var h=4.1+float(i%3)*0.76
		for sidewall in [-1,1]:
			var beam=p+Vector3(0,h-.22,3.117*sidewall)
			cabins.box(beam,Vector3(w,.194,.125),Color("473833"))
			for support in [-1,1]:
				var corner=p+Vector3(support*(w-.19),h*.5,3.081*sidewall)
				cabins.box(corner,Vector3(.131,h*.5,.108),pine)
				var beam_end=beam+Vector3(w*.92*support,0,.13*sidewall)
				alpine.arm(fine,beam_end,beam_end+Vector3(-support*1.38,-1.39,0),.077,pine)
			for k in range(6):
				var y=3.11+.17*k
				if y<h-.4: fine.box(p+Vector3(0,y,sidewall*3.074),Vector3(w,.021,.034),pine)
		walls.box(p+UP*(h*0.5-0.4),Vector3(w,h*0.5+0.4,3.05),[Color("fffade"),Color("b5a698"),Color("e6cbad")][i%3])
		cabins.box(p-UP*1.48,Vector3(w+.09,1.7,3.12),Color("645f55"))
		for s in [-1,1]:
			var porch=p+Vector3(0,.28,s*3.89)
			cabins.box(porch,Vector3(w,.13,.82),pine)
			for k in range(-5,6):
				if abs(k)>1:
					fine.box(porch+Vector3(k*w/5,.47,.68*s),Vector3(.045,.57,.045),roof)
			for k in [-1,1]:
				cabins.box(porch+Vector3(k*w*.61,1,.68*s),Vector3(w*.39,.064,.052),pine)
			for k in [-1,0,1]:
				var pane=p+Vector3(s*(w+.04),2.19,k*1.74)
				cabins.box(pane,Vector3(.05,.88,.63),roof)
				if (i*13+k*7+s)%4==0: windows.box(pane+Vector3.RIGHT*s*.06,Vector3(.03,.72,.51),Color("ffd9a1"))
				else: cabins.box(pane+Vector3.RIGHT*s*.06,Vector3(.03,.72,.51),Color("52758a"))
				fine.box(pane+Vector3.RIGHT*s*.11,Vector3(.026,.72,.04),pine)
		for j in [-1,1]:
			for k in [-2,-1,0,1,2]:
				var a=p+Vector3(k*1.36,1.94,3.07*j)
				if k==0:
					cabins.box(a-UP*.32,Vector3(.56,1.25,.095),Color("492e20"))
					for jamb in [-1,1]:
						fine.box(a+Vector3(jamb*.62,-.23,.13*j),Vector3(.054,1.21,.087),pine)
						fine.box(a+Vector3(jamb*.225,.47,.12*j),Vector3(.187,.26,.031),Color("62849a"))
						fine.box(a+Vector3(jamb*.216,-.57,.12*j),Vector3(.18,.44,.028),Color("73492f"))
					fine.box(a+Vector3(0,1.0,.22*j),Vector3(.85,.064,.24),roof)
					fine.box(a+Vector3(.34,-.38,.13*j),Vector3(.061,.061,.055),warm)
					continue
				cabins.box(a,Vector3(0.55,0.77,0.048),pine)
				if (i*17+k*11+j)%5==0: windows.box(a+Vector3.BACK*0.057*j,Vector3(0.45,0.69,0.04),Color("f7c88d"))
				else: cabins.box(a+Vector3.BACK*0.057*j,Vector3(0.45,0.69,0.04),Color("486b82"))
				fine.box(a+Vector3(0,-.79,.18*j),Vector3(.592,.046,.20),Color("ad845f"))
				fine.box(a+Vector3(0,.23,.12*j),Vector3(.45,.032,.048),pine)
				cabins.box(a+Vector3.BACK*0.12*j,Vector3(0.031,0.68,0.044),pine)
			var top=p+UP*(h+1.55+(i%4)*.42)
			var edge=p+UP*(h-0.12)+Vector3.RIGHT*(w+0.48)*j
			var z=Vector3.BACK*3.58
			shingles.quad(edge-z,edge+z,top+z,top-z,Color.white.darkened(.14*j+.17),Vector2.ZERO,Vector2(3,2))
			cabins.box(edge,Vector3(.096,.091,3.63),Color("3a3d42"))
			fine.box(edge-UP*h*.5-z*.72,Vector3(.061,h*.51,.061),Color("474a4d"))
			var cap=top+Vector3.BACK*3.05*j
			cabins.quad(cap,cap,cap+Vector3(w,-(1.55+(i%4)*.42),0),cap+Vector3(-w,-(1.55+(i%4)*.42),0),pine)
		cabins.box(p+Vector3(w*0.44,h+0.98,-1.7),Vector3(0.41,1.43,0.45),Color("976550"))
	# Three-dimensional foothills between the driving ribbon and painted skyline.
	for i in range(512):
		var t=i*TAU/512
		var n=(i+1)*TAU/512
		for j in range(6):
			var a=_crest(t,j)
			var b=_crest(n,j)
			var c=_crest(n,j+1)
			var d=_crest(t,j+1)
			var normal=(b-a).cross(d-a).normalized()
			var sun=0.44+0.51*normal.dot(Vector3(0.6,0.64,-0.48))
			var tint=Color.white*clamp(sun,0.15,1.0)
			rock.quad(a,b,c,d,tint,Vector2(i*0.125,j),Vector2((i+1)*0.125,j+1))
		# Irregular stands hug the far bank, with gaps at exposed outcrops.
		var density=sin(21*t)+sin(9*t+2.1)+0.55*sin(51*t)
		for l in range(1 if density<0 else 3):
			var u=t+rng.randf_range(-0.006,0.006)
			var p=_crest(u,1+l)
			if p.y>0.8 and density>-1.28:
				_tree(woods,p-UP*2.4,rng.randf_range(4.2,9.6)+1.32*l,(i+l)%2)
	for i in range(245):
		var t=i*TAU/245
		var p=R.at(t,-6.99,-0.31)
		var h=rng.randf_range(0.65,2.13)
		var dx=Vector3(cos(t+1.2),0,-sin(t+1.2))*h*0.62
		woods.quad(p-dx+UP*h,p+dx+UP*h,p+dx,p-dx,Color("978556") if i%3 else Color("b77647"),Vector2(0.502,0.28),Vector2(0.746,0.96))
		if i%6==0:
			var base=R.at(t,-9.3,-0.72)
			var trunk=Vector3.UP*(4.4+2.2*sin(i))
			cabins.box(base+trunk*0.5,Vector3(0.166,trunk.y*0.5,0.166),Color("4a382b"))
			for k in range(3):
				var q=base+trunk*(0.49+0.13*k)
				var v=q+Vector3(sin(i+k*2)*1.53,1.26,cos(i+k*2)*1.53)
				cabins.quad(q,q+UP*0.22,v+UP*0.09,v,pine)
				_tree(woods,v-UP*2.1,5.9,2)
	windows.emit(self,bulbs)
	alpine.lakeside.emit(self,flat)
	alpine.lakeside=null
	casters.append(cabins.emit(self,flat))
	var range_mat=ShaderMaterial.new()
	range_mat.shader=preload("res://range.shader")
	range_mat.set_shader_param("stone",preload("res://art/granite.png"))
	rock.emit(self,range_mat)
	walls.emit(self,B.flat(preload("res://art/timber.png")))
	shingles.emit(self,B.flat(preload("res://art/slate.png")))
	extra.append(fine.emit(self,flat))
	woods.emit(self,fir)

func _crest(t,j):
	var r=216+19*j+13*sin(t*9)
	var h=[-6,1.2,4.3,8,13,10,-9][j]
	var relief=1.45*sin(t*5-1.9)+1.04*sin(t*13+j)+0.54*sin(t*37+j)+0.38*sin(t*77-j)+0.26*sin(t*145+j)
	h+=min(j,4)*relief*.76
	# A lower bound on the ridgeline hides the panorama seam at water level.
	if j==4: h=max(15.2+2.4*sin(t*17)+0.65*sin(t*53)+0.44*sin(t*117),h+3.6)
	if j==6: h=-9
	return Vector3(cos(t)*r,h,-sin(t)*r)

func update_lod(eye,tier):
	sky.translation=Vector3(eye.x,eye.y-0.5,eye.z)
	if city: return
	if map_id==2:
		vale.update_lod(eye,tier)
		return
	if eye.distance_squared_to(last_lod)<2.25 and quality==tier: return
	beacon.lod(eye,tier)
	alpine.update_lod(eye,tier)
	last_lod=eye
	quality=tier

	for b in crown_detail:
		if b[1]: b[1].visible=tier>=3 and eye.distance_to(b[0])<(85 if tier==3 else 120)+(6 if b[1].visible else 0)
	for c in chunks:
		var distance=eye.distance_to(c[0])
		c[1].visible=distance<NEAR[tier]+(5 if c[1].visible else 0)
		c[2].visible=distance<FAR[tier]+(8 if c[2].visible else 0)

var port
var parking_seed=32
var city=false
var local_nodes=[]
var water_node
var precipitation=CPUParticles.new()
var last_weather=-1.0
var last_amount=-1
var map_id=0
var vale
var vale_lighting=LightField.new()
func map_ready(index):
	if index==0: return is_instance_valid(water_node) and lake_lighting.map_texture!=null
	if index==1: return is_instance_valid(port) and port.sectors.size()==32 and port_lighting.map_texture!=null
	return is_instance_valid(vale) and vale.chunks.size()==32 and vale_lighting.map_texture!=null

var vale_panel_base=[]
const MAP_CACHE_LIMIT=134217728 # engine static bytes; conservative fallback, never preload all three maps
func drop_extra(index):
	var node=port if index==1 else vale
	if not is_instance_valid(node): return
	for caster in casters.duplicate():
		if not is_instance_valid(caster) or node.is_a_parent_of(caster): casters.erase(caster)
	if index==2:
		for mat in panels.duplicate():
			if not mat in vale_panel_base: panels.erase(mat)
		vale_panel_base.clear()
	remove_child(node)
	node.queue_free()
	if index==1:
		port=null
		port_lighting=LightField.new()
	else:
		vale=null
		vale_lighting=LightField.new()
func select_map(index,staged=false,observer=null,lo=.22,hi=.48):
	if map_id==int(index) and map_ready(index): return
	if index==1 and is_instance_valid(port) and not map_ready(1): drop_extra(1)
	if index==2 and is_instance_valid(vale) and not map_ready(2): drop_extra(2)
	map_id=int(index)
	city=map_id==1
	# At most two requested extra worlds, one active; no speculative full-map
	# startup. Keep previously visited maps warm under a bounded memory budget.
	# On pressure release a noncurrent extra plus its caster/material registries.
	if staged and Performance.get_monitor(Performance.MEMORY_STATIC)>MAP_CACHE_LIMIT:
		if city and is_instance_valid(vale): drop_extra(2)
		elif map_id==2 and is_instance_valid(port): drop_extra(1)
		yield(Quality.staged_frame(get_tree(),observer),"completed")
	if local_nodes.empty():
		for child in get_children():
			if child is Spatial and not child in [sky,water_node,sunlight,precipitation,light_root,banks]: local_nodes.append(child)
	if city and not port:
		port=preload("res://harbor.gd").new()
		port.parking_seed=parking_seed
		add_child(port)
		port.visible=false
		var work=port.build(asphalt,lake,staged,observer,lo,hi)
		if work is GDScriptFunctionState: yield(work,"completed")
		if staged:
			if observer: observer.stage("MENYIAPKAN PENCAHAYAAN PELABUHAN",hi)
			yield(Quality.staged_frame(get_tree(),observer),"completed")
		var lighting_work=port_lighting.build(port.fixtures,650.0,get_tree() if staged else null)
		if lighting_work is GDScriptFunctionState: yield(lighting_work,"completed")
	if map_id==2 and not vale:
		vale_panel_base=panels.duplicate()
		vale=preload("res://vale.gd").new()
		add_child(vale)
		vale.visible=false
		var work=vale.build(self,staged,observer,lo,hi)
		if work is GDScriptFunctionState: yield(work,"completed")
		panels.append(vale.field)
		vale.field.set_shader_param("tint",tint)
		if staged:
			if observer: observer.stage("MENYIAPKAN PENCAHAYAAN LEMBAH",hi)
			yield(Quality.staged_frame(get_tree(),observer),"completed")
		var lighting_work=vale_lighting.build(vale.fixtures,870.0,get_tree() if staged else null)
		if lighting_work is GDScriptFunctionState: yield(lighting_work,"completed")
		configure("GLES3" if gl3 else "GLES2",quality)
	for child in local_nodes: child.visible=map_id==0 and (quality>=2 or not child in extra)
	if port: port.visible=city
	if vale: vale.visible=map_id==2
	water_node.visible=map_id!=2
	last_lod=Vector3(999,999,999)
	last_weather=-1.0
	last_snow=-1.0
	asphalt.set_shader_param("vale",map_id==2)
	asphalt.set_shader_param("city",city)
	lake.set_shader_param("city",city)
	lake.set_shader_param("lantern",Vector3(0,-500,0) if map_id!=0 else beacon.origin)
	_refresh_light_materials()

func _lake_illumination():
	var standards=B.new()
	var glowing=B.new()
	# Rural roads retain dark sections; illuminate villages, bends, docks and covered gallery.
	for i in range(50):
		var t=i*TAU/50
		if i%4==1 and not (t>2.5 and t<3.0): continue
		if t>2.57 and t<2.98: continue
		var lateral=-6.3 if i%2 else 6.35
		var ground=R.at(t,lateral,-.12)
		var top=ground+UP*5.65
		var arm=Vector3(cos(t),0,-sin(t))*sign(lateral)*-1.7
		alpine.arm(standards,ground-UP*.23,top,.095,Color("52636d"))
		alpine.arm(standards,top,top+arm+UP*.22,.085,Color("63747a"))
		standards.box(top+arm+UP*.21,Vector3(.28,.12,.31),Color("7f9195"))
		glowing.box(top+arm+UP*.075,Vector3(.24,.055,.26),Color("ffedcb"))
		fixture(top+arm, R.at(t,sign(lateral)*2.5,.025),12.0,Color("ffe0b3"),1.12)
	for i in range(11):
		var t=2.582+i*.035
		for d in [-1,1]:
			var top=R.at(t+.015,d*4.2,5.15)
			fixture(top,R.at(t+.015,d*3.7,.04),8.0,Color("fff1ce"),1.05)
	for i in range(14):
		if i==12: continue
		var t=.32+i*.37
		var side=-17 if i%2 else (21 if i%4 else 28)
		var q=R.at(t,side)
		q.y=.28 if side>0 else _ledge(t,6).y-1.4
		for d in [-1,1]:
			var pos=q+Vector3(0,3.65,3.9*d)
			standards.box(pos,Vector3(.18,.16,.13),Color("5d5b53"))
			glowing.box(pos-UP*.18,Vector3(.14,.07,.12),Color("ffcc8e"))
			fixture(pos,q+Vector3(0,.37,4.4*d),8.0,Color("ffd09b"),1.18)
		if side>0:
			fixture(q+Vector3(4,2.2,0),q+Vector3(4,.5,0),6.7,Color("ffd0a1"),.8)
	# Tower/platform and cable system endpoints are lit separately from the sweeping beam.
	fixture(beacon.origin-UP*1.0,beacon.base+UP*2.6,14.0,Color("ffe0ad"),1.10)
	for cable in alpine.cables:
		for q in cable:
			fixture(q-UP*.5,Vector3(q.x,0.0,q.z),16.0,Color("e2ebff"),.6)
	standards.emit(self,flat)
	glowing.emit(self,bulbs)
func _refresh_light_materials():
	var field=vale_lighting if map_id==2 else (port_lighting if city else lake_lighting)
	if not field.map_texture: return
	var amount=[0.0,0.0,.24,1.0][hour]
	var supported=["tarmac.shader","winter.shader","forest.shader","ridge.shader","range.shader","port.shader","port_leaf.shader","water.shader"]
	for material in panels:
		if material.shader and material.shader.resource_path.get_file() in supported:
			field.apply(material,amount)
	field.apply(asphalt,amount)
	field.apply(lake,amount)
	if port:
		port_lighting.apply(port.stone,amount)
		port_lighting.apply(port.greenery,amount)
	last_light_hour=-1
func _update_dynamic_lights(eye,tier):
	if hour<2:
		for spot in dynamic_lights:
			if spot.visible: spot.visible=false
		return
	if last_light_eye.distance_squared_to(eye)<16.0 and last_light_hour==hour and previous_light_map==map_id: return
	last_light_eye=eye
	last_light_hour=hour
	previous_light_map=map_id
	var budget=[0,1,2,3,4][tier] if gl3 else 0
	# P44's GLES2/zero-budget path still traversed every fixture and then
	# discarded the entire result. Keep precisely the same visibility.
	if budget==0:
		for spot in dynamic_lights:
			if spot.visible: spot.visible=false
		return
	var field=vale_lighting if map_id==2 else (port_lighting if city else lake_lighting)
	var ranked=field.rank_near(eye)
	# Retain the original light budget, distance threshold, ordering,
	# shader field, energy, transforms and colour. Only the search changed.
	for i in range(dynamic_lights.size()):
		var spot=dynamic_lights[i]
		var shown=i<min(budget,ranked.size())
		if spot.visible!=shown: spot.visible=shown
		if not shown: continue
		var row=field.fixtures[ranked[i][1]]
		spot.translation=row[0]
		spot.look_at(row[1],Vector3.BACK if abs((row[1]-row[0]).normalized().dot(UP))>.95 else UP)
		spot.spot_range=clamp(row[0].distance_to(row[1])+row[2]*1.4,9,42)
		spot.light_color=row[3]
		spot.light_energy=(.25 if hour==2 else .50)*row[4]

func precipitation_pool():
	add_child(precipitation)
	var flake=QuadMesh.new()
	var roundflake=Image.new()
	roundflake.create(32,32,false,Image.FORMAT_RGBA8)
	roundflake.lock()
	for x in range(32):
		for y in range(32):
			var q=Vector2(x-15.5,y-15.5).length()/15.5
			roundflake.set_pixel(x,y,Color(1,1,1,1-smoothstep(.22,1,q)))
	roundflake.unlock()
	var sprite=ImageTexture.new()
	sprite.create_from_image(roundflake,Texture.FLAG_FILTER)
	flake_texture=sprite
	var mat=B.flat()
	mat.flags_transparent=true
	mat.params_billboard_mode=SpatialMaterial.BILLBOARD_ENABLED
	mat.albedo_color=Color(.81,.9,1,.54)
	flake.material=mat
	precipitation.mesh=flake
	precipitation.emission_shape=CPUParticles.EMISSION_SHAPE_BOX
	precipitation.emission_box_extents=Vector3(10,3,13)
	precipitation.direction=Vector3(0,-1,0)
	precipitation.spread=5
	precipitation.emitting=false

var marine=ShaderMaterial.new()
var banks
var inspector_time=0.0

func build_banks():
	# Generate once. A tileable scalar field and one opaque-depth-tested batch
	# avoid a full-screen postprocess, depth sampler or per-frame emitters.
	var n=OpenSimplexNoise.new()
	n.seed=3810
	n.octaves=5
	n.period=37.0
	n.persistence=.58
	var field=ImageTexture.new()
	field.create_from_image(n.get_seamless_image(128),Texture.FLAG_FILTER|Texture.FLAG_REPEAT|Texture.FLAG_MIPMAPS)
	marine.shader=preload("res://marine_mist.shader")
	marine.set_shader_param("field",field)
	var b=B.new()
	for i in range(3):
		var radius=[24.0,53.0,106.0][i]
		for k in range(40):
			var u=Vector3.RIGHT.rotated(UP,k*TAU/40)
			var v=Vector3.RIGHT.rotated(UP,(k+1)*TAU/40)
			var lo=-5.0-4.5*i
			var hi=10.0+7*i
			b.quad(u*radius+UP*lo,v*radius+UP*lo,v*radius+UP*hi,u*radius+UP*hi,Color.white,Vector2(i,0),Vector2(i,1))
	banks=b.emit(self,marine)
	banks.visible=false

func move_banks(eye,amount,under,time):
	if time<0:
		inspector_time+=min(.1,get_process_delta_time())
		time=inspector_time
	banks.visible=not under and amount>.14
	if not banks.visible: return
	# Shore layer at sea level and a broader inversion in the lake valley.
	# The player can look down on it from a bridge or in Inspector.
	var level=clamp(eye.y-1.8,6.0,51.0 if map_id==2 else 18.0)
	if city:
		var port_road=preload("res://velora.gd")
		level=lerp(3.6,port_road.height(port_road.angle(eye)),1.0-smoothstep(30,105,abs(port_road.lateral(eye))))
	banks.translation=Vector3(eye.x,level,eye.z)
	marine.set_shader_param("drift",time)

func atmosphere(weather,eye,forward,tier,under,time=-1.0):
	_update_dynamic_lights(eye,tier)
	var q=weather.values
	move_banks(eye,q[2],under,time)
	var wet=q[1]
	var snow=q[3]
	if abs(snow-last_snow)>.002:
		last_snow=snow
		for m in panels:
			if m.shader in [preload("res://winter.shader"),preload("res://forest.shader"),preload("res://ridge.shader"),preload("res://range.shader"),preload("res://vale_meadow.shader"),preload("res://vale_wall.shader")]:
				m.set_shader_param("snowfall",snow)
		if port:
			port.stone.set_shader_param("snowfall",snow)
			port.greenery.set_shader_param("snowfall",snow)
	var strength=max(wet,snow)
	precipitation.translation=eye+forward*7+UP*5
	precipitation.emitting=strength>.18 and not under
	var code=weather.index+q[0]*.1+q[2]*.3+snow*.21+tier*10+hour*100
	if abs(code-last_weather)<.002: return
	last_weather=code
	var breeze=.83+wet*.87+snow*.63+q[0]*.26
	if port:
		port.greenery.set_shader_param("wind",breeze)
		port.coast.vapour.set_shader_param("breeze",min(1.7,breeze))
	for material in panels:
		if material.shader in [preload("res://forest.shader"),preload("res://vale_meadow.shader")]: material.set_shader_param("wind",breeze)
	var flakes=snow>.16
	precipitation.mesh.size=Vector2(.088,.088) if flakes else Vector2(.022,.49)
	precipitation.mesh.material.albedo_texture=flake_texture if flakes else null
	precipitation.direction=Vector3(.22,-1,.12).normalized() if flakes else Vector3(0,-1,0)
	precipitation.spread=15 if flakes else 5
	precipitation.scale_amount_random=.58 if flakes else .2
	precipitation.initial_velocity_random=.42 if flakes else .2
	precipitation.initial_velocity=3 if flakes else 15
	precipitation.lifetime=2.5 if flakes else .78
	if tier!=last_amount:
		last_amount=tier
		precipitation.amount=160+90*tier
	precipitation.mesh.material.albedo_color=Color(.83,.91,1,clamp(strength*.63,.04,.65))
	environment.fog_enabled=tier>0 or q[2]>.1
	environment.fog_depth_enabled=true
	if city:
		port.stone.set_shader_param("sun",sun_dir)
		port.beam_mat.set_shader_param("mist",q[2])
		port.stone.set_shader_param("fog",q[2])
		port.stone.set_shader_param("wet",wet)
		port.stone.set_shader_param("snowfall",snow)
		var tone=environment.fog_color.linear_interpolate(Color("607e91") if hour!=3 else Color("253750"),q[2]*.57)
		port.stone.set_shader_param("mist",Vector3(tone.r,tone.g,tone.b))
	environment.fog_depth_begin=lerp(float([68,137,92,72][hour]),10.0,q[2])
	environment.fog_depth_end=lerp(float([780,1120,890,644][hour]),169.0,q[2])
	environment.fog_depth_curve=lerp([1.62,2.65,1.84,1.8][hour],1.35,q[2])
	sunlight.light_energy=[1.3,1.03,1.46,.54][hour]*(1-.58*q[0])
	var mist=environment.fog_color.linear_interpolate(Color("6d8b9d"),.58*q[2]) if hour!=3 else environment.fog_color.linear_interpolate(Color("485e78"),.48*q[2])
	marine.set_shader_param("haze",Vector3(mist.r,mist.g,mist.b))
	marine.set_shader_param("basin",0.0 if city else 1.0)
	marine.set_shader_param("strength",smoothstep(.14,1.0,q[2]))
	for m in panels:
		if m.shader==preload("res://basin_sky.shader"): m.set_shader_param("cloud_cover",q[0])
		if m.shader and m.shader.resource_path.get_file() in ["tarmac.shader","winter.shader","forest.shader","ridge.shader","range.shader","water.shader","port_leaf.shader","vale_stream.shader","vale_meadow.shader","vale_wall.shader"]:
			m.set_shader_param("world_fog",q[2])
			m.set_shader_param("world_mist",Vector3(mist.r,mist.g,mist.b))
	for m in [asphalt,lake]:
		m.set_shader_param("world_fog",q[2])
		m.set_shader_param("world_mist",Vector3(mist.r,mist.g,mist.b))
	if port:
		port.greenery.set_shader_param("world_fog",q[2])
		port.greenery.set_shader_param("world_mist",Vector3(mist.r,mist.g,mist.b))
	beacon.set_weather(q[2])
	asphalt.set_shader_param("wet",wet)
	asphalt.set_shader_param("snowfall",snow)
