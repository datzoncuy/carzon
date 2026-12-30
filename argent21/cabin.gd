extends Spatial

# The driver camera sits at (-.318, SEAT[type], -.045). All dimensions
# below are in metres relative to the top of that seat.
const B=preload("res://batch.gd")
const UP=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const VOID=Color("050811")
const SHADE=Color("10161d")
const ALLOY=Color("a4b2c0")
const WHITE=Color("e7f6fc")
const RED=Color("ff5832")
const TRIM=["ff542a","e3ae72","ffe24d","63faff","a888ff","398ffc","ff4e48"]
const LEATHER=["252932","48352c","252931","1f2e39","282337","222c39","332426"]
# A through G in the first seven bits. Last entry is a lower-case r.
const DIGITS=[63,6,91,79,102,109,125,7,127,111,80]
var trim
var leather
var rim
var style
var face=B.new()
var lcd=B.new()
var gauges=ShaderMaterial.new()
var needle
var steering=Spatial.new()

func build(id,seat):
	style=id
	translation.y=seat
	trim=Color(TRIM[id])
	leather=Color(LEATHER[id])
	rim=ALLOY if style in [1,4,6] else Color("46505c")
	gauges.shader=preload("res://instrument.shader")
	dashboard()
	cluster()
	face.emit(self,B.flat())
	lcd.emit(self,gauges)
	wheel()

# Instrument telemetry is always from the simulation, even when the
# exterior and steering are interpolating between two physics frames.
func sync(v,turn):
	var km=int(clamp(round(abs(v.speed)*3.6),0,999))
	var gear=v.gear()
	var rpm=clamp(v.rpm()/8000.0,0.0,1.0)
	gauges.set_shader_param("digits",Plane(DIGITS[km/100],DIGITS[(km/10)%10],DIGITS[km%10],DIGITS[10 if gear<0 else gear]))
	gauges.set_shader_param("tach",rpm*32.0)
	needle.rotation.z=2.30-4.60*rpm
	steering.rotation.z=turn*2.17

# All ring segments are baked into the surrounding assembly.
func ring(mesh,p,r,w,c,n=32):
	for i in range(n):
		var a=UP.rotated(Z,TAU*i/n)
		var b=UP.rotated(Z,TAU*(i+1)/n)
		mesh.panel(p+a*r,p+b*r,p+b*(r-w),p+a*(r-w),c.darkened(.39*(1-a.y)))

func bevel(mesh,p,x,y,cut,c):
	var points=[Vector2(x-cut,y),Vector2(x,y-cut),Vector2(x,-y+cut),Vector2(x-cut,-y),Vector2(-x+cut,-y),Vector2(-x,-y+cut),Vector2(-x,y-cut),Vector2(-x+cut,y)]
	for i in range(8):
		var a=points[i]
		var b=points[(i+1)%8]
		mesh.panel(p+X*a.x+UP*a.y,p+X*b.x+UP*b.y,p,p,c)

func vent(p,r,round_vent):
	if round_vent:
		ring(face,p,r,r,VOID)
		ring(face,p+Z*.001,r,.008,rim)
		ring(face,p+Z*.002,r-.008,.002,trim)
	else:
		bevel(face,p,r,r*.78,.017,rim)
		bevel(face,p+Z*.001,r-.005,r*.78-.005,.014,VOID)
	for j in range(-2,3):
		var a=p+Z*.004+UP*j*.012
		var w=r-.013-(.004*abs(j) if round_vent else .0)
		face.quad(a-X*w,a+X*w,a+X*w+UP*.004,a-X*w+UP*.004,Color("47505d"))
	face.box(p+Z*.008,Vector3(.017,.004,.006),ALLOY)

func dashboard():
	var curve=[.017,.026,.013,.009,.023,.016,.019][style]
	# Stitched cowl rises around the cluster, then sweeps across the passenger fascia.
	for i in range(52):
		var edge=[]
		for j in [i,i+1]:
			var x=-.776+j*.0298
			var y=-.217+curve*sin(x*7.0+style)-.028*abs(x)
			var z=-.476-.085*x+.034*x*x
			var p=Vector3(x,y,z)
			edge.append([p-Z*.37-UP*.034,p-Z*.038+UP*.012,p,p+Z*.008-UP*.011,p+Z*.019-UP*.087,p+Z*.018-UP*.092,p+Z*.014-UP*.114,p-Z*.027-UP*.22,p-Z*.03-UP*.31])
		var finish=[Color("2e343d"),Color("454a51"),leather.lightened(.13),leather,trim,leather.darkened(.21),SHADE,VOID]
		for k in range(finish.size()):
			face.quad(edge[0][k],edge[1][k],edge[1][k+1],edge[0][k+1],finish[k])
		var a=edge[0][3]-UP*.01+Z*.003
		face.quad(a,a+X*.019,a+X*.019+UP*.0018,a+UP*.0018,rim)
	var round_vent=style in [0,2,4,6]
	vent(Vector3(-.66,-.214,-.338),.058,round_vent)
	var p=Vector3(.04,-.25,-.372)
	if style in [0,1,5]:
		for j in [-1,1]: vent(p+X*j*.067+UP*.023,.06,round_vent)
	else:
		vent(p+UP*.052,.046,round_vent)
		vent(p-UP*.046,.046,round_vent)
	for j in [0,1]:
		vent(Vector3(.238+.154*j,-.23,-.439),.064,style in [1,2,6])
	var width=.144 if style in [0,1,5] else .075
	face.box(p-Z*.076-UP*.082,Vector3(width,.181,.074),SHADE)
	for s in [-1,1]:
		face.box(p+X*s*width-UP*.069,Vector3(.004,.161,.005),rim)
	for j in range(5):
		var q=p+Z*.012-UP*.114+X*(j-2)*width*.351
		face.box(q,Vector3(.014,.011,.008),Color("344051"))
		face.box(q+Z*.009,Vector3(.007,.002,.001),trim if j==2 else WHITE)
	# Physical lower console, gear selector and metal pedal pads.
	face.box(Vector3(.03,-.502,.014),Vector3(.129,.084,.493),leather)
	face.box(Vector3(.03,-.409,-.176),Vector3(.081,.003,.099),rim)
	face.box(Vector3(.03,-.368,-.176),Vector3(.012,.046,.012),SHADE)
	face.box(Vector3(.03,-.316,-.176),Vector3(.029,.026,.031),leather)
	for j in range(2):
		var a=Vector3(-.408+j*.174,-.705,-.636)
		face.box(a,Vector3(.046,.071,.011),ALLOY)
		for k in range(5):
			face.box(a+UP*(k-2)*.025+Z*.012,Vector3(.037,.005,.002),SHADE)

func cluster():
	var o=Vector3(-.318,-.148,-.482)
	var rev_left=style in [0,1,4,6]
	var side=-1 if rev_left else 1
	var t=o+X*side*.133
	var d=o-X*side*.072
	var radius=[.074,.081,.073,.062,.077,.069,.083][style]
	var corner=[.023,.056,.011,.032,.017,.028,.054][style]
	var base=o-Z*.008
	for j in range(4):
		var a=base+Z*.003*j
		bevel(face,a,.251-j*.006,.093-j*.005,corner,[leather,rim,leather,VOID][j])
	var cap=base+UP*.093
	face.panel(cap-X*.203,cap+X*.203,cap+X*.233-Z*.152-UP*.078,cap-X*.233-Z*.152-UP*.078,SHADE)
	# Tachometer, minor graduations and red zone from 6500 rpm.
	ring(face,t+Z*.003,radius,radius,VOID,44)
	ring(face,t+Z*.004,radius,.006,rim,44)
	ring(face,t+Z*.005,radius-.008,.002,trim,44)
	for i in range(33):
		var u=UP.rotated(Z,2.30-4.60*i/32)
		var w=u.cross(Z)*(.0024 if i%4==0 else .0012)
		var a=t+Z*.006+u*(radius-.011)
		var b=a-u*(.012 if i%4==0 else .006)
		face.panel(a-w,a+w,b+w,b-w,RED if i>=26 else WHITE)
	var hand=B.new()
	hand.quad(-X*.004,UP*(radius-.013)-X*.0015,UP*(radius-.013)+X*.0015,X*.004,RED)
	ring(hand,Z*.001,.010,.01,rim,16)
	ring(hand,Z*.002,.006,.006,VOID,16)
	needle=hand.emit(self,B.flat())
	needle.translation=t+Z*.01
	var speed=d+Z*.007+UP*.007
	for j in range(3):
		digit(speed+X*(j*.043-.072),j,.029,WHITE)
	var gear=speed+X*.078
	bevel(face,gear-Z*.003,.033,.043,.012,trim)
	bevel(face,gear-Z*.002,.030,.040,.009,SHADE)
	digit(gear,3,.028,trim)
	for i in range(32):
		var p=d+X*(-.114+.0072*i)+UP*.048+Z*.004
		var rise=[.005,.008,.012,.015,.006,.01,.009][style]
		var v=UP*(.006+rise*(i/31.0))
		var uv=Vector2(4,i+1)
		lcd.quad(p,p+X*.0055,p+X*.0055+v,p+v,trim if i<26 else RED,uv,uv)
	for i in range(3):
		var a=d+X*(i*.022-.024)-UP*.053+Z*.006
		face.quad(a,a+X*.012,a+X*.021+UP*.014,a+X*.009+UP*.014,trim)

func digit(p,bank,r,tint):
	var x=X*r*.50
	var v=UP*r
	var corners=[p+v-x,p+v+x,p+x,p-v+x,p-v-x,p-x,p+v-x]
	for i in range(7):
		var a=p+x if i==6 else corners[i]
		var b=p-x if i==6 else corners[i+1]
		var u=(b-a).normalized()
		var w=u.cross(Z)*r*.118
		var uv=Vector2(bank,i)
		lcd.quad(a+u*.003+w,a+u*.003-w,b-u*.003-w,b-u*.003+w,tint,uv,uv)

func wheel():
	add_child(steering)
	steering.translation=Vector3(-.32,-.322,-.345)
	var b=B.new()
	var radius=[.155,.161,.151,.152,.152,.158,.162][style]
	var spokes=[3,4,3,2,3,4,3][style]
	var rake=[.27,.14,.06,.12,.18,.06,.23][style]
	var grip=Color("20252c")
	for i in range(64):
		var u=UP.rotated(Z,TAU*i/64)
		var v=UP.rotated(Z,TAU*(i+1)/64)
		var a=u*radius
		var e=v*radius
		if style in [0,3,5]:
			a.y=min(radius*.85,a.y)
			e.y=min(radius*.85,e.y)
		var outer=grip.lightened(.065) if abs(u.y)<.39 else grip
		if i in [0,63]: outer=trim
		for j in range(7):
			var l=TAU*j/7
			var k=TAU*(j+1)/7
			var w=.019+.004*(1.0-abs(u.y))
			var c=outer.darkened(.25-.205*sin(l)).lightened(.092*max(.0,cos(l)*u.y))
			b.panel(a+(u*cos(l)+Z*sin(l))*w,e+(v*cos(l)+Z*sin(l))*w,e+(v*cos(k)+Z*sin(k))*w,a+(u*cos(k)+Z*sin(k))*w,c)
		var p=a+Z*.017-u*.012
		var q=p.linear_interpolate(e+Z*.017-v*.012,.51)
		b.panel(p,q,q+v*.002,p+u*.002,trim.darkened(.28))
	for s in [-1,1]:
		var tip=(X*s+UP*rake).normalized()*radius
		var root=Z*.013
		b.panel(root+UP*.021,tip+UP*.021,tip-UP*.018,root-UP*.045,rim)
		b.panel(root+UP*.014,tip+UP*.014,tip-UP*.013,root-UP*.032,SHADE)
		var p=tip*.554+Z*.014
		bevel(b,p,.024,.017,.005,Color("394654"))
		for j in [-1,1]:
			bevel(b,p+Z*.001+X*j*.01,.006,.002,.001,WHITE)
	for j in range(spokes-2):
		var v=Vector3.DOWN.rotated(Z,(j-.5)*1.15 if spokes==4 else 0.0)
		var w=v.cross(Z)*.016
		b.quad(w,v*.15+w,v*.15-w,-w,rim)
	bevel(b,Z*.023,.069,.049,.027,rim)
	bevel(b,Z*.024,.065,.045,.025,leather)
	for j in range(3):
		var a=Z*.025+X*(j*.012-.018)-UP*.01
		b.quad(a,a+X*.007,a+X*.015+UP*.02,a+X*.008+UP*.02,ALLOY)
	b.emit(steering,B.flat())
