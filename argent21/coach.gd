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

const EXTENTS=[2.221,2.343,2.066,2.305,2.192,2.386,2.451]
const PALETTE=["f13e12","086881","f3cb13","19d3ac","8b58e9","2364bf","b42c33"]
const ACCENT=["c8d1dc","252835","cc8149","e82d25","e9cf43","23ded3"]
const SEAT=[1.089,1.166,1.237,1.016,1.112,1.208,1.157]
var kit={}
var steering
var scars
var reverse
var road=R
func build(which,style={}):
	kit=style.duplicate(true)
	type=which
	color=kit.get("paint",Color(PALETTE[type]))
	extent=EXTENTS[type]
	add_child(body)
	paint.shader=preload("res://coach.shader")
	paint.set_shader_param("landscape",SKY)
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
	body.translation.y=kit.get("height",0)*.032
	glass.set_shader_param("smoke",kit.get("tint",0)*.102)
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
	var opening=.386*.386-pow(a-1.34,2)
	var lower=.34+sqrt(opening) if opening>0 else .148+.042*end
	var width=[.926,.946,.908,.97,.964,.941,.986][type]+.074*fender-.105*end
	var crown=[.751,.806,.876,.712,.786,.855,.881][type]+.038*z+.105*fender-.092*end
	var cabin=_curve([-1.32,-1.09,-1.39,-1.59,-1.07,-1.28,-.997][type],[-.09,.21,-.22,-.18,.016,-.102,.17][type],z)
	cabin*=1-_curve([.32,.79,1.31,.23,.58,.924,.527][type],[1.55,2.12,2.06,1.38,1.58,1.84,1.73][type],z)
	var deck=[.764,.841,.867,.712,.799,.858,.906][type]+.043*z+.024*fender-.097*end
	var roof=lerp(deck,[1.235,1.342,1.485,1.164,1.298,1.46,1.342][type]-.044*z*z,cabin)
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
		var bevel=pow(a/extent,9)*pow(xy.x,3)*(.264 if z<0 else .185)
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
				if k==2: tint=tint.darkened(.27)
				if k==5: tint=tint.lightened(.084)
				for l in [0,1,2,0,2,3]:
					var u=j+int(l==1 or l==2)
					var v=k+int(l>=2)
					mesh.vertex(rings[u][v],Vector2.ZERO,tint,normals[u][v])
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
					shell.vertex(v,Vector2.ZERO,color,Vector3(v.x*.31,(v.y-.42)*.41,sign(p.z)).normalized())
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
		batch.panel(a,b,b+UP*lerp(w1,w2,hi),a+UP*lerp(w1,w2,lo),c)

func _fascia():
	dark.box(Vector3(0,.146,0),Vector3(.815,.023,extent-.097),BLACK)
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
		var p=Vector3(.957*s,.159,0)
		dark.box(p,Vector3(.037,.034,.937),CARBON)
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

func _aero():
	if kit.get("spoiler",0)==1: return
	if kit.get("spoiler",0)==2:
		var h=1.59 if type==2 else 1.22
		for d in [-1,1]:
			dark.box(Vector3(.59*d,h-.184,extent-.43),Vector3(.026,.194,.065),STEEL)
			dark.box(Vector3(d,h,extent-.43),Vector3(.016,.081,.148),CARBON)
		dark.box(Vector3(0,h,extent-.43),Vector3(1,.026,.148),BLACK)
		return
	if type in [5,6]:
		dark.box(Vector3(0,.932,extent-.12),Vector3(.82,.035,.103),CARBON)
		return
	if type==1:
		for s in [-1,1]:
			ribbon(shell,false,s,0,.759,.852,.806,.022,.012,.023,color)
			ribbon(dark,false,s,0,.76,.844,.798,.009,.012,.029,CARBON)
			if full:
				for i in range(12):
					var z=.09+i*.109
					var v=sections(z,s)[11]+UP*.009
					var w=sections(z+.109,s)[11]+UP*.009
					dark.quad(v,w,w+X*s*.014,v+X*s*.014,STEEL)
		return
	var rally=type==2
	var base=Vector3(0,1.501 if rally else 1.053,1.491 if rally else 1.936)
	var span=.772 if rally else .964
	for s in [-1,1]:
		var root=base+X*s*span*(.81 if rally else .59)+Z*.062
		dark.box(root-UP*.102,Vector3(.021,.133,.066),BLACK)
		var end=base+X*s*span+Z*.126+UP*.038
		var axis=Z*.109+UP*.021
		dark.quad(base-axis,end-axis,end+axis,base+axis,CARBON)
		dark.quad(base+axis,end+axis,end+axis+UP*.023,base+axis+UP*.023,Color("3a4659"))
		dark.quad(end-axis-UP*.067,end+axis-UP*.049,end+axis+UP*.069,end-axis+UP*.032,BLACK)
		if rally and s==1:
			lights.box(base+Z*.122,Vector3(.214,.013,.009),Color("ff3421"))
		elif full and not rally:
			for i in range(4):
				var z=.859+i*.131
				var q=sections(z,s)[15]+UP*.011
				dark.box(q+X*s*.249,Vector3(.249,.012,.031),CARBON)

func coachwork():
	for s in [-1,1]:
		for edge in [-.85,.782]:
			var a=sections(edge,s)
			var b=sections(edge+.009,s)
			for k in range(1,9):
				var push=X*s*.006
				dark.quad(a[k]+push,b[k]+push,b[k+1]+push,a[k+1]+push,Color("241e21"))
		for z in [-1.34,1.34]:
			var center=Vector3(s*1.005,.34,z)
			for i in range(36):
				var a=Z.rotated(-X,PI*i/36)
				var b=Z.rotated(-X,PI*(i+1)/36)
				var p=sections(z+a.z*.39,s)[1]
				var q=sections(z+b.z*.39,s)[1]
				p=Vector3(p.x+s*.034,center.y+max(0,a.y*.389),z+a.z*.389)
				q=Vector3(q.x+s*.034,center.y+max(0,b.y*.389),z+b.z*.389)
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
	# Instrument binnacle, console, rear shelf, seats and steering.
	var dash=Vector3(0,.84+(SEAT[type]-1.09)*10*.045,-.427)
	dark.box(dash,Vector3(.117,.071,.025),BLACK)
	dark.box(dash+Z*.029,Vector3(.099,.053,.004),Color("367790"))
	dark.box(dash-X*.353,Vector3(.148,.05,.089),CARBON)
	dark.box(Vector3(0,.802,.91),Vector3(.695,.035,.266),BLACK)

func _ring(batch,p,radius,inside,c):
	for i in range(20):
		var a=UP.rotated(Z,TAU*i/20)
		var b=UP.rotated(Z,TAU*(i+1)/20)
		batch.quad(p+a*radius,p+b*radius,p+b*inside,p+a*inside,c.darkened(0.24*(1-a.y)))
		if batch==dark: batch.quad(p+a*inside,p+b*inside,p,p,BLACK)

func _cabin():
	for s in [-1,1]:
		for z in [-1.34,1.34]:
			var base=Vector3(s*0.768,0.345,z)
			for i in range(18):
				var arc=Z.rotated(-X,i*PI/18)*0.409
				var next=Z.rotated(-X,(i+1)*PI/18)*0.409
				dark.quad(base,base+arc,base+next,base,BLACK)
				dark.quad(base+arc,base+next,base+next+X*s*0.188,base+arc+X*s*0.188,BLACK)
	dark.box(Vector3(0,0.677,0),Vector3(0.72,0.055,1.18),CARBON)
	for s in [-1,1]:
		for z in [-1.34,1.34]:
			dark.box(Vector3(.992*s,.39,z+.131),Vector3(.005,.074,.044),Color(ACCENT[kit.caliper-1]) if kit.get("caliper",0) else Color("ce391a"))
		var p=Vector3(.39*s,.845+(SEAT[type]-1.09)*10*.056,.188)
		for r in [-1,1]:
			dark.box(p+X*.15*r,Vector3(.04,.166,.063),CARBON)
		dark.box(p-Z*.031,Vector3(.158,.145,.033),Color("262932"))
	if not full:
		for s in [-1,1]:
			for z in [-1.34,1.34]:
				var base=Vector3(.88*s,.35,z)
				var edge=X*s*.13
				for j in range(14):
					var a=UP.rotated(X,j*TAU/14)*.347
					var b=UP.rotated(X,(j+1)*TAU/14)*.347
					dark.quad(base+a-edge,base+b-edge,base+b+edge,base+a+edge,BLACK)
					dark.quad(base+edge+a,base+edge+b,base+edge+b*.68,base+edge+a*.68,BLACK)
					dark.quad(base+edge,base+edge+b*.68,base+edge+a*.68,base+edge,STEEL.darkened(.47))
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
	if kit.get("rim",0): rim=Color(ACCENT[kit.rim-1])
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
	var spokes=[5,9,6,8,5,10,6][type]
	if kit.get("wheel",0): spokes=[0,4,7,12][kit.wheel]
	for i in range(spokes):
		var a=UP.rotated(X,TAU*i/spokes)
		var tangent=axis.cross(a)
		var foot=axis*.133+a*.028
		var knee=axis*.141+a*.122+tangent*(.012 if type==1 else .0)
		var width=[.034,.021,.029,.021,.038,.018,.041][type]
		var toe=tangent*width
		b.quad(foot-toe*.72,foot+toe*.72,knee+toe,knee-toe,rim.darkened(.23))
		for j in [-1,1]:
			var tip=a.rotated(axis,j*[.235,.124,.075,.182,.083,.145,.021][type])*.239+axis*.126
			var start=knee+toe*j
			var d=tangent*j*width*.52
			b.quad(knee,start,tip+d,tip-d,rim.darkened(.07 if j==1 else .32))
			b.quad(start,start-axis*.025,tip+d-axis*.019,tip+d,Color("383d41"))
			if full:
				b.quad(knee+axis*.003,start+axis*.003,tip+d+axis*.003,tip+axis*.003,rim)
				b.quad(start,tip+d,tip+d-tangent*j*.005,start-tangent*j*.005,STEEL)
		var nut=a*.058+axis*.146
		b.quad(nut-UP*.01,nut+Z*.01,nut+UP*.01,nut-Z*.01,BLACK)
	if simple:
		b.st.set_material(solid)
		b.st.index()
		return b.st.commit()
	return b.emit(node,solid).mesh

const DISTANCE=[13,17,26,36,52]
func set_time(hour,tone,sun):
	dark_hour=hour>=2
	paint.set_shader_param("beacon",0.0)
	paint.set_shader_param("sun",sun)
	paint.set_shader_param("tint",tone)
	glass.set_shader_param("tint",tone)
	solid.albedo_color=Color(tone.x,tone.y,tone.z)
	projector.albedo_color=Color(1.6,1.55,1.3) if dark_hour else Color.white

func sync(v,eye,tier,advanced,rival=false):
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
	steering.rotation.z=v.steer*2.17
	scars.visible=v.damage>0 and full
	reverse.visible=v.speed<-.1 and full
	if tier!=last_quality:
		last_quality=tier
		paint.set_shader_param("polish",[0.38,0.56,0.74,0.89,1.0][tier]*[1.0,1.26,.24][kit.get("finish",0)])
		paint.set_shader_param("advanced",advanced and tier>=2)
	translation=v.pos
	rotation.y=v.yaw
	body.rotation=Vector3(v.pitch,0,v.roll)
	shade.rotation=body.rotation
	shade.translation.y=0.077
	for i in range(4 if full else 0):
		var w=wheels[0][i]
		var p=body.to_global(w.translation)
		w.translation.y+=road.floor_at(p)+0.35-p.y
		w.rotation=Vector3(-v.wheel_radians,v.steer*v.lock_angle() if i<2 else 0.0,0)
	lens.albedo_color=Color(1.6,4.2,3.4) if v.brake else (Color(1.18,1.05,.89) if dark_hour else Color("d85b4c"))

func identity():
	for d in [-1,1]:
		if kit.get("body",0):
			dark.box(Vector3(d*1.0,.145,0),Vector3(.066,.042,.884),CARBON)
			shell.box(Vector3(d*.54,.147,-extent+.026),Vector3(.44,.027,.103),color)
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
	var h=SEAT[type]
	var dash=B.new()
	dash.box(Vector3(0,h-.257,-.586),Vector3(.722,.065,.146),CARBON)
	dash.box(Vector3(-.33,h-.185,-.534),Vector3(.232,.08,.064),BLACK)
	for i in range(18): dash.box(Vector3(-.505+i*.02,h-.19,-.467),Vector3(.007,.019+i*.001,.003),Color("57e3e1") if i<14 else Color("ff7139"))
	for i in range(3): dash.box(Vector3(.23+i*.115,h-.23,-.429),Vector3(.043,.025,.015),STEEL)
	dash.emit(variants[0],solid)
	steering=Spatial.new()
	variants[0].add_child(steering)
	steering.translation=Vector3(-.325,h-.226,-.325)
	var disk=B.new()
	_ring(disk,Vector3.ZERO,.162,.135,Color("252a32"))
	disk.box(Vector3.ZERO,Vector3(.066,.043,.018),CARBON)
	disk.box(UP*.146,Vector3(.01,.015,.006),Color("fc7032"))
	for j in range(3):
		var v=Vector3.DOWN.rotated(Z,j*2.09)
		var w=v.cross(Z)*.016
		disk.quad(w,v*.15+w,v*.15-w,-w,STEEL)
	disk.emit(steering,solid)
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
