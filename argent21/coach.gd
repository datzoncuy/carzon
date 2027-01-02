extends Spatial
const B=preload("res://batch.gd")
const R=preload("res://road.gd")
const SKY=preload("res://art/specular.png")
const UP=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const CARBON=Color("101621")
const BLACK=Color("06090d")
const STEEL=Color("a6b1c2")
var body=Spatial.new()
var variants=[]
var type=0
var paint=ShaderMaterial.new()
var glass=ShaderMaterial.new()
# Material instances belong to this Coach. Every writer uses these helpers.
var inside_value=null
var beacon_value=null
func set_inside(value):
	if inside_value==value: return
	inside_value=value
	glass.set_shader_param("inside",value)
func set_beacon(value):
	if beacon_value==value: return
	beacon_value=value
	paint.set_shader_param("beacon",value)

var solid=B.flat()
var lens=B.flat()
var color
var shell
var dark
var windows
var lights
var headlights
var projector=B.flat()
var dark_hour=false
var wheels=[]
var rolling=[]
var compact=[]
var trim_wheels=false
var detail
var shade
var full=true
var last_quality=-1
var extent=2.22

const C=preload("res://catalog.gd")
const PALETTE=C.PALETTE
const EXTENTS=C.EXTENTS
# Elliptical liners retain the wheelbase and the width of the opening.
# 98 mm of bump travel plus the swept tyre must fit under the crown.
const ARCH=.438
const ARCH_TOP=.482
const BUMP=.098
const AXLE=.35
const POLISH=[1.0,1.26,.24,.49,2.16,1.17,.71,.31,1.46,1.26,1.10,1.10,1.10,1.10,1.10]
var brakes=[]
var contact=[0.0,0.0,0.0,0.0]
var floor_limit=.122
var glow
var base_height=0.0
var rake=0.0
var clearance_lift=0.0
var stop_lift=0.0
var bump_lift=0.0
var far_tires
var lowest_axle=0.0
var compression=.054
var night_level=0.0
var pigment
var tint_id
const SEAT=[1.089,1.166,1.237,1.016,1.112,1.208,1.157]
var kit={}
var cabin
var scars
var reverse
var road=R
# Replace spring targets without rebuilding the seven sets of body meshes.
# The front of a coach is local -Z. A positive pitch raises that axle.
func set_stance(style):
	var low=C.height_min(type,style)
	var front=int(clamp(C.height_mm(style,true),low,C.MAX_HEIGHT))
	var rear=int(clamp(C.height_mm(style,false),low,C.MAX_HEIGHT))
	kit.front_mm=front
	kit.rear_mm=rear
	# At an extreme diagonal the lip extends beyond the low axle. Solve
	# its travel stop before tilting, leaving the opposite spring alone.
	var overhang=(extent+.20-1.34)/2.68
	var low_target=min(front,rear)
	var travel_stop=(low+overhang*max(front,rear))/(1.0+overhang)
	stop_lift=max(0.0,travel_stop-low_target)*.001
	lowest_axle=low_target*.001+stop_lift
	# Preserve the P39 compression limit on its original range.
	compression=clamp(.009-lowest_axle,.054,BUMP)
	if front<rear: front+=stop_lift*1000
	else: rear+=stop_lift*1000
	base_height=(front+rear)*.0005
	rake=atan2(float(front-rear),2680.0)
	bump_lift=0.0
	clearance_lift=stop_lift

func applied_mm(front):
	return int(round((base_height+bump_lift+(1.34 if front else -1.34)*sin(rake))*1000))

func build(which,style={}):
	kit=style.duplicate(true)
	type=which
	color=kit.get("paint",Color(PALETTE[type]))
	extent=EXTENTS[type]
	set_stance(kit)
	pigment=kit.get("finish",0)
	tint_id=kit.get("tint",0)
	add_child(body)
	paint.shader=preload("res://coach.shader")
	paint.set_shader_param("landscape",SKY)
	paint.set_shader_param("coat",float(pigment))
	if pigment>=10:
		var pair=C.SHIFT[pigment-10]
		paint.set_shader_param("face_pigment",rgb(pair[0]))
		paint.set_shader_param("edge_pigment",rgb(pair[1]))
	glass.shader=preload("res://glass.shader")
	glass.set_shader_param("landscape",SKY)
	for lod in [0,1]:
		full=lod==0
		detail=Spatial.new()
		body.add_child(detail)
		shell=B.new()
		dark=B.new()
		windows=B.new()
		lights=B.new()
		headlights=B.new()
		_loft()
		_fascia()
		if full: coachwork()
		identity()
		_cabin()
		shell.emit(detail,paint).cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		windows.emit(detail,glass)
		dark.emit(detail,solid)
		lights.emit(detail,lens)
		headlights.emit(detail,projector)
		var wheelset=[]
		for z in [-1.34,1.34]:
			for side in [-1,1]:
				if not full: continue
				var wheel=Spatial.new()
				detail.add_child(wheel)
				wheel.translation=Vector3(side*0.883,0.352,z)
				# Share immutable axle meshes. Keep four independent steering
				# and suspension nodes but never rebuild during an LOD switch.
				if wheelset.size()<2:
					rolling.append(_tire(wheel,side))
					compact.append(_tire(null,side,true))
				else:
					var rim=MeshInstance.new()
					rim.mesh=rolling[wheelset.size()-2]
					rim.cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_OFF
					wheel.add_child(rim)
				var caliper=_brake(detail,side)
				caliper.translation=wheel.translation
				brakes.append(caliper)
				wheelset.append(wheel)
		wheels.append(wheelset)
		variants.append(detail)
		detail.visible=full
	var shadow=B.new()
	for side in [-1,1]:
		for end in [-1,1]:
			var p=Vector3(side*.886,.009,end*1.34)
			var dx=X*.34
			var dz=Z*.52
			shadow.quad(p-dx-dz,p+dx-dz,p+dx+dz,p-dx+dz,Color.white)
	shadow.quad(Vector3(-1.62,0,-3.28),Vector3(1.62,0,-3.28),Vector3(1.62,0,3.28),Vector3(-1.62,0,3.28),Color.white)
	var mat=B.flat(preload("res://art/shade.png"))
	mat.flags_transparent=true
	shade=shadow.emit(self,mat)
	body.translation.y=base_height
	glass.set_shader_param("smoke",[0.0,.102,.204,.306,.12,.14][tint_id])
	if tint_id>=4: glass.set_shader_param("film",Vector3(.41,.83,1.53) if tint_id==4 else Vector3(1.51,.95,.52))
	if kit.get("neon",0): underglow()
	cockpit()
	plate(kit.get("plate","CARZON"))
	full=true

func _curve(a,b,z):
	var f=clamp((z-a)/(b-a),0.0,1.0)
	return f*f*(3-2*f)

# Profiles share wheel centres, not rooflines. Each section runs sill-to-spine.
func sections(z,side):
	var a=abs(z)
	var end=pow(a/extent,6)
	var fender=exp(-pow((a-1.34)/.49,2))
	var opening=ARCH*ARCH-pow(a-1.34,2)
	var lower=AXLE+sqrt(opening)*(ARCH_TOP/ARCH) if opening>0 else .148+.042*end
	var width=[.926,.946,.908,.97,.964,.941,.986][type]+.074*fender-.105*end
	var crown=[.751,.806,.876,.712,.786,.855,.881][type]+.038*z+.105*fender-.092*end
	if opening>0: crown=max(crown,lower+.069)
	var cabin=_curve([-1.32,-1.09,-1.39,-1.59,-1.07,-1.28,-.997][type],[-.09,.21,-.22,-.18,.016,-.102,.17][type],z)
	cabin*=1-_curve([.32,.79,1.31,.23,.58,.924,.527][type],[1.55,2.12,2.06,1.38,1.58,1.84,1.73][type],z)
	var deck=[.764,.841,.867,.712,.799,.858,.906][type]+.043*z+.024*fender-.097*end
	var roof=lerp(deck,[1.235,1.342,1.485,1.164,1.298,1.46,1.342][type]-.044*z*z,cabin)
	if opening>0: roof=max(roof,lower+.009)
	var waist=lerp(.738,[.613,.639,.686,.59,.672,.698,.683][type],cabin)
	var flare=.053*fender
	var line=[
		Vector2(width*.82,lower),Vector2(width*.978,lower),
		Vector2(width,lerp(lower,crown,.105)),Vector2(width-.048+flare*.63,lerp(lower,crown,.36)),
		Vector2(width-.013,lerp(lower,crown,.71)),Vector2(width+.006,crown-.062),
		Vector2(width,crown-.017),Vector2(width-.024,crown+.014),
		Vector2(width-.078,crown+.039),Vector2(width-.123,crown+.041+.018*cabin),
		Vector2(waist+.04,lerp(crown,roof,.81)),Vector2(waist,roof-.043),
		Vector2(waist*.906,roof-.012),Vector2(waist*.61,roof+.016),
		Vector2(waist*.31,roof+.027),Vector2(0,roof+.032)]
	var result=[]
	for xy in line:
		var bevel=smoothstep(1.79,extent,a)*pow(a/extent,7)*pow(xy.x,3)*(.264 if z<0 else .185)
		result.append(Vector3(side*xy.x,xy.y,z-sign(z)*bevel))
	return result

func _loft():
	var n=124 if full else 44
	for side in [-1,1]:
		var rings=[]
		for j in range(n+1): rings.append(sections(-extent+2*extent*j/n,side))
		var normals=[]
		for j in range(n+1):
			var row=[]
			for k in range(16):
				var across=rings[j][min(15,k+1)]-rings[j][max(0,k-1)]
				if k==15: across=Vector3(-side,0,0)
				var along=rings[min(n,j+1)][k]-rings[max(0,j-1)][k]
				row.append(across.cross(along).normalized()*side)
			normals.append(row)
		for j in range(n):
			var z=rings[j][0].z+extent/n
			var front=[-1.07,-.84,-1.14,-1.32,-.84,-1.02,-.821][type]
			var rear=[1.12,1.56,1.66,1.03,1.24,1.48,1.29][type]
			var pillar=[.48,.54,.39,.32,.43,.25,.53][type]
			for k in range(15):
				var sideglass=k==9 and z>front and z<rear
				var top=k>=12 and ((z>front-.09 and z<[-.18,.12,-.29,-.26,-.08,-.19,.086][type]) or (z>[.46,.88,1.38,.35,.65,1.02,.64][type] and z<[1.38,1.89,1.95,1.29,1.45,1.73,1.63][type]))
				var trim=sideglass and abs(z-pillar)<.062
				var mesh=windows if (sideglass or top) and not trim else shell
				var tint=color
				if k==0 or trim or (k>=11 and type!=1 and z>-.35 and z<1.55): tint=CARBON
				var mask=Vector2.ZERO if tint==CARBON else Vector2(1.0,.73 if k==2 else (1.085 if k==5 else 1.0))
				if k==2: tint=tint.darkened(.27)
				if k==5: tint=tint.lightened(.084)
				for l in [0,1,2,0,2,3]:
					var u=j+int(l==1 or l==2)
					var v=k+int(l>=2)
					mesh.vertex(rings[u][v],mask,tint,normals[u][v])
			if full and z>front and z<rear:
				for k in [9,10]:
					var p=rings[j][k]+X*side*.008
					var q=rings[j+1][k]+X*side*.008
					dark.quad(p,q,q+UP*.017,p+UP*.017,STEEL if type==1 else BLACK)
			if full and z<front-.15:
				var p=rings[j][12]+UP*.006
				var q=rings[j+1][12]+UP*.006
				dark.quad(p,q,q+X*side*.008,p+X*side*.008,Color("2f2830"))
		for j in [0,n]:
			var points=rings[j]
			for k in range(15):
				var p=points[k]
				var q=points[k+1]
				var center=Vector3(0,.35,sign(p.z)*extent)
				for v in [p,q,center]:
					shell.vertex(v,Vector2.ONE,color,Vector3(v.x*.31,(v.y-.42)*.41,sign(p.z)).normalized())
			shell.panel(points[0],Vector3(0,.145,points[0].z),Vector3(0,.35,points[0].z),points[0],CARBON)

# Wrap a pair of trim strips around the nose/tail along a segmented fascia.
func outlet(side):
	return _face(false,side*(.132 if type==2 else .624),.249,.112)

func _face(front,x,y,depth):
	var arc=pow(abs(x),3)*(.255 if front else .183)
	return Vector3(x,y,(-1 if front else 1)*(extent+depth-arc))

func ribbon(batch,front,s,x1,x2,y1,y2,w1,w2,d,c):
	var steps=6 if full else 2
	for i in range(steps):
		var lo=i/float(steps)
		var hi=(i+1)/float(steps)
		var a=_face(front,s*lerp(x1,x2,lo),lerp(y1,y2,lo),d)
		var b=_face(front,s*lerp(x1,x2,hi),lerp(y1,y2,hi),d)
		var u=a+UP*lerp(w1,w2,lo)
		var v=b+UP*lerp(w1,w2,hi)
		batch.panel(a,b,v,u,c)
		# Return the lamp surrounds and air inlets to the moulded nose.
		if batch==dark and c==BLACK and d>.03:
			var back=Z*(d+.066)*(1 if front else -1)
			dark.panel(u,v,v+back,u+back,CARBON)
			dark.panel(a,b,b+back,a+back,BLACK)
			if i==0: dark.panel(a,u,u+back,a+back,BLACK)
			if i==steps-1: dark.panel(b,v,v+back,b+back,BLACK)

func _fascia():
	dark.box(Vector3(0,.146,0),Vector3(.536,.023,extent-.097),BLACK)
	dark.box(Vector3(0,.146,0),Vector3(.905,.023,.883),BLACK)
	var chrome=Color("99aabb")
	var red=Color("ff331f")
	var h=[.575,.666,.729,.545,.65,.734,.751][type]
	var lamp=[.486,.559,.606,.445,.521,.573,.596][type]
	for s in [-1,1]:
		# Deep intake with inner radiator, sill and daylight signature.
		var w=[.49,.534,.545,.415,.524,.52,.562][type]
		var lip=[.38,.48,.506,.355,.422,.49,.52][type]
		ribbon(dark,true,s,0,w,.183,.203,lip-.183,lip-.233,.04,BLACK)
		ribbon(dark,true,s,0,w,.15,.169,.033,.039,.079,CARBON)
		ribbon(dark,true,s,w,.842,.169,.133,.037,.027,.074,Color("222936"))
		ribbon(dark,true,s,.568,.783,.225,.213,lamp-.28,lamp-.275,.049,BLACK)
		if full:
			for j in range(6):
				var p=.213+j*(lip-.245)/6
				ribbon(dark,true,s,0,w-.025,p,p,.006,.006,.046,Color("374452"))
			for j in range(3):
				ribbon(dark,true,s,.591,.77,.242+.05*j,.227+.051*j,.013,.016,.065,Color("536271"))
			for j in range(1,9):
				var x=w*j/9
				var p=_face(true,s*x,(lip+.193)*.5,.05)
				dark.box(p,Vector3(.006,(lip-.247)*.5,.004),chrome if type==1 else CARBON)
		ribbon(dark,true,s,.298,.792,lamp,lamp-.026,.055,.129,.052,BLACK)
		ribbon(headlights,true,s,.305,.794,lamp+.047,lamp+.087,.014,.02,.072,Color("e7faff"))
		for j in range(3):
			var x=.454+.099*j
			ribbon(headlights,true,s,x,x+.068,lamp+.009,lamp+.012,.023,.036,.071,Color("b3dfff"))
		ribbon(headlights,true,s,.764,.797,lamp+.071,lamp-.006,.018,.018,.082,Color("ffffff"))
		if full:
			# Recessed optics, chrome eyebrows and the separate DRL edge.
			ribbon(dark,true,s,.316,.784,lamp+.064,lamp+.113,.006,.009,.077,STEEL)
			if not type in [4,6]:
				var count=[2,3,1,2,1,4,1][type]
				for k in range(count):
					var x=.713-k*.087
					var p=_face(true,s*x,lamp+.036,.091)
					_ring(dark,p,.046,.038,Color("7895ad"))
					_ring(headlights,p-Z*.003,.036,.024,Color("cbebff"))
					_ring(headlights,p-Z*.008,.017,.0,Color("93b0db"))
			ribbon(dark,false,s,.242,.791,h-.069,h-.103,.008,.011,.087,Color("681621"))
			ribbon(lights,false,s,.247,.783,h-.06,h-.094,.009,.016,.089,red)
			for j in range(12):
				var x=.263+.042*j
				ribbon(dark,false,s,x,x+.012,h-.039,h-.026,.004,.009,.088,Color("ad2532"))
		if type==1:
			ribbon(dark,true,s,0,w+.01,lip,lip-.022,.015,.015,.066,chrome)
		if type==1:
			ribbon(dark,true,s,0,w,.178,.192,.019,.019,.082,chrome)
			ribbon(dark,true,s,.536,.557,.206,.487,.057,.012,.064,chrome)
		if type==2:
			ribbon(dark,true,s,0,.335,lamp+.002,lamp,.079,.052,.053,CARBON)
		# Slim high-level running light across the tailgate.
		if type==2: ribbon(lights,false,s,0,.51,h+.098,h+.098,.031,.031,.078,red)
		# Rear diffuser, mesh grille and inset reflector.
		ribbon(dark,false,s,0,.813,.146,.149,.195,.231,.053,Color("111a25"))
		ribbon(dark,false,s,.253,.751,.316,.363,.016,.026,.071,Color("444d5c"))
		ribbon(dark,false,s,.57,.75,.391,.415,.016,.02,.064,Color("a62119"))
		ribbon(dark,false,s,0,.805,h-.064,h-.096,.12,.177,.052,BLACK)
		if type==0:
			for j in range(2):
				ribbon(lights,false,s,.26,.78,h+.023-j*.059,h+.047-j*.105,.022,.032,.067,red)
			ribbon(lights,false,s,.721,.78,h-.054,h+.047,.023,.024,.072,red)
		elif type==1:
			for j in range(2):
				var p=_face(false,s*(.489+j*.159),h-.012,.094)
				_ring(lights,p,.068,.047,red)
				_ring(dark,p-Z*.003,.044,.04,Color("ff9156"))
			ribbon(lights,false,s,0,.404,h+.019,h+.018,.012,.018,.075,red)
		else:
			for j in range(3):
				var x=.53+.084*j
				ribbon(lights,false,s,x,x+.052,h-.071,h+.05,.055,.03,.074,red)
		if full:
			for j in range(3):
				var p=_face(false,s*(.277+j*.085 if type==2 else .055+j*.102),.147,.056)
				dark.quad(p,p+Z*.064,p+Z*.06+UP*.028,p+UP*.113,Color("353e4c"))
			ribbon(dark,false,s,0,.80,.146,.149,.015,.024,.081,Color("3d4552"))
			for j in range(3):
				ribbon(dark,false,s,.217,.482,.38+j*.018,.405+j*.017,.006,.006,.043,CARBON)
		var tip=outlet(s)
		_ring(dark,tip,.079,.061,chrome)
		_ring(dark,tip+Z*.001,.061,.052,Color("50453d"))
		if not full: continue
		# Rocker, panel joins and swept mirror pods.
		var p=Vector3((sections(0,s)[2].x+.022)*s,.159,0)
		dark.box(p,Vector3(.037,.034,.877),CARBON)
		var a=p-Z*.89+X*.041*s
		var b=p+Z*.878+X*.041*s
		shell.panel(a,b,b+UP*.138,a+UP*.031,color)
		dark.quad(a+X*s*.006,b+X*s*.006,b+UP*.014+X*s*.006,a+UP*.014+X*s*.006,STEEL if type==1 else BLACK)
		var m=Vector3(s*1.01, [.907,.958,1.038,.853,.926,.999,1.0][type],[-.722,-.526,-.805,-.82,-.58,-.665,-.55][type])
		dark.quad(m-X*s*.25-UP*.061,m-X*s*.25,m+UP*.02,m-UP*.015,CARBON)
		for i in range(12):
			var v=TAU*i/12
			var u=TAU*(i+1)/12
			var first=Vector3(cos(v)*.121,sin(v)*.055,0)
			var second=Vector3(cos(u)*.121,sin(u)*.055,0)
			shell.panel(m+first,m+second,m+second*.57-Z*.088,m+first*.57-Z*.088,color)
			dark.quad(m+first,m+second,m+second*.81+Z*.025,m+first*.81+Z*.025,CARBON)
			dark.quad(m+first*.81+Z*.025,m+second*.81+Z*.025,m+Z*.025,m+Z*.025,chrome)
			dark.quad(m+first*.57-Z*.088,m+second*.57-Z*.088,m-Z*.098,m-Z*.098,CARBON)
		var grip=sections(.45,s)[5]+X*s*.007
		dark.box(grip,Vector3(.012,.013,.085),CARBON)
		dark.box(grip+UP*.01+X*s*.009,Vector3(.006,.006,.066),chrome)
	# Original triple-slash emblem and cut-in registration panel.
	for front in [true,false]:
		var p=_face(front,0,lamp+.016 if front else h-.009,.079)
		for j in range(3):
			var q=p+X*(.044*j-.068)-UP*.028
			dark.quad(q,q+X*.023,q+X*.05+UP*.057,q+X*.027+UP*.057,STEEL)
	var tag=_face(false,0,.413,.062)
	dark.box(tag,Vector3(.188,.052,.009),BLACK)
	for j in range(5):
		var q=tag+X*(j*.051-.12)-UP*.028+Z*.01
		dark.quad(q,q+X*.024,q+X*.051+UP*.054,q+X*.027+UP*.054,Color("74e2d2"))
	_aero()

# Connect the selected mount to the actual loft, including the taller hatch.
func deck_at(x,z):
	var ring=sections(z,1)
	for k in range(14,5,-1):
		var a=ring[k]
		var b=ring[k+1]
		if a.x>=x: return lerp(b.y,a.y,(x-b.x)/max(.001,a.x-b.x))
	return ring[6].y

# A shaped beam in the YZ plane with finite thickness across the car.
func beam(a,b,r,depth,c):
	var x=X*r
	var z=(b-a).cross(X).normalized()*depth
	dark.panel(a-x-z,b-x-z,b+x-z,a+x-z,c.darkened(.24))
	dark.panel(a+x+z,b+x+z,b-x+z,a-x+z,c)
	for s in [-1,1]:
		var side=x*s
		dark.panel(a+side-z,a+side+z,b+side+z,b+side-z,c.lightened(.075))

func _aero():
	var id=kit.get("spoiler",0)
	if id==1: return
	if id==0 and type==1 and full:
		for s in [-1,1]:
			for i in range(12):
				var z=.09+i*.109
				var v=sections(z,s)[11]+UP*.009
				var w=sections(z+.109,s)[11]+UP*.009
				dark.quad(v,w,w+X*s*.014,v+X*s*.014,STEEL)
	var hatch=type==2
	if id in [3,4] or (id==0 and type in [1,5,6]):
		var kick=.105 if id==4 else (.029 if id==3 else .054)
		var span=sections(extent,1)[7].x*.91
		for side in [-1,1]:
			for i in range(9):
				var a=span*i/9
				var b=span*(i+1)/9
				var p=_face(false,side*a,deck_at(a,extent)-.012,-.08)
				var q=_face(false,side*b,deck_at(b,extent)-.012,-.08)
				var tip=Z*.146+UP*kick
				var root=UP*(.012+.25*kick)
				dark.quad(p,q,q+tip,p+tip,CARBON)
				dark.quad(p+root,q+root,q+tip+UP*.016,p+tip+UP*.016,Color("343b49"))
				dark.quad(p+tip,q+tip,q+tip+UP*.016,p+tip+UP*.016,BLACK)
				if i==8: dark.quad(q,q+root,q+tip+UP*.016,q+tip,CARBON)
		return
	# Span, mounting station, airfoil chord, vertical lift and sweep differ
	# between a riser, swan neck, bridge, twin plane and endurance wing.
	var span=[.957,0,.994,0,0,.818,.895,.972,.835,.866,.982,.757,.804,.943,1.024][id]
	var mount=[.54,0,.594,0,0,.44,.677,.509,.105,.656,.406,.567,.033,.599,.489][id]
	var chord=[.108,0,.144,0,0,.078,.098,.12,.112,.16,.116,.135,.117,.059,.181][id]
	var rise=[.206,0,.362,0,0,.11,.187,.313,.279,.146,.31,.192,.246,.173,.418][id]
	var sweep=[.107,0,0,0,0,.037,-.101,.043,.121,.005,.107,-.092,.135,.143,.014][id]
	var z=1.343 if hatch else extent-(.338 if id in [10,11] else .262)
	var h=deck_at(0,z)+rise
	if hatch: span*=.91
	var center=Vector3(0,h,z+.067)
	for s in [-1,1]:
		var base=Vector3(s*mount,deck_at(mount,z)-.041,z)
		var foot=base+UP*.031
		var top=center+X*s*(.457 if id==8 else mount)+Z*(sweep*pow(mount/span,2))
		if id==6: top.y+=.047
		if id==11: top.y-=.029
		var r=.052 if id in [9,11,12] else .019
		dark.box(foot,Vector3(r+.023,.017,.085),BLACK)
		if id==10:
			var hook=top+UP*.074-Z*.157
			beam(base,hook,r,.047,CARBON)
			beam(hook,top+UP*.017,r,.024,STEEL)
		else:
			beam(base,top+UP*.01,r,.093 if id in [9,11] else .047,CARBON)
			if full and id in [2,7,14]: beam(base+Z*.083,top-Z*.037,r*.72,.015,STEEL)
		for plane in range(2 if id==7 else 1):
			var origin=center-(UP*.108+Z*.031)*plane
			var edge=Z*chord+UP*chord*(.38 if id in [11,14] else .18)
			var p=origin
			for j in range(1,7):
				var t=j/6.0
				var tip=origin+X*s*span*t+(Z*sweep+UP*(.081 if id==6 else (-.054 if id==11 else .015)))*t*t
				dark.panel(p-edge,tip-edge,tip+edge,p+edge,Color("282e3b"))
				dark.panel(p+edge,tip+edge,tip+edge-UP*.019,p+edge-UP*.019,CARBON)
				dark.panel(p-edge,tip-edge,tip+edge-UP*.019,p+edge-UP*.019,BLACK)
				p=tip
			if plane or id in [5,6,8,9,12,13]: continue
			var fin=.088 if id in [0,2,10] else .139
			var a=p-edge-UP*fin*.64
			var b=p+edge-UP*fin
			dark.panel(a,b,b+UP*fin*1.77,a+UP*fin,CARBON)
			if full:
				a+=X*s*.002
				b+=X*s*.002
				dark.panel(a+UP*fin*.15,b+UP*fin*.33,b+UP*fin*.46,a+UP*fin*.28,color)
	if hatch: lights.box(center+Z*chord,Vector3(.214,.014,.013),Color("ff3421"))

func body_kit():
	var id=kit.get("body",0)
	if not id: return
	var width=[0,.054,.032,.086,.04,.06,.092,.044,.065,.035,.085,.061,.072,.056,.098][id]
	var depth=[0,.101,.064,.153,.092,.083,.148,.118,.089,.107,.143,.116,.155,.129,.161][id]
	var forks=[0,1,0,3,0,2,1,2,0,1,3,2,3,0,4][id]
	var fins=[0,3,2,5,3,4,3,2,4,2,5,3,6,4,6][id]
	var offset=C.KIT_OFFSET[id]*.001
	floor_limit=min(.120,.120+offset)
	var sill=sections(0,1)[2].x
	var bright=id in [1,4,7,9,11,12]
	var face=color if bright else Color("232c39")
	for s in [-1,1]:
		var nose=.143+offset
		var start=.236 if id in [7,12] else 0.0
		var span=sections(-extent,1)[4].x+.051
		# Profiled splitter with optional split centre and winglets.
		for i in range(6):
			var a=lerp(start,span,i/6.0)
			var b=lerp(start,span,(i+1)/6.0)
			var p=_face(true,s*a,nose+.024*a,depth)
			var q=_face(true,s*b,nose+.024*b,depth)
			dark.panel(p,q,q+Z*(depth+.029),p+Z*(depth+.029),face)
			dark.panel(p,q,q-UP*.023,p-UP*.023,CARBON)
			if i==5:
				var rise=.023+forks*.022
				dark.panel(q-UP*.023,q+Z*.218-UP*.018,q+Z*.184+UP*rise,q+UP*.019,face)
		for j in range(forks):
			var p=_face(true,s*(span-.138),.207+j*.048,depth-.019)
			var q=p+X*.165*s+UP*.031+Z*.056
			dark.panel(p,q,q+Z*.168+UP*.045,p+Z*.067,CARBON)
		# Sill taper ends before the tyre's swept envelope.
		var a=Vector3((sill+width)*s,.139+offset,-.854)
		var b=a+Z*1.711+UP*(.014+forks*.014)
		var lip=UP*(.025+width*.24)
		dark.panel(a,b,b+lip,a+lip,face)
		dark.panel(a+lip,b+lip,b+lip-X*s*.12,a+lip-X*s*.12,CARBON)
		if id in [3,5,8,10,13,14]:
			dark.panel(b-Z*.35,b+UP*.168,b+lip,b,Color("394357"))
			dark.panel(a,b,b-UP*.011,a-UP*.011,color)
		ribbon(dark,false,s,0,.783,.126+offset,.153,.027,.048,.115,face)
		for j in range(fins):
			var x=(.239+j*.068 if type==2 else .062+j*.075)*s
			var p=_face(false,x,.122+offset,.122+depth*.37)
			dark.panel(p,p+UP*(.082+.018*forks),p+UP*.033-Z*.304,p-Z*.302,CARBON)

func coachwork():
	for s in [-1,1]:
		for edge in [-.85,.782]:
			var a=sections(edge,s)
			var b=sections(edge+.009,s)
			for k in range(1,9):
				var push=X*s*.006
				dark.quad(a[k]+push,b[k]+push,b[k+1]+push,a[k+1]+push,Color("241e21"))
		for z in [-1.34,1.34]:
			var center=Vector3(s*1.005,AXLE,z)
			for i in range(36):
				var a=Z.rotated(-X,PI*i/36)
				var b=Z.rotated(-X,PI*(i+1)/36)
				var p=sections(z+a.z*ARCH,s)[1]
				var q=sections(z+b.z*ARCH,s)[1]
				p=Vector3(p.x+s*.034,center.y+max(0,a.y*ARCH_TOP),z+a.z*ARCH)
				q=Vector3(q.x+s*.034,center.y+max(0,b.y*ARCH_TOP),z+b.z*ARCH)
				var rim=.038 if type==2 else .017
				dark.quad(p,q,q+b*rim,p+a*rim,CARBON)
				dark.quad(p,q,q-X*s*.069,p-X*s*.069,BLACK)
		if type==2:
			var q=sections(.25,s)[15]+UP*.016
			dark.quad(q-Z*.177,q+Z*.183,q+Z*.183+X*s*.213,q-Z*.177+X*s*.213+UP*.055,CARBON)
			dark.quad(q-Z*.177,q-Z*.177+UP*.062,q-Z*.177+X*s*.213+UP*.055,q-Z*.177+X*s*.213,BLACK)
			var lamp=_face(true,s*.331,.424,.114)
			_ring(dark,lamp,.124,.097,CARBON)
			_ring(dark,lamp-Z*.017,.095,.077,Color("fef6ca"))
			_ring(dark,lamp-Z*.024,.074,.034,Color("818b93"))
			for j in range(20):
				var z=-2.05+j*.042
				var a=sections(z,s)[14]+UP*.01
				var b=sections(z+.042,s)[14]+UP*.01
				dark.quad(a,b,b+X*s*.136-UP*.007,a+X*s*.136-UP*.007,Color("28292c"))
			for j in range(3):
				var a=Vector3(s*.944,.243,-.78+.168*j)
				dark.quad(a,a+Z*.088,a+Z*.31+UP*.376,a+Z*.22+UP*.376,CARBON)
		if type==0:
			for j in range(4):
				var z=-1.762+j*.067
				var p=sections(z,s)[13]+UP*.009
				dark.box(p,Vector3(.107,.009,.019),CARBON)
			for j in range(3):
				var a=Vector3(s*.934,.32+.073*j,.369)
				dark.quad(a,a+Z*.403+X*s*.025+UP*.084,a+Z*.401+X*s*.025+UP*.139,a+UP*.012,BLACK)
	dark.box(Vector3(0,.802,.91),Vector3(.695,.035,.266),BLACK)

func _ring(batch,p,radius,inside,c):
	for i in range(20):
		var a=UP.rotated(Z,TAU*i/20)
		var b=UP.rotated(Z,TAU*(i+1)/20)
		batch.quad(p+a*radius,p+b*radius,p+b*inside,p+a*inside,c.darkened(0.24*(1-a.y)))
		if batch==dark: batch.panel(p+a*inside,p+b*inside,p,p,BLACK)
		# Projector barrels and tailpipe sleeves are opaque around the sides.
		if (batch==dark and radius>=.044) or (batch!=dark and radius>=.068):
			var back=p-Z*sign(p.z)*.169
			dark.panel(p+a*radius,p+b*radius,back+b*radius,back+a*radius,CARBON.lightened(.064*(a.y+1.0)))

func _cabin():
	for s in [-1,1]:
		for z in [-1.34,1.34]:
			var base=Vector3(s*.53,AXLE,z)
			for i in range(18):
				var arc=Z.rotated(-X,i*PI/18)*(ARCH+.012)
				var next=Z.rotated(-X,(i+1)*PI/18)*(ARCH+.012)
				arc.y*=(ARCH_TOP+.012)/(ARCH+.012)
				next.y*=(ARCH_TOP+.012)/(ARCH+.012)
				dark.quad(base,base+arc,base+next,base,BLACK)
				dark.quad(base+arc,base+next,base+next+X*s*.433,base+arc+X*s*.433,BLACK)
	dark.box(Vector3(0,0.602,0),Vector3(0.72,0.055,.872),CARBON)
	for s in [-1,1]:
		var p=Vector3(.39*s,.845+(SEAT[type]-1.09)*10*.056,.188)
		for r in [-1,1]:
			dark.box(p+X*.15*r,Vector3(.04,.166,.063),CARBON)
		dark.box(p-Z*.031,Vector3(.158,.145,.033),Color("262932"))
	if not full:
		# One far wheel batch on the road plane. Its pose stays independent
		# of the live body, even after changing stance without a rebuild.
		var tires=B.new()
		for s in [-1,1]:
			for z in [-1.34,1.34]:
				var base=Vector3(.883*s,AXLE,z)
				var edge=X*s*.13
				for j in range(14):
					var a=UP.rotated(X,j*TAU/14)*.347
					var b=UP.rotated(X,(j+1)*TAU/14)*.347
					tires.quad(base+a-edge,base+b-edge,base+b+edge,base+a+edge,BLACK)
					tires.quad(base+edge+a,base+edge+b,base+edge+b*.68,base+edge+a*.68,BLACK)
					tires.quad(base+edge,base+edge+b*.68,base+edge+a*.68,base+edge,STEEL.darkened(.47))
		far_tires=tires.emit(self,solid)
		far_tires.visible=false
		return
	var shift=[.0,.168,.07,-.068,.045,.097,.121][type]
	for s in [-1,1]:
		var base=Vector3(s*0.352,0.809+(SEAT[type]-1.09)*10*.066,0.237+shift)
		dark.box(base,Vector3(0.187,0.182,0.079),Color("382c29"))
		dark.box(base+UP*0.209,Vector3(0.113,0.073,0.061),BLACK)
		for dx in [-0.138,0.138]: dark.box(base+X*dx-Z*0.09,Vector3(0.011,0.185,0.022),color)

	dark.box(Vector3(0,0.815,-0.67+shift),Vector3(0.68,0.067,0.12),CARBON)

# Layered wheel with a recessed rotor and bevelled split spokes. Drive shaft along X.
func _tire(node,s,simple=false):
	var b=B.new()
	var n=20 if simple else 48
	var axis=X*s
	var rim=[Color("b7c8d0"),Color("dba967"),Color("eeeeea"),STEEL,Color("eacd9e"),STEEL,Color("606271")][type]
	if kit.get("rim",0): rim=Color(C.ACCENT[kit.rim])
	var ring=[.348,.35,.342,.317,.282,.254,.248,.238,.227,.223,.19,.08,.04]
	var offset=[-.11,.082,.111,.123,.121,.119,.128,.128,.122,.098,.099,.098,.12]
	var tone=[BLACK,Color("16171a"),Color("23242a"),Color("19191b"),Color("141416"),BLACK,rim,rim.darkened(.32),BLACK,CARBON,Color("626269"),Color("474948")]
	for i in range(n):
		var a=UP.rotated(X,i*TAU/n)
		var c=UP.rotated(X,(i+1)*TAU/n)
		for j in range(ring.size()-1):
			var p=axis*offset[j]
			var q=axis*offset[j+1]
			b.quad(a*ring[j]+p,c*ring[j]+p,c*ring[j+1]+q,a*ring[j+1]+q,tone[j].darkened(.12*(i%2) if j<2 else .0))
		var hub=axis*.144
		b.panel(hub+a*.049,hub+c*.049,hub,hub,CARBON)
		if simple: continue
		for rad in [.159,.172]:
			var drill=axis*.101+a*rad
			b.quad(drill-UP*.005,drill+Z*.005,drill+UP*.005,drill-Z*.005,BLACK)
		var lip=axis*.125
		b.quad(a*.303+lip,c*.303+lip,c*.301+lip,a*.301+lip,Color("35373c"))
		if i%3==0:
			var p=axis*.121
			var u=a.rotated(X,.06)
			b.quad(a*.346+p*.79,u*.346+p*.79,u*.35-p*.67,a*.35-p*.67,Color("15171c"))
	var style=kit.get("wheel",0)
	var spokes=[[5,9,6,8,5,10,6][type],4,7,12,3,5,6,9,8,5,10,6,7,4,16][style]
	for i in range(spokes):
		var a=UP.rotated(X,TAU*i/spokes)
		var tangent=axis.cross(a)
		var foot=axis*.133+a*.028
		var reach=[.122,.087,.127,.175,.108,.14,.092,.136,.174,.101,.125,.087,.15,.109,.18][style]
		var sweep=[.012 if type==1 else .0,0,.02,-.022,0,0,.059,-.044,.018,.024,0,-.026,.014,.053,0][style]
		var knee=axis*.141+a*reach+tangent*sweep
		var width=[[.034,.021,.029,.021,.038,.018,.041][type],.043,.024,.012,.073,.039,.024,.031,.028,.017,.013,.046,.02,.033,.011][style]
		var toe=tangent*width
		b.quad(foot-toe*.72,foot+toe*.72,knee+toe,knee-toe,rim.darkened(.23))
		var split=[[.235,.124,.075,.182,.083,.145,.021][type],.29,.095,.035,.168,.02,.13,.053,.044,.586,.336,.043,.293,.395,.022][style]
		for j in [-1,1]:
			var tip=a.rotated(axis,j*split+sweep*3.8)*.239+axis*.126
			var start=knee+toe*j
			var d=tangent*j*width*.52
			b.quad(knee,start,tip+d,tip-d,rim.darkened(.07 if j==1 else .32))
			b.quad(start,start-axis*.025,tip+d-axis*.019,tip+d,Color("383d41"))
			if not simple:
				b.quad(knee+axis*.003,start+axis*.003,tip+d+axis*.003,tip+axis*.003,rim)
				b.quad(start,tip+d,tip+d-tangent*j*.005,start-tangent*j*.005,STEEL)
		if simple: continue
		if style in [8,11,13]:
			var p=axis*.137
			var u=a.rotated(axis,TAU/spokes)
			var r=.185 if style==8 else (.126 if style==11 else .088)
			b.quad(p+a*r,p+u*r,p+u*(r+.023),p+a*(r+.023),rim)
	for i in range(5):
		var a=UP.rotated(X,i*TAU/5)
		var nut=a*.035+axis*.148
		b.quad(nut-UP*.009,nut+Z*.009,nut+UP*.009,nut-Z*.009,STEEL)
		b.quad(nut+axis*.002-UP*.005,nut+axis*.002+Z*.005,nut+axis*.002+UP*.005,nut+axis*.002-Z*.005,BLACK)
	if simple:
		b.st.set_material(solid)
		b.st.index()
		return b.st.commit()
	return b.emit(node,solid).mesh

const DISTANCE=[13,17,26,36,52]
func set_time(hour,tone,sun):
	dark_hour=hour>=2
	night_level=[0.0,0.0,.66,1.0][hour]
	preview(false)
	set_beacon(0.0)
	paint.set_shader_param("sun",sun)
	paint.set_shader_param("tint",tone)
	glass.set_shader_param("tint",tone)
	solid.albedo_color=Color(tone.x,tone.y,tone.z)
	projector.albedo_color=Color(1.6,1.55,1.3) if dark_hour else Color.white

# Raised Lake Argent paint follows the 320 strips in Valley. The wheel
# footprint straddles each lip, so blend across its width on approach.
# This is a suspension target only, never a physics or collision change.
func _verge_y(p):
	var t=R.angle(p)
	var x=R.lateral(p)
	var lane=abs(x)
	if lane<4.68: return R.floor_at(p)
	var sector=fposmod(t,TAU)*320.0/TAU
	var bend=fposmod(sector,80.0)
	var band=0.0
	if (x>0)==(sector<160):
		band=smoothstep(22.8,23.0,bend)*(1.0-smoothstep(49.0,49.2,bend))
	var dash=fposmod(sector+.2,6.0)
	var stripe=smoothstep(0.0,.2,dash)*(1.0-smoothstep(1.2,1.4,dash))
	var top=R.height(t,x)+max(.025*band,.022*stripe)
	return lerp(R.floor_at(p),top,smoothstep(4.68,4.875,lane))

func sync(v,eye,tier,advanced,rival=false,driver=null):
	full=eye.distance_to(v.pos)<(min(DISTANCE[tier],12+tier*2) if rival else DISTANCE[tier])+(2.0 if full else -1.0)
	if rival and full:
		var lower=v.pos.distance_squared_to(eye)>(81.0 if trim_wheels else 121.0)
		if lower!=trim_wheels:
			trim_wheels=lower
			for j in range(4): wheels[0][j].get_child(0).mesh=(compact if lower else rolling)[j%2]
	elif not rival and trim_wheels:
		trim_wheels=false
		for j in range(4): wheels[0][j].get_child(0).mesh=rolling[j%2]
	variants[0].visible=full
	variants[1].visible=not full
	if driver and not cabin:
		cabin=preload("res://cabin.gd").new()
		variants[0].add_child(cabin)
		cabin.build(type,SEAT[type])
	if cabin:
		cabin.visible=driver!=null
		if driver: cabin.sync(driver,v.steer)
	scars.visible=v.damage>0 and full
	reverse.visible=v.speed<-.1 and full
	if tier!=last_quality:
		last_quality=tier
		paint.set_shader_param("polish",[0.38,0.56,0.74,0.89,1.0][tier]*POLISH[pigment])
		paint.set_shader_param("advanced",advanced and tier>=2)
	translation=v.pos
	rotation.y=v.yaw
	body.rotation=Vector3(v.pitch+rake,0,v.roll)
	far_tires.visible=not full
	if not full:
		far_tires.rotation=Vector3(v.pitch,0,v.roll)
		shade.rotation=far_tires.rotation
		shade.translation.y=.077
	# Keep wheel travel along the inclined strut. Lifting the shell along
	# that same axis leaves all four world-space contact patches fixed.
	body.translation=UP*base_height
	if full:
		var peak=-1.0
		var strut=body.transform.basis.y
		var verge=smoothstep(2.0,3.6,abs(R.lateral(v.pos))) if road==R else 0.0
		for i in range(4):
			var w=wheels[0][i]
			var p=body.to_global(w.translation-UP*AXLE)
			var correction=((_verge_y(p) if verge>0 else road.floor_at(p))-p.y)*strut.y
			w.translation.y+=correction
			if abs(correction)>.012:
				p=body.to_global(w.translation-UP*AXLE)
				w.translation.y+=((_verge_y(p) if verge>0 else road.floor_at(p))-p.y)*strut.y
			contact[i]=w.translation.y-AXLE
			peak=max(peak,contact[i])
		var rise=max(0.0,peak-compression)
		# Long nose and diffuser overhangs can touch before the bump stops.
		if lowest_axle<0 or floor_limit<.12 or peak>.04 or verge>0:
			for end in [-1,1]:
				for side in [-1,1]:
					var p=body.to_global(Vector3(side*1.01,floor_limit,end*(extent+.20)))
					rise=max(rise,(road.floor_at(p)+.019+.038*verge-p.y)*strut.y)
		bump_lift=rise
		clearance_lift=stop_lift+rise
		body.translation+=strut*rise
		for i in range(4):
			var w=wheels[0][i]
			w.translation.y-=rise
			var turn=v.steer*v.lock_angle() if i<2 else 0.0
			w.rotation=Vector3(-v.wheel_radians,turn,0)
			brakes[i].visible=not rival
			if not rival:
				brakes[i].translation=w.translation
				brakes[i].rotation.y=turn
		# The contact shadow and light pool rest on the road, independently
		# of longitudinal dive, body roll and user ride height.
		var front=contact[0]+contact[1]
		var rear=contact[2]+contact[3]
		shade.rotation.x=v.pitch+rake+atan((front-rear)/5.36)
		shade.rotation.z=v.roll+atan((contact[1]+contact[3]-contact[0]-contact[2])/3.532)
		shade.translation.y=.028+base_height+(front+rear)*.25
	lens.albedo_color=Color(1.75,1.72,1.84) if v.brake else (Color(1.18,1.05,.89) if dark_hour else Color("d85b4c"))

func rgb(hex):
	var c=Color(hex)
	return Vector3(c.r,c.g,c.b)

# The lit footprint replaces the existing contact-shadow surface.
# One cached mesh at a time, including during a daylight preview.
class GroundPool:
	var visible=false
	var level=-1.0
	var normal
	var lit
	var material=ShaderMaterial.new()

func underglow():
	glow=GroundPool.new()
	glow.normal=shade.mesh
	glow.material.shader=preload("res://glow.shader")
	glow.material.set_shader_param("footprint",preload("res://art/footprint.png"))
	glow.material.set_shader_param("hue",rgb(C.NEON[kit.neon]))
	var b=B.new()
	var a=X*(1.62 if kit.get("body",0)==0 else 1.65)
	var z=Z*(extent+.80)
	b.quad(-a-z,a-z,a+z,-a+z,Color.white)
	b.st.set_material(glow.material)
	b.st.index()
	glow.lit=b.st.commit()
	preview(false)

func preview(active):
	if not glow: return
	var level=1.0 if active else night_level
	if glow.level==level: return
	glow.level=level
	glow.visible=level>0
	if glow.visible: glow.material.set_shader_param("level",level)
	shade.mesh=glow.lit if glow.visible else glow.normal

func _brake(parent,side):
	var b=B.new()
	var axis=X*side
	var tint=Color(C.ACCENT[kit.caliper]) if kit.get("caliper",0) else Color("ce391a")
	# The caliper is captive between rotor (.099) and spoke (.107+).
	for i in range(8):
		var a=Z.rotated(X,-.54+i*.135)
		var c=Z.rotated(X,-.54+(i+1)*.135)
		var p=axis*.106
		var inner=.155 if i in [0,7] else .129
		b.quad(p+a*inner,p+a*.211,p+c*.211,p+c*inner,tint.lightened(.15 if i in [1,6] else .0))
		b.quad(p+a*.211,p-axis*.041+a*.211,p-axis*.041+c*.211,p+c*.211,tint.darkened(.23))
		if i in [2,3,4,5]:
			p+=axis*.001
			b.quad(p+a*.181,p+a*.187,p+c*.187,p+c*.181,STEEL)
	return b.emit(parent,solid)

func identity():
	body_kit()
	for d in [-1,1]:
		match type:
			3:
				var q=Vector3(d*.973,.27,.22)
				dark.quad(q,q+UP*.26+Z*.19,q+UP*.42+Z*.74,q+Z*.46,BLACK)
				for j in range(3): ribbon(headlights,true,d,.53+.091*j,.59+.091*j,.48,.62,.017,.029,.099,Color("d7fffc"))
				ribbon(lights,false,d,0,.74,.612,.587,.019,.033,.083,Color.red)
			4:
				for j in range(2):
					var q=_face(true,d*(.47+j*.19),.556,.106)
					_ring(dark,q,.102,.083,BLACK)
					_ring(headlights,q-Z*.009,.082,.059,Color("fff1c8"))
					_ring(lights,_face(false,d*(.42+j*.173),.633,.105),.078,.04,Color.red)
				for j in range(5):
					dark.box(Vector3(d*1.026,.432+.062*j,.57+.047*j),Vector3(.02,.016,.12),BLACK)
			5:
				var ring=sections(.27,d)
				for j in range(1,9):
					var q=ring[j]+X*.008*d
					var u=ring[j+1]+X*.008*d
					dark.quad(q,u,u+Z*.014,q+Z*.014,BLACK)
				for w in [.09,.713]: dark.box(Vector3(d*.94,.717,w),Vector3(.012,.018,.09),STEEL)
				ribbon(lights,false,d,.16,.76,.76,.741,.018,.035,.09,Color("ff1d13"))
			6:
				for j in range(16):
					var q=sections(-2.18+j*.077,d)[14]+UP*.012
					var u=sections(-2.103+j*.077,d)[14]+UP*.012
					dark.quad(q,u,u+X*d*.15,q+X*d*.15,CARBON)
				ribbon(dark,true,d,0,.69,.487,.501,.129,.123,.09,BLACK)
				_ring(headlights,_face(true,d*.568,.552,.119),.097,.068,Color("fff8d5"))
				dark.box(Vector3(.12*d,.876,-1.4),Vector3(.128,.048,.24),CARBON)

func cockpit():
	var scratch=B.new()
	var lamp=B.new()
	for d in [-1,1]:
		for j in range(5):
			var a=_face(false,d*(.51+.014*j),.293+j*.017,.115)
			var u=_face(false,d*.77,.324+j*.014,.116)
			scratch.quad(a,u,u+UP*.008,a+UP*.004,STEEL)
		lamp.box(Vector3(.38*d,.456,extent+.096),Vector3(.06,.023,.01),Color.white)
	scars=scratch.emit(variants[0],solid)
	reverse=lamp.emit(variants[0],projector)

const FONT=[31599,11415,29671,29647,23497,31183,31215,29257,31727,31695,23533,27566,31015,27438,31271,31268,31087,23533,29847,4686,23213,18727,24557,24429,31599,31716,31611,31661,31183,29842,23407,23378,23549,23213,23186,29351]
func plate(label):
	var frame=B.new()
	var center=Z*(extent+.115)+UP*.466
	frame.box(center,Vector3(.244,.063,.006),Color("152534"))
	for j in range(label.length()):
		var n="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ".find(label[j])
		if n<0: continue
		for k in range(15):
			if FONT[n]&(1<<(14-k)):
				var q=center+Z*.008+X*((j-label.length()*.5)*.061+.015*(k%3+1))+UP*(2-k/3)*.017
				frame.quad(q,q+X*.014,q+X*.014+UP*.016,q+UP*.016,Color.white)
	frame.emit(variants[0],solid)
