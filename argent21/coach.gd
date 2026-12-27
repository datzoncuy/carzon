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
var wheels=[]
var detail
var shade
var full=true
var calipers=[]
var extent=2.22

func build(which):
	type=which
	color=[Color("f3581d"),Color("147880")][type]
	extent=[2.18,2.36][type]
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
		_loft()
		_fascia()
		if full: coachwork()
		_cabin()
		shell.emit(detail,paint).cast_shadow=GeometryInstance.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		windows.emit(detail,glass)
		dark.emit(detail,solid)
		lights.emit(detail,lens)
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
	shadow.quad(Vector3(-1.62,0,-3.28),Vector3(1.62,0,-3.28),Vector3(1.62,0,3.28),Vector3(-1.62,0,3.28),Color.white)
	var mat=B.flat(preload("res://art/shade.png"))
	mat.flags_transparent=true
	shade=shadow.emit(self,mat)
	full=true

func _curve(a,b,z):
	var f=clamp((z-a)/(b-a),0.0,1.0)
	return f*f*(3-2*f)

# Longitudinal crown and shoulder with a continuously varying glasshouse.
func sections(z,side):
	var a=abs(z)
	var end=pow(a/extent,8)
	var fender=exp(-pow((a-1.34)/0.54,2))
	var belt=0.744+fender*0.128+0.031*z+type*(0.055+0.029*z)
	var width=(0.91+fender*0.087+0.02*type-0.112*end)
	var opening=0.404*0.404-pow(a-1.34,2)
	var lower=0.345+sqrt(opening) if opening>0 else 0.155+0.028*end
	var cabin=_curve(-1.28+0.29*type,-0.12+type*0.32,z)*(1-_curve(0.18+0.53*type,1.6+0.25*type,z))
	var roof=0.802+0.058*type+0.025*z+0.035*fender+([0.466,0.527][type])*cabin-end*(0.168-0.04*type)
	if type==1:
		cabin=_curve(-0.94,0.18,z)*(1-_curve(1.14,2.11,z))
		roof=0.89+0.047*z+0.037*fender+0.545*cabin-0.13*end
	else:
		roof-=0.052*cabin
	var crown=belt-0.126*end
	var waist=0.63+type*.065+0.131*(1-cabin)
	var line=[Vector2(width*0.845,lower),Vector2(width*0.973,lower),Vector2(width,lerp(lower,crown,0.20)),Vector2(width*0.984,lerp(lower,crown,0.5)),Vector2(width*1.002,lerp(lower,crown,0.79)),Vector2(width,crown-0.044),Vector2(width*0.985,crown-0.005),Vector2(width*0.951,crown+0.025),Vector2(width*0.884,crown+0.044),Vector2(width*0.848,lerp(crown,roof,0.13)+0.042),Vector2(waist+0.045,lerp(crown,roof,0.86)),Vector2(waist,roof-0.035),Vector2(waist*0.905,roof-0.012),Vector2(waist*0.61,roof+0.014),Vector2(waist*0.31,roof+0.027),Vector2(0,roof+0.031)]
	var result=[]
	for xy in line:
		var bevel=pow(a/extent,10)*pow(abs(xy.x),4)*(0.225 if z<0 else 0.14)
		result.append(Vector3(side*xy.x,xy.y,z-sign(z)*bevel))
	return result

func _loft():
	var n=140 if full else 40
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
			for k in range(15):
				var glazed=(k==9 and z>-1.02+0.29*type and z<1.08+0.64*type and abs(z-0.43-0.34*type)>0.055)
				glazed=glazed or (k>=12 and ((z> -1.12+0.29*type and z< -0.235+0.32*type) or (z>0.40+0.88*type and z<1.48+0.54*type)))
				var mesh=windows if glazed else shell
				var tint=color
				if k==0 or (k>=11 and z> -0.25+0.32*type and z<0.45+0.49*type and type==0): tint=CARBON
				if k==2: tint=tint.darkened(0.16)
				if k==5: tint=tint.lightened(0.11)
				for l in [0,1,2,0,2,3]:
					var u=j+int(l==1 or l==2)
					var v=k+int(l>=2)
					mesh.vertex(rings[u][v],Vector2.ZERO,tint,normals[u][v])
		for j in [0,n]:
			var points=rings[j]
			for k in range(15):
				var p=points[k]
				var q=points[k+1]
				var center=Vector3(0,0.35,sign(p.z)*extent)
				shell.panel(p,q,center,center,color)
			shell.panel(points[0],Vector3(0,0.16,points[0].z),Vector3(0,0.35,points[0].z),points[0],CARBON)

func _fascia():
	var back=Z*(extent+0.006)
	var front=-back
	var h=0.614+0.138*type
	dark.box(back+UP*h,Vector3(0.783,0.094,0.016),BLACK)
	dark.box(back+UP*0.287,Vector3(0.785,0.122,0.028),CARBON)
	var intake=0.444 if type==0 else 0.494
	dark.quad(front-X*(intake+0.06)+UP*0.166,front+X*(intake+0.06)+UP*0.166,front+X*intake+UP*0.449,front-X*intake+UP*0.449,BLACK)
	dark.box(front+UP*0.151,Vector3(0.60,0.018,0.062),CARBON)
	for s in [-1,1]:
		var corner=front+X*s*0.59+UP*0.151
		dark.quad(corner-Z*0.06,corner+Z*0.09,corner+X*s*0.234+Z*0.211,corner+X*s*0.232+Z*0.063,CARBON)
		var vent=front+X*s*0.638+UP*0.22
		dark.quad(vent-X*s*0.096,vent+X*s*0.132+Z*0.061,vent+X*s*0.151+UP*0.176+Z*0.061,vent-X*s*0.036+UP*0.176,BLACK)
		for row in range(3):
			var l=vent+UP*(0.041+row*0.047)-Z*0.006
			dark.quad(l,l+UP*0.008,l+X*s*0.12+Z*0.042+UP*0.008,l+X*s*0.12+Z*0.042,Color("556373"))
	dark.box(Vector3(0,0.14,0),Vector3(0.824,0.026,extent),BLACK)
	if type==0:
		for j in range(7):
			dark.box(front+UP*(0.201+j*0.035)-Z*0.006,Vector3(intake-0.006*j,0.004,0.004),Color("394352"))
	else:
		# Staggered dark fins, a narrow chrome reveal and a recessed centre badge.
		for j in range(-8,9):
			var t=j/8.0
			var p=front+UP*0.309-Z*0.013+X*t*0.456
			dark.box(p,Vector3(0.006,0.125-abs(t)*0.025,0.005),Color("354556"))
			if full: dark.box(p-X*0.005-Z*0.006,Vector3(0.0018,0.097,0.002),Color("748492"))
		for s in [-1,1]:
			var a=front+UP*0.422-Z*0.024
			var b=front+UP*0.461+X*s*0.501-Z*0.023
			var c=front+UP*0.237+X*s*0.534-Z*0.018
			dark.quad(a,b,b+UP*0.012,a+UP*0.012,STEEL)
			dark.quad(b,c,c+X*s*0.009,b+X*s*0.009,Color("6e7c85"))
			dark.quad(a+UP*0.012,b+UP*0.012,b+UP*0.032,a+UP*0.032,CARBON)
		dark.box(front+UP*0.36-Z*0.026,Vector3(0.084,0.063,0.012),BLACK)
		for j in range(3):
			var p=front+UP*0.325+X*(0.042*j-0.067)-Z*.04
			dark.quad(p,p+X*.023,p+UP*.069+X*.053,p+UP*.069+X*.03,STEEL)
	for i in range(-5,6,1+type):
		dark.box(back+Vector3(i*0.079,0.205,0.055),Vector3(0.008,0.066,0.062),Color("282e3b"))
	for j in range(3 if full else 0):
		var p=back+Vector3(-0.066+j*0.043,h-0.032,0.032)
		dark.quad(p,p+X*0.027,p+X*0.059+UP*0.066,p+X*0.032+UP*0.066,STEEL)
	if type==1:
		lights.box(back+UP*(h+0.053)+Z*0.028,Vector3(0.705,0.014,0.007),Color("ff3623"))
		shell.box(back+UP*0.828-Z*0.113,Vector3(0.795,0.014,0.066),color)
	else:
		dark.box(Vector3(0,1.013,1.916),Vector3(0.924,0.016,0.103),BLACK)
		dark.box(Vector3(0,1.032,2.008),Vector3(0.911,0.009,0.02),Color("434856"))
		for i in range(4):
			var z=0.905+i*0.121
			dark.box(sections(z,1)[15]+UP*0.009,Vector3(0.528,0.013,0.042),CARBON)
	for s in [-1,1]:
		if type==0:
			dark.box(Vector3(0.51*s,0.936,1.93),Vector3(0.016,0.096,0.056),CARBON)
			dark.box(Vector3(0.923*s,1.018,1.918),Vector3(0.012,0.056,0.12),BLACK)
		var p=front+Vector3(0.556*s,0.524+type*0.068,-0.011)
		var blade=X*s*0.216+UP*(0.048-type*0.019)+Z*0.036
		var edge=p+blade
		var inner=p-X*s*0.22
		dark.quad(inner-UP*0.038,edge-UP*0.059,edge+UP*0.054,inner+UP*0.053,CARBON)
		for j in range(3):
			var x=inner.linear_interpolate(edge,0.23+j*0.276)-Z*0.013
			dark.box(x,Vector3(0.038,0.022,0.007),Color("cae2ff"))
		var strip=UP*0.034-Z*0.013
		dark.quad(inner+strip,edge+strip,edge+strip+UP*0.016,inner+strip+UP*0.016,Color("fcffff"))
		dark.quad(edge+strip,edge+strip+UP*0.016,edge+strip+UP*0.054+Z*0.215,edge+strip+UP*0.044+Z*0.215,Color("f5ffff"))
		for j in range(2):
			if type==0:
				var origin=back+Vector3(0.596*s,h+0.044-j*0.079,0.025)
				lights.box(origin,Vector3(0.163,0.016,0.009),Color("ff3220"))
				lights.box(origin+Z*0.01,Vector3(0.157,0.005,0.002),Color("ffc682"))
			else:
				_ring(lights,back+Vector3(s*(0.496+j*0.166),h-0.009,0.039),0.074,0.052,Color("ff3229"))
		_ring(dark,back+Vector3(s*0.624,0.292,0.048),0.092,0.065,STEEL)
		if full:
			dark.box(Vector3(s*0.922,0.17,0),Vector3(0.054,0.041,0.91),CARBON)
			dark.box(Vector3(s*0.851,0.925+0.05*type,-0.69+type*0.3),Vector3(0.169,0.018,0.046),BLACK)
			var mirror=Vector3(s*1.008,0.952+type*0.05,-0.69+type*0.3)
			shell.box(mirror,Vector3(0.103,0.041,0.067),color)
			dark.box(mirror-UP*.037,Vector3(.099,.016,.069),CARBON)
			dark.box(mirror-Z*.068,Vector3(.074,.006,.003),Color("ffe8b6"))
			dark.box(mirror+Z*0.072,Vector3(0.091,0.033,0.006),Color("a3b9be"))
			dark.box(Vector3(0.925*s,0.68+type*.086,0.236),Vector3(0.012,0.013,0.069),BLACK)
			for i in range(3):
				dark.box(Vector3(s*0.951,0.379+0.042*i,0.63),Vector3(0.017,0.01,0.14),BLACK)

func coachwork():
	var rear=Z*(extent+.05)
	for s in [-1,1]:
		var seam=Color("24191a") if type==0 else Color("08252c")
		# Door cuts follow the same cross sections as the body.
		for edge in [-.825,.81]:
			var a=sections(edge,s)
			var b=sections(edge+.011,s)
			for k in range(1,9):
				var push=X*s*.005
				dark.quad(a[k]+push,b[k]+push,b[k+1]+push,a[k+1]+push,seam)
		var prev=sections(-.825,s)
		for j in range(1,39):
			var curr=sections(-.825+j*1.635/38,s)
			for k in [2,8]:
				var delta=(UP*.008 if k==8 else X*.006*s)
				var a=prev[k]+delta
				var b=curr[k]+delta
				dark.quad(a,b,b+UP*.011,a+UP*.011,STEEL if type==1 and k==8 else seam)
			prev=curr
		for z in [-1.34,1.34]:
			var center=Vector3(s*1.011,.35,z)
			dark.box(center+Vector3(-s*.002,.027,.129),Vector3(.005,.078,.032),Color("b22116"))
			for i in range(36):
				var a=Z.rotated(-X,PI*i/36)
				var b=Z.rotated(-X,PI*(i+1)/36)
				var lip=center-X*s*.018
				dark.quad(lip+a*.394,lip+b*.394,lip+b*.408,lip+a*.408,CARBON)
		for j in range(3):
			var bar=rear+Vector3(s*.52,.444+j*.014,0)
			dark.box(bar,Vector3(.144,.004,.01),Color("782d26"))
		var tip=rear+Vector3(s*.625,.291,.013)
		dark.box(tip-Z*.032,Vector3(.087,.073,.008),BLACK)
		_ring(dark,tip,.083,.076,Color("586274"))
		for j in range(5):
			dark.box(rear+Vector3(s*(.23+j*.042),.32,.005),Vector3(.011,.045,.01),Color("28303b"))
		if type==1:
			dark.box(Vector3(.63*s,1.497,.705),Vector3(.025,.022,.53),STEEL)
			dark.box(Vector3(.66*s,1.465,.705),Vector3(.026,.032,.53),BLACK)
			dark.box(rear+Vector3(.61*s,.58,0),Vector3(.158,.01,.009),STEEL)
			dark.box(Vector3(0,1.471,1.35),Vector3(.711,.028,.095),BLACK)
		else:
			for j in range(4):
				var cut=Vector3(.41*s,.794+j*.008,-1.63+j*.058)
				dark.box(cut,Vector3(.121,.008,.017),BLACK)
	# Recessed rear panel and trim, dash displays, bolstered seats.
	var tag=rear+UP*(.495+type*.066)
	dark.box(tag,Vector3(.167,.047,.007),BLACK)
	for k in [-1,1]: dark.box(tag+X*k*.179,Vector3(.006,.043,.005),STEEL)
	for j in range(3):
		var a=tag+Vector3(-.066+j*.047,-.028,.01)
		dark.quad(a,a+X*.028,a+X*.053+UP*.056,a+X*.025+UP*.056,Color("7cd9cf"))
	var dash=Vector3(0,.86+type*.061,-.49+type*.23)
	dark.box(dash,Vector3(.119,.072,.017),BLACK)
	dark.box(dash+Z*.021,Vector3(.099,.053,.006),Color("419eac"))
	dark.box(dash-X*.352+Z*.07,Vector3(.071,.038,.043),CARBON)
	for s in [-1,1]:
		dark.box(Vector3(.36*s,.68,.12+type*.23),Vector3(.208,.073,.23),Color("412923"))
		dark.box(Vector3(.33*s,.7,-.91+type*.23),Vector3(.28,.015,.035),BLACK)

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
	dark.box(Vector3(0,0.716,0),Vector3(0.74,0.055,1.18),CARBON)
	if not full: return
	var shift=type*0.23
	for s in [-1,1]:
		var base=Vector3(s*0.352,0.834+type*.113,0.27+shift)
		dark.box(base,Vector3(0.204,0.22,0.079),Color("382c29"))
		dark.box(base+UP*0.227,Vector3(0.133,0.085,0.067),BLACK)
		for dx in [-0.138,0.138]: dark.box(base+X*dx-Z*0.09,Vector3(0.011,0.185,0.022),color)
	_ring(dark,Vector3(-0.352,0.925,-0.46+shift),0.148,0.122,BLACK)
	dark.box(Vector3(0,0.815,-0.67+shift),Vector3(0.68,0.067,0.12),CARBON)

func _tire(node,s):
	var b=B.new()
	var n=48 if full else 16
	var axis=X*s
	var p=axis*0.128
	for i in range(n):
		var a=UP.rotated(X,i*TAU/n)
		var c=UP.rotated(X,(i+1)*TAU/n)
		var shade=0.11+0.1*a.y
		b.quad(a*0.35+p*0.82,c*0.35+p*0.82,c*0.35-p,a*0.35-p,BLACK.lightened(0.035+0.035*(i%2)))
		b.quad(a*0.35+p*0.82,c*0.35+p*0.82,c*0.328+p,a*0.328+p,CARBON.darkened(shade))
		b.quad(a*0.328+p,c*0.328+p,c*0.255+p,a*0.255+p,Color("181a20"))
		b.quad(a*0.255+p,c*0.255+p,c*0.236+p,a*0.236+p,STEEL.darkened(shade))
		b.quad(a*0.236+p,c*0.236+p,p,p,Color("252930"))
		if full:
			var rotor=p+axis*0.003
			b.quad(rotor+a*0.186,rotor+c*0.186,rotor+c*0.089,rotor+a*0.089,Color("656569").darkened(shade))
			var lip=p+axis*0.001
			b.quad(lip+a*0.297,lip+c*0.297,lip+c*0.292,lip+a*0.292,Color("383b42"))
		if i%( (6 if type==0 else 4) if full else 2)==0:
			var q=p+axis*0.012
			var u=a.rotated(X,0.20+type*0.18)
			b.quad(q+a*0.035,q+c*0.035,q+u*0.25,q+u.rotated(X,-0.114)*0.25,STEEL if type==0 else Color("f3ba78"))
		if full and type==0 and i%6==0:
			var foot=p+axis*.01
			b.quad(foot+a*.045,foot+c*.045,foot+a.rotated(X,-.18)*.242,foot+a.rotated(X,-.24)*.242,Color("686e73"))
		if full and i%2==0:
			var bolt=p+axis*.008+a*.161
			b.quad(bolt-UP*.007,bolt+Z*.007,bolt+UP*.007,bolt-Z*.007,BLACK)
		var hub=p+axis*0.016
		b.quad(hub+a*0.047,hub+c*0.047,hub,hub,CARBON)
	b.emit(node,solid)

func sync(v,eye,tier,advanced):
	full=eye.distance_to(v.pos)<[13,17,26,36,52][tier]+(2.0 if full else -1.0)
	variants[0].visible=full
	variants[1].visible=not full
	paint.set_shader_param("polish",[0.30,0.52,0.74,0.89,1.0][tier])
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
	lens.albedo_color=Color.white if v.brake else Color("dc635c")
