extends Spatial
# Lake Argent upper basin. Static scenery grouped by material, two moving cabins.
const B=preload("res://batch.gd")
const R=preload("res://road.gd")
const UP=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const INK=Color("162937")
const PANEL=Color("345362")
const SIGNAL=Color("ee5629")
const TRIM=Color("b4c3c0")
const TIMBER=Color("855434")
var overhead=B.new()
var lakeside=B.new()
var cabins=[]
var cabin_windows=[]
var cabin_light=B.flat()
var cabin_lamps=[]
var time=0.0
var cables=[]
var fine=[]

# Ridge field sampled in angular coordinates. Shared seams at 0/TAU.
func _peak(t,j):
	var q=j/12.0
	var u=t+.012*sin(17*t+q*4)+q*.043
	var h=63+27*sin(5*u)+16*sin(9*u-1)+8*sin(23*u+1.6)+5*sin(45*u)
	var cuts=abs(sin(u*58+q*1.9))+.49*abs(sin(137*u+q*2.3))+.16*sin(241*u+q*7.5)
	var radius=277+j*9.5+6*cuts+9*sin(6*u+q)
	h=(h+7*cuts)*pow(q,1.33)-3
	return Vector3(cos(t)*radius,h,-sin(t)*radius)

func peaks():
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://ridge.shader")
	mat.set_shader_param("crag",preload("res://art/granite.png"))
	# Smooth slope across adjacent cells, keep the silhouette cut by the rock field.
	var grid=[]
	var normals=[]
	for i in range(640):
		var strip=[]
		for j in range(13): strip.append(_peak(i*TAU/640,j))
		grid.append(strip)
	for i in range(640):
		var row=[]
		for j in range(13):
			var across=grid[(i+1)%640][j]-grid[(i+639)%640][j]
			var along=grid[i][min(j+1,12)]-grid[i][max(j-1,0)]
			var norm=across.cross(along).normalized()
			if norm.y<0: norm=-norm
			var sun=norm.dot(Vector3(-.41,.56,-.72))
			row.append(Color(.5+.5*sun,max(0,norm.y),.25+.7*j/12.0))
		normals.append(row)
	for i in range(640):
		for j in range(12):
			for k in [0,1,2,0,2,3]:
				var u=i+int(k==1 or k==2)
				var v=j+int(k>=2)
				overhead.vertex(grid[u%640][v],Vector2(u*.0796875,v*.147),normals[u%640][v])
	overhead.emit(self,mat)
	overhead=null

func arm(b,p,q,r,tone):
	var f=(q-p).normalized()
	var axis=X if abs(f.y)>.9 else UP
	var dx=f.cross(axis).normalized()*r
	var dy=f.cross(dx)
	b.quad(p-dx-dy,q-dx-dy,q+dx-dy,p+dx-dy,tone.darkened(.27))
	b.quad(p+dx+dy,q+dx+dy,q-dx+dy,p-dx+dy,tone)
	for k in [-1,1]:
		b.quad(p+dx*k-dy,q+dx*k-dy,q+dx*k+dy,p+dx*k+dy,tone.darkened(.14))

func gallery():
	var b=B.new()
	var beams=B.new()
	for i in range(11):
		var t=2.582+i*.035
		var axis=Vector3(cos(t),0,-sin(t))
		var dir=Vector3(-sin(t),0,-cos(t))
		var p=R.at(t,-6.62)
		var q=R.at(t,6.62)
		for s in [-1,1]:
			var foot=p if s==-1 else q
			arm(b,foot-UP*.34,foot+UP*5.55,.215,Color("8d8c81"))
			arm(b,foot+UP*.2,foot+UP*1.2,.301,INK)
			arm(b,foot+UP*.77,foot+UP*1.07,.316,SIGNAL)
			arm(b,foot+UP*3.49,foot+UP*5.36-axis*1.81*s,.132,PANEL)
			for y in [3.36,5.2]:
				arm(b,foot+UP*y,foot+UP*(y+.213),.254,INK)
		p+=UP*5.44
		q+=UP*5.44
		arm(b,p-axis*.8,q+axis*.8,.21,PANEL)
		arm(b,p-axis*.98+UP*.235,q+axis*.98+UP*.235,.088,TRIM)
		if i==10: continue
		for k in range(-5,6):
			var a=R.at(t,k*1.398,5.77)
			var c=R.at(t+.035,k*1.398,5.77)
			arm(b,a,c,.11 if k%2 else .23,INK if abs(k)==5 else TIMBER)
			if abs(k)==3:
				arm(beams,a-UP*.56+dir*.63,c-UP*.56-dir*.67,.064,Color("fff0c8"))
			if k==-5:
				b.quad(a,c,c-UP*6,a-UP*6,Color("484b49"))
		for k in range(1,5):
			var off=dir*.77*k
			arm(beams,p+UP*.645+off,q+UP*.645+off,.058,Color("ad8157"))
	fine.append([R.at(2.74,0),beams.emit(self,B.flat()),138])
	return b.emit(self,B.flat())

func pontoon(p,w,i,lit):
	var b=lakeside
	var side=1 if i%3 else -1
	var pier=p+X*(w+1.1)*side
	var dock=Vector3(pier.x,.31,pier.z)
	b.box(dock,Vector3(1.07,.16,7.5),TIMBER)
	for j in [-1,1]:
		for k in range(5):
			var base=dock+X*j*.945+Z*(k*3.43-6.91)
			b.box(base,Vector3(.105,.85,.105),Color("544638"))
			b.box(base+UP*.812,Vector3(.127,.05,.127),TRIM)
	# Mooring ramp, fenders and dinghy alongside the timber jetty.
	var boat=dock+X*side*2.65+Z*2
	for s in [-1,1]:
		var a=boat+X*.77*s-Z*1.65
		var c=boat+X*.75*s+Z*.62
		var bow=boat+Z*2.09+UP*.13
		var keel=boat-UP*.47
		b.quad(a,c,keel+Z*.62,keel-Z*1.65,Color("ede3ce"))
		b.quad(c,bow,bow-UP*.38,keel+Z*.62,Color("9c4736"))
		b.quad(a,c,bow,boat,INK)
		arm(b,a,c,.054,TRIM)
		arm(b,c,bow,.052,TRIM)
	if i==4: stairway(p,dock,boat,lit)
	b.box(boat-Z*.52,Vector3(.75,.049,.15),TIMBER)
	for k in range(5):
		var a=R.at(.32+i*.37+k*.035,40+sin(k)*1.2)
		a.y=.20
		b.box(a,Vector3(.24,.23,.24),SIGNAL)
		b.box(a+UP*.31,Vector3(.12,.12,.12),TRIM)

func lift():
	# Pylons and catenary above the road, never inside the driving envelope.
	var b=B.new()
	var a=R.at(.98,-28)
	var z=R.at(1.91,119)
	a.y=56
	z.y=42
	var right=(z-a).cross(UP).normalized()
	for base in [a,z]:
		for s in [-1,1]:
			var foot=base+right*s*3
			foot.y=-.72
			arm(b,foot,base+right*s*.83,.39,Color("474f4e"))
			for j in range(6):
				var top=base-UP*j*5
				arm(b,top+right*s*(1+j*.2),top-UP*5-right*s*(1+j*.2),.084,PANEL)
			arm(b,base-right*4,base+right*4,.36,INK)
			arm(b,base-right*3.8+UP*.43,base+right*3.8+UP*.43,.079,SIGNAL)
			for k in range(4):
				var wheel=base+right*s*3+Z*(k-1.5)*.76+UP*.60
				arm(b,wheel-right*.25,wheel+right*.25,.36,Color("64797e"))
				arm(b,wheel-right*.29,wheel+right*.29,.12,Color("bcc4bf"))
	for i in range(2):
		var off=right*(i*2-1)*3
		cables.append([a+off,z+off])
		for j in range(32):
			var p=lift_point(i,j/32.0)
			var q=lift_point(i,(j+1)/32.0)
			arm(b,p,q,.057,INK)
		var car=B.new()
		# Tapered gondola with sloped window facets and real floor/roof band.
		var glass=B.new()
		for side in [-1,1]:
			car.panel(Vector3(side*1.04,-4.95,-1.45),Vector3(side*1.04,-4.95,1.45),Vector3(side*1.41,-4.23,1.70),Vector3(side*1.41,-4.23,-1.70),Color("b64730"))
			car.panel(Vector3(-1.04,-4.95,side*1.45),Vector3(1.04,-4.95,side*1.45),Vector3(1.41,-4.23,side*1.70),Vector3(-1.41,-4.23,side*1.70),Color("c55235"))
			glass.panel(Vector3(side*1.415,-4.21,-1.65),Vector3(side*1.415,-4.21,1.65),Vector3(side*1.22,-3.06,1.44),Vector3(side*1.22,-3.06,-1.44),Color("b8c4b5"))
			glass.panel(Vector3(-1.39,-4.21,side*1.706),Vector3(1.39,-4.21,side*1.706),Vector3(1.22,-3.06,side*1.44),Vector3(-1.22,-3.06,side*1.44),Color("a3b9bb"))
		car.box(Vector3(0,-2.99,0),Vector3(1.25,.13,1.49),Color("e6ece4"))
		car.box(Vector3(0,-4.93,0),Vector3(1.06,.09,1.46),TRIM)
		for s in [-1,1]:
			for j in [-1,0,1]:
				car.box(Vector3(1.33*s,-3.75,j*1.659),Vector3(.049,.651,.062),INK)
			arm(car,Vector3(0,-2.8,s*1.07),Vector3.ZERO,.087,INK)
		var body=car.emit(self,B.flat())
		cabins.append(body)
		cabin_windows.append(glass.emit(body,cabin_light))
		var glow=OmniLight.new()
		glow.translation=Vector3(0,-3.65,0)
		glow.omni_range=2.8
		glow.light_color=Color("ffe0ad")
		glow.light_energy=.40
		glow.shadow_enabled=false
		glow.visible=false
		body.add_child(glow)
		cabin_lamps.append(glow)
	b.emit(self,B.flat())

func set_time(hour):
	cabin_light.albedo_color=Color("5c7786") if hour<2 else (Color("e2c6a5") if hour==2 else Color("ffe0ae"))
	for lamp in cabin_lamps: lamp.visible=hour>=2
func lift_point(i,f):
	return cables[i][0].linear_interpolate(cables[i][1],f)-UP*(31.0*f*(1-f))

func _process(dt):
	time+=min(.1,dt)
	for i in range(cabins.size()):
		cabins[i].translation=lift_point(i,.5+.47*sin(time*.074+i*PI))
		cabins[i].rotation.z=.014*sin(time*1.4+i)

func update_lod(eye,tier):
	for item in fine:
		item[1].visible=tier>0 and eye.distance_squared_to(item[0])<pow(item[2]+(6 if item[1].visible else 0),2)

# The CP02 cabin faces +Z. Solve for the existing bank instead of guessing
# a free-floating endpoint. Deck dimensions are in world metres.
var footway=[]
var shore=Vector3.ZERO
var landing=Vector3.ZERO

func stairway(cabin,dock,boat,lit):
	var b=lakeside
	var planks=B.new()
	var wood=B.flat(preload("res://art/timber.png"))
	var timber=Color("bb895b")
	var iron=Color("324554")
	var fleck=Color("d6bc96")
	landing=cabin+Z*4.52+UP*.43
	var t=1.8
	for _i in range(7):
		t+=(R.at(t,7.72).x-landing.x)*.0092
	shore=R.at(t,7.72,-.055)
	var count=32
	var rise=(shore.y-landing.y)/count
	var stride=(shore.z-landing.z)/count
	for j in range(count+1):
		var p=landing+Vector3(0,j*rise,j*stride)
		footway.append(p)
		var a=p-Z*(stride*.5)
		var c=p+Z*(stride*.5)
		var color=timber.lightened(.11*sin(j*3.7)+.12)
		planks.quad(a-X*1.07,a+X*1.07,c+X*1.07,c-X*1.07,color,Vector2(0,j*.17),Vector2(2,j*.17+.16))
		b.box(p-UP*(rise*.5+.03),Vector3(1.065,rise*.5+.026,stride*.5),color.darkened(.23))
		b.box(a-UP*.016,Vector3(1.08,.019,.022),fleck)
		if j%4!=0: continue
		for s in [-1,1]:
			var top=p+X*.98*s
			var length=top.y+1.53 if j<count else 1.36
			b.box(top+UP*(1.02-length*.5),Vector3(.074,length*.5,.074),TIMBER)
			b.box(top+UP*1.03,Vector3(.112,.062,.112),iron)
			if j%12==0 or j==count:
				lit.box(top+UP*1.22,Vector3(.105,.132,.105),Color("ffe9ae"))
				b.box(top+UP*1.37,Vector3(.15,.034,.15),iron)
			if j==0: continue
			var base=footway[j-4]+X*.98*s
			for h in [.48,.98,-.17]:
				arm(b,base+UP*h,top+UP*h,.038 if h>0 else .108,timber if h>0 else TIMBER)
			if j<count:
				arm(b,base-UP*min(base.y,1.54),top-UP*.11,.056,TIMBER)
	planks.emit(self,wood)
	# Landing on the shoulder, behind the uninterrupted race barrier.
	var start=R.at(t,6.15,-.026)
	for j in range(6):
		var pt=shore.linear_interpolate(start,j*.2)
		b.box(pt-UP*.056,Vector3(.968,.072,.18),Color("a68d6f"))
	# Add piles under the existing deck and tie the original dinghy to cleats.
	for s in [-1,1]:
		for z in [-6,0,6]:
			b.box(cabin+X*s*2.84+Z*z-UP*.42,Vector3(.127,.68,.127),TIMBER)
		var cleat=dock+X*.88+Z*(2+s*1.67)+UP*.22
		b.box(cleat,Vector3(.102,.088,.083),iron)
		b.box(cleat+UP*.087,Vector3(.12,.036,.192),TRIM)
		arm(b,cleat+UP*.09,boat-X*.63+Z*(s*1.3)+UP*.06,.024,fleck)
