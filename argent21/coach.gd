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
var detail
var shade
var full=true
var last_quality=-1
var extent=2.22

func build(which):
	type=which
	color=[Color("f13e12"),Color("086881"),Color("f3cb13")][type]
	extent=[2.221,2.343,2.066][type]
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
		_cabin()
		shell.emit(detail,paint).cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		windows.emit(detail,glass)
		dark.emit(detail,solid)
		lights.emit(detail,lens)
		headlights.emit(detail,projector)
		var wheelset=[]
		for z in [-1.34,1.34]:
			for side in [-1,1]:
				var wheel=Spatial.new()
				detail.add_child(wheel)
				wheel.translation=Vector3(side*0.883,0.352,z)
				_tire(wheel,side)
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
	var width=[.926,.946,.908][type]+.074*fender-.105*end
	var crown=[.751,.806,.876][type]+.038*z+.105*fender-.092*end
	var cabin=_curve([-1.32,-1.09,-1.39][type],[-.09,.21,-.22][type],z)
	cabin*=1-_curve([.32,.79,1.31][type],[1.55,2.12,2.06][type],z)
	var deck=[.764,.841,.867][type]+.043*z+.024*fender-.097*end
	var roof=lerp(deck,[1.235,1.342,1.485][type]-.044*z*z,cabin)
	var waist=lerp(.738,[.613,.639,.686][type],cabin)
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
			var front=[-1.07,-.84,-1.14][type]
			var rear=[1.12,1.56,1.66][type]
			var pillar=[.48,.54,.39][type]
			for k in range(15):
				var sideglass=k==9 and z>front and z<rear
				var top=k>=12 and ((z>front-.09 and z<[-.18,.12,-.29][type]) or (z>[.46,.88,1.38][type] and z<[1.38,1.89,1.95][type]))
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
	var h=[.575,.666,.729][type]
	var lamp=[.486,.559,.606][type]
	for s in [-1,1]:
		# Deep intake with inner radiator, sill and daylight signature.
		var w=[.49,.534,.545][type]
		var lip=[.38,.48,.506][type]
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
		var tip=_face(false,s*(.132 if type==2 else .624),.249,.112)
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
		var m=Vector3(s*1.01, [.907,.958,1.038][type],[-.722,-.526,-.805][type])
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
	var dash=Vector3(0,.84+type*.045,-.427)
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
			dark.box(Vector3(.992*s,.39,z+.131),Vector3(.005,.074,.044),Color("ce391a"))
		var p=Vector3(.39*s,.845+type*.056,.188)
		for r in [-1,1]:
			dark.box(p+X*.15*r,Vector3(.04,.166,.063),CARBON)
		dark.box(p-Z*.031,Vector3(.158,.145,.033),Color("262932"))
	if not full: return
	var shift=[.0,.168,.07][type]
	for s in [-1,1]:
		var base=Vector3(s*0.352,0.809+type*.066,0.237+shift)
		dark.box(base,Vector3(0.187,0.182,0.079),Color("382c29"))
		dark.box(base+UP*0.209,Vector3(0.113,0.073,0.061),BLACK)
		for dx in [-0.138,0.138]: dark.box(base+X*dx-Z*0.09,Vector3(0.011,0.185,0.022),color)
	_ring(dark,Vector3(-0.352,0.925,-0.46+shift),0.148,0.122,BLACK)
	dark.box(Vector3(0,0.815,-0.67+shift),Vector3(0.68,0.067,0.12),CARBON)

# Layered wheel with a recessed rotor and bevelled split spokes. Drive shaft along X.
func _tire(node,s):
	var b=B.new()
	var n=48 if full else 16
	var axis=X*s
	var rim=[Color("b7c8d0"),Color("dba967"),Color("eeeeea")][type]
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
		b.quad(hub+a*.049,hub+c*.049,hub,hub,CARBON)
		if not full: continue
		for rad in [.159,.172]:
			var drill=axis*.101+a*rad
			b.quad(drill-UP*.005,drill+Z*.005,drill+UP*.005,drill-Z*.005,BLACK)
		var lip=axis*.125
		b.quad(a*.303+lip,c*.303+lip,c*.301+lip,a*.301+lip,Color("35373c"))
		if i%3==0:
			var p=axis*.121
			var u=a.rotated(X,.06)
			b.quad(a*.346+p*.79,u*.346+p*.79,u*.35-p*.67,a*.35-p*.67,Color("15171c"))
	var spokes=[5,9,6][type]
	for i in range(spokes):
		var a=UP.rotated(X,TAU*i/spokes)
		var tangent=axis.cross(a)
		var foot=axis*.133+a*.028
		var knee=axis*.141+a*.122+tangent*(.012 if type==1 else .0)
		var width=[.034,.021,.029][type]
		var toe=tangent*width
		b.quad(foot-toe*.72,foot+toe*.72,knee+toe,knee-toe,rim.darkened(.23))
		for j in [-1,1]:
			var tip=a.rotated(axis,j*[.235,.124,.075][type])*.239+axis*.126
			var start=knee+toe*j
			var d=tangent*j*width*.52
			b.quad(knee,start,tip+d,tip-d,rim.darkened(.07 if j==1 else .32))
			b.quad(start,start-axis*.025,tip+d-axis*.019,tip+d,Color("383d41"))
			if full:
				b.quad(knee+axis*.003,start+axis*.003,tip+d+axis*.003,tip+axis*.003,rim)
				b.quad(start,tip+d,tip+d-tangent*j*.005,start-tangent*j*.005,STEEL)
		var nut=a*.058+axis*.146
		b.quad(nut-UP*.01,nut+Z*.01,nut+UP*.01,nut-Z*.01,BLACK)
	b.emit(node,solid)

const DISTANCE=[13,17,26,36,52]
func set_time(hour,tone,sun):
	dark_hour=hour>=2
	paint.set_shader_param("beacon",0.0)
	paint.set_shader_param("sun",sun)
	paint.set_shader_param("tint",tone)
	glass.set_shader_param("tint",tone)
	solid.albedo_color=Color(tone.x,tone.y,tone.z)
	projector.albedo_color=Color(1.6,1.55,1.3) if dark_hour else Color.white

func sync(v,eye,tier,advanced):
	full=eye.distance_to(v.pos)<DISTANCE[tier]+(2.0 if full else -1.0)
	variants[0].visible=full
	variants[1].visible=not full
	if tier!=last_quality:
		last_quality=tier
		paint.set_shader_param("polish",[0.38,0.56,0.74,0.89,1.0][tier])
		paint.set_shader_param("advanced",advanced and tier>=2)
	translation=v.pos
	rotation.y=v.yaw
	body.rotation=Vector3(v.pitch,0,v.roll)
	shade.rotation=body.rotation
	shade.translation.y=0.077
	for i in range(4):
		var w=wheels[0 if full else 1][i]
		var p=body.to_global(w.translation)
		w.translation.y+=R.floor_at(p)+0.35-p.y
		w.rotation=Vector3(-v.wheel_radians,v.steer*v.lock_angle() if i<2 else 0.0,0)
	lens.albedo_color=Color(1.6,4.2,3.4) if v.brake else (Color(1.18,1.05,.89) if dark_hour else Color("d85b4c"))
