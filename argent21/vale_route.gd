extends Resource
# Periodic cubic B-spline in the horizontal plane. One turn of phase advances
# one lap by *distance*, even where a radial ray intersects several branches.
const N=2048
const SECTORS=16
const KNOTS=[
	Vector2(92,363),Vector2(-65,366),Vector2(-170,468),Vector2(-365,434),
	Vector2(-499,245),Vector2(-768,227),Vector2(-864,49),Vector2(-713,-122),
	Vector2(-492,-25),Vector2(-319,-117),Vector2(-388,-221),Vector2(-593,-277),
	Vector2(-512,-475),Vector2(-263,-539),Vector2(-163,-322),Vector2(-18,-219),
	Vector2(35,-468),Vector2(223,-490),Vector2(422,-358),Vector2(191,-203),
	Vector2(324,-76),Vector2(519,-109),Vector2(685,-277),Vector2(836,-123),
	Vector2(803,93),Vector2(670,178),Vector2(442,93),Vector2(299,175),
	Vector2(465,384),Vector2(380,493),Vector2(242,352)]
var pts=[]
var axes=[]
var pace=[]
var metre
var length=0.0
var bins={}

func _knot(i,u):
	var n=KNOTS.size()
	var v=1.0-u
	return (KNOTS[(i+n-1)%n]*v*v*v+KNOTS[i]*(4.0-6*u*u+3*u*u*u)+KNOTS[(i+1)%n]*(1+3*u+3*u*u-3*u*u*u)+KNOTS[(i+2)%n]*u*u*u)/6.0

func relief(x,z):
	return 29.0+12*sin(.004*x+.002*z)+8*cos(.007*z-.003*x)+2.3*sin(.011*x+.012*z)+1.1*cos(.019*z-.016*x)

func _init():
	var source=[]
	var arc=[]
	for i in range(KNOTS.size()):
		for j in range(96):
			var p=_knot(i,j/96.0)
			if not source.empty(): length+=source.back().distance_to(p)
			source.append(p)
			arc.append(length)
	length+=source.back().distance_to(source[0])
	source.append(source[0])
	arc.append(length)
	metre=length/N
	var k=0
	for i in range(N):
		var dist=i*metre
		while arc[k+1]<dist: k+=1
		var q=source[k].linear_interpolate(source[k+1],(dist-arc[k])/(arc[k+1]-arc[k]))
		pts.append(Vector3(q.x,relief(q.x,q.y),q.y))
	var costs={}
	for i in range(N):
		var a=pts[i]
		var b=pts[(i+1)%N]-pts[(i+N-1)%N]
		var right=Vector3(-b.z,0,b.x).normalized()
		var bend=(pts[(i+6)%N]+pts[(i+N-6)%N]-a*2).dot(right)/pow(6*metre,2)
		right.y=clamp(-2.8*bend,-.046,.046)
		axes.append(right)
		pace.append(min(36.0*36.0,6.25/max(.0001,abs(bend))))
		# Nearest station to each 8 m cell centre. Only seed the road corridor.
		if i%2: continue
		var ix=int(floor(a.x/8))
		var iz=int(floor(a.z/8))
		for x in range(ix-3,ix+4):
			for z in range(iz-3,iz+4):
				var key=512*x+z
				var cost=Vector2(8*x+4-a.x,8*z+4-a.z).length_squared()
				if cost<costs.get(key,1e9):
					costs[key]=cost
					bins[key]=i
	for j in range(2*N-1,-1,-1):
		var i=j%N
		pace[i]=min(pace[i],pace[(i+1)%N]+8*metre)
	for j in range(N): pace[j]=sqrt(pace[j])

func radius(_t):
	# Compatibility with callers asking for metres per radian.
	return length/TAU

func at(t,side=0.0,lift=0.0):
	var u=fposmod(t*N/TAU,N)
	var i=int(u)%N
	var j=(i+1)%N
	return (pts[i]+axes[i]*side).linear_interpolate(pts[j]+axes[j]*side,u-i)+Vector3.UP*lift

func normal(t):
	var u=fposmod(t*N/TAU,N)
	var i=int(u)%N
	var v=axes[i].linear_interpolate(axes[(i+1)%N],u-i)
	return Vector3(v.x,0,v.z).normalized()

func direction(t):
	var v=normal(t)
	return atan2(-v.z,v.x)

# Solve for the interpolated cross section through p. The heading is taken
# from the same edge normals as the mesh, including the last-to-first strip.
var last=Vector3(1e8,1e8,1e8)
var phase
var side_m
var floor_y
func project(p):
	if last==p: return
	last=p
	var i=bins.get(int(floor(p.x/8))*512+int(floor(p.z/8)),-1)
	if i<0:
		# Inspector and distant scenery queries, never in the driving hot path.
		var best=1e15
		for k in range(0,N,4):
			var d=Vector2(p.x-pts[k].x,p.z-pts[k].z).length_squared()
			if d<best:
				best=d
				i=k
	var right=axes[i]
	var rel=p-pts[i]
	var u=i+(rel.x*right.z-rel.z*right.x)/metre
	for _j in range(3):
		i=(int(floor(u))+N)%N
		var j=(i+1)%N
		right=axes[i].linear_interpolate(axes[j],u-floor(u))
		rel=p-pts[i].linear_interpolate(pts[j],u-floor(u))
		side_m=(rel.x*right.x+rel.z*right.z)/(right.x*right.x+right.z*right.z)
		var ahead=rel.x*right.z-rel.z*right.x
		if abs(ahead)<.0001: break
		var slope=axes[j]-axes[i]
		u+=ahead/max(metre*.6,metre+side_m*(slope.x*right.z-slope.z*right.x))
	floor_y=p.y-rel.y+right.y*side_m
	phase=wrapf(u*TAU/N,-PI,PI)

func angle(p):
	project(p)
	return phase
func lateral(p):
	project(p)
	return side_m
func floor_at(p):
	project(p)
	return floor_y
