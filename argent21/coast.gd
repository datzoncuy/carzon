extends Reference
# All moving effects share materials. Their district owns their culling and
# the solid parts of each fixture belong to the local inspection mesh.
const B=preload("res://batch.gd")
const Y=Vector3.UP
const MILK=Color("eceadd")
const RED=Color("d64e33")
const GOLD=Color("fbae37")
const INK=Color("324052")
const BLUE=Color("16a6a3")
var umbrellas=B.new()
var beacons=B.new()
var steam=B.new()
var warning=ShaderMaterial.new()
var vapour=ShaderMaterial.new()
var lenses=B.flat()
var glass=B.new()
var beach
var outlets=[]
var markers=[]
var piers={}

func start():
	warning.shader=preload("res://warning.shader")
	vapour.shader=preload("res://steam.shader")
	vapour.set_shader_param("plume",preload("res://art/plume.png"))
	lenses.emission_enabled=true
	lenses.emission=Color(1,.027,.004)
	lenses.emission_energy=1.36

func district(parent):
	if steam.count:
		var stack=steam.emit(parent,vapour)
		stack.extra_cull_margin=48
		steam=B.new()
	if beacons.count:
		glass.emit(parent,lenses)
		var halos=beacons.emit(parent,warning)
		halos.extra_cull_margin=9
		glass=B.new()
		beacons=B.new()

func finish(h):
	beach=umbrellas.emit(h,h.stone)

func tick(h,eye,hour):
	beach.visible=hour!=3 and eye.distance_squared_to(Vector3(-180,0,300))<260*260
	if h.last_hour!=hour:
		vapour.set_shader_param("night",hour==3)
		warning.set_shader_param("night",hour==3)

func warning_lights(h):
	for loc in [Vector3(0,34.46,0),Vector3(-28.63,25.52,3),Vector3(28.63,25.52,-3)]:
		var p=h.p(loc.x,loc.y,loc.z)
		h.tube(h.a,p-Y*1.02,p,.22,.22,INK)
		h.tube(h.a,p-Y*.06,p+Y*.06,.47,.47,INK)
		h.tube(glass,p,p+Y*.61,.38,.35,Color("ff2915"))
		h.tube(glass,p+Y*.61,p+Y*.82,.35,0,Color("ff7350"))
		var c=p+Y*.44
		markers.append(c)
		beacons.quad(c,c,c,c,Color.white)

func vent(h,w,i):
	var top=h.p(0,25+i%9,w)
	var y=top+Y*1.9
	# Match the 14-sided tank, then leave a dark, visible mouth in the collar.
	for j in range(14):
		var a=h.x.rotated(Y,j*TAU/14)
		var b=a.rotated(Y,TAU/14)
		h.a.panel(top+a*4.2,top+b*4.2,top+b*2.1+Y*.23,top+a*2.1+Y*.23,INK)
	h.tube(h.a,top,y-Y*.21,2.26,1.42,MILK,12)
	h.tube(h.a,y-Y*.27,y,1.59,1.59,RED,12)
	h.tube(h.a,y,y-Y*.34,1.59,0,INK,12)
	# UV.x holds the cycle index. Each corner shares the actual outlet origin.
	# Encode a stable variation in RGB for the whole stream.
	var seed_value=float(i)+w*.17
	var params=Color(.5+.49*sin(seed_value*8),.5+.49*cos(seed_value*5),.5+.49*sin(seed_value))
	outlets.append(y)
	for k in range(12):
		var offset=Vector2(k*2,0)
		steam.quad(y,y,y,y,params,offset,offset+Vector2.ONE)

# Terrace relative to the top of the road. The row at -3.50 is sea level.
const RUN=[0.0,.15,.35,.52,.67,.78,.86,.94,1.0,1.18]
const DROP=[-.13,-.74,-1.26,-1.64,-2.02,-2.42,-2.83,-3.21,-3.50,-4.54]
const SAND=["d7b889","f6d7a1","ffe3ae","ffdfa3","ffdda1","f5d29a","e5bc88","caa87f","b49975","927758"]
func reach(u):
	var s=abs(u)
	var tip=80 if u>0 else 94
	var arc=sqrt(max(0,1-pow(1-clamp((tip-s)/19.0,0,1),2)))
	var bank=sqrt(max(0,1-pow(1-clamp((s-9)/10.0,0,1),2)))
	return (15.7+1.16*sin(u*.29)+.71*sin(u*.49+1.2)+.87*sin(u*.15))*arc*bank

func sand_point(h,u,k):
	# Pull the crest back inland at the tips, while retaining the waterline.
	# Both ends follow a sloping arc down the abutment, with no vertical lip.
	var tip=80 if u>0 else 94
	var setback=6*smoothstep(tip-12,tip,abs(u))-3*(1-smoothstep(9,16,abs(u)))
	var x=u-sign(u)*setback*(1-RUN[k])
	return h.p(x,DROP[k],-reach(u)*RUN[k])

func slope(h,u,k):
	var a=max(0,k-1)
	var b=min(k+1,RUN.size()-1)
	var tangent=sand_point(h,u+.25,k)-sand_point(h,u-.25,k)
	var descent=sand_point(h,u,b)-sand_point(h,u,a)
	return descent.cross(tangent).normalized()

func column(h,u):
	var row=[]
	for k in range(RUN.size()):
		var p=sand_point(h,u,k)
		var tint=Color(SAND[k]).darkened(.018*(1+cos(u*.37+k*.43)))
		row.append([p,Vector2(1.1,RUN[k]),tint,slope(h,u,k)])
	return row

# 16-bit distances in a filterable RGBA8 texture common to GLES2/3. Use the
# exact quay stations and overhanging tower bases for waves, not a second
# procedural approximation of the coast per water pixel.
func pair(x,y):
	var a=round(x*64)
	var b=round(y*64)
	return Color(floor(a/256)/255,fmod(a,256)/255,floor(b/256)/255,fmod(b,256)/255)

func contour(h,water):
	var data=Image.new()
	data.create(1024,2,false,Image.FORMAT_RGBA8)
	data.lock()
	for i in range(h.S+1):
		var t=TAU*i/h.S
		var r=h.R.radius(t)
		data.set_pixel(i,0,pair(r+h.R.inner_edge(t)-.98,r+h.R.outer_edge(t)+.98))
	for u in range(-128,128):
		data.set_pixel(u+128,1,Color(reach(u)/24,0,0))
	for i in range(31):
		var p=piers.get(i,Vector3.ZERO)
		data.set_pixel(256+i,1,pair(p.x+512,p.z+512))
	data.unlock()
	var profile=ImageTexture.new()
	profile.create_from_image(data,Texture.FLAG_FILTER)
	water.set_shader_param("strand",profile)
	var t=595.0*TAU/h.S
	water.set_shader_param("landfall",Vector3(cos(t),-sin(t),h.R.radius(t)))

func beach_end(h):
	for d in [-1,1]:
		var prev=column(h,d*9)
		for s in range(10,81 if d>0 else 95):
			var cur=column(h,d*s)
			for k in range(1,RUN.size()):
				var quad=[prev[k-1],cur[k-1],cur[k],prev[k]]
				for j in ([0,1,2,0,2,3] if d==1 else [0,2,1,0,3,2]):
					var v=quad[j]
					h.a.vertex(v[0],v[1],v[2],v[3])
			prev=cur
		for s in [20,34,51,64]:
			var u=s*d
			h.coastal_tree(sand_point(h,u,1)-Y*.14,4.8+s*.031,145+s,1)
		for s in [16,28,41,55,67]:
			parasol(h,s*d,(s/10+int(d==1))%3)

func parasol(h,u,index):
	var pole=sand_point(h,u,2)-Y*.15
	var color=[RED,BLUE,GOLD][index]
	h.tube(umbrellas,pole,pole+Y*2.66,.052,.04,MILK,7)
	var ball=sand_point(h,u-1,2)+Y*.31
	for k in range(12):
		var a=h.x.rotated(Y,k*TAU/12)
		var b=a.rotated(Y,TAU/12)
		var c=color if k%2 else MILK
		var rim=pole+Y*2.14
		umbrellas.panel(pole+Y*2.72,rim+a*1.86,rim+b*1.86,pole+Y*2.72,c)
		umbrellas.panel(rim+a*1.86,rim+b*1.86,rim+b*1.86-Y*.16,rim+a*1.86-Y*.16,c.darkened(.17))
		umbrellas.panel(ball+a*.36,ball+b*.36,ball+Y*.36,ball+a*.36,c)
		umbrellas.panel(ball+b*.36,ball+a*.36,ball-Y*.36,ball+b*.36,c.darkened(.15))
	# One metre of towel width on a single mesh strip. Use its diagonal for
	# the two cloth triangles, so both slope and contact stay exact.
	var a=sand_point(h,u+1,3)+Y*.025
	var b=sand_point(h,u+2,3)+Y*.025
	var c=sand_point(h,u+2,4)+Y*.025
	var d=sand_point(h,u+1,4)+Y*.025
	if u>0: umbrellas.panel(a,b,c,d,color)
	else: umbrellas.panel(b,a,d,c,color)
