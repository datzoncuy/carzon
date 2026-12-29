extends Resource
# Build once, in the x / -z plane. Both the static batches and Free Drive
# read this contour, even in a physics-only test without a scene tree.
const STATION=TAU/896.0
const OUTER=32.0
const ISLAND=5.6
const LANE=7.9
const AISLE=459.5
const LEVEL=3.5
const LOT=Rect2(447,85,25,54)
const ROOF=Rect2(447,85,25,20)
const BAYS=[Vector2(468.5,108),Vector2(468.5,115),Vector2(468.5,135),Vector2(450.5,131)]
var ring
var route=PoolVector2Array()
var outline=PoolVector2Array()
var triangles
var door
var axis
var inward
var edges=[]
var solids=[]
var zones=[]
const MEDIAN=Rect2(440.8,116.96,9.2,1.08)

func flat(p):
	return Vector2(p.x,-p.z)

func world(p,lift=0.0):
	return Vector3(p.x,LEVEL+lift,-p.y)

func shop(u,w):
	return door+axis*u+inward*w

func join(p):
	var result=Geometry.merge_polygons_2d(outline,PoolVector2Array(p))
	assert(result.size()==1)
	outline=result[0]

func rectangle(r):
	return [r.position,r.position+Vector2(r.size.x,0),r.end,r.position+Vector2(0,r.size.y)]

# Replace the re-entrant corners where the service ways join with tangent
# curves. Walk across short ring chords, keeping every race mouth vertex.
func fillet(R):
	var n=outline.size()
	var arcs={}
	var skip={}
	for i in range(n):
		var a=outline[(i+n-1)%n]
		var b=outline[i]
		var c=outline[(i+1)%n]
		var x=(b-a).normalized()
		var y=(c-b).normalized()
		if x.dot(y)>.97 or x.cross(y)>0: continue
		if R.lateral(world(b))> -11: continue
		var radius=5.3 if b.distance_to(ring)<35 else 3.3
		var ends=[]
		for side in [-1,1]:
			var reach=radius
			for j in range(1,10):
				var ix=posmod(i+j*side,n)
				var tip=outline[ix]
				var back=tip-outline[posmod(ix-side,n)]
				var next=outline[posmod(ix+side,n)]-tip
				if back.normalized().dot(next.normalized())<.97:
					reach=min(reach,b.distance_to(tip)*.45)
					break
				if b.distance_to(tip)>radius*2.3: break
			var tip=b
			for j in range(1,10):
				var ix=posmod(i+j*side,n)
				var dest=outline[ix]
				var step=dest.distance_to(tip)
				if step>=reach:
					tip=tip.linear_interpolate(dest,reach/step)
					break
				skip[ix]=true
				reach-=step
				tip=dest
			ends.append(tip)
		var points=[]
		for j in range(9):
			var t=j/8.0
			points.append(ends[0].linear_interpolate(b,t).linear_interpolate(b.linear_interpolate(ends[1],t),t))
		arcs[i]=points
	var rounded=PoolVector2Array()
	for i in range(n):
		if arcs.has(i):
			for p in arcs[i]: rounded.append(p)
		elif not skip.has(i): rounded.append(outline[i])
	outline=rounded

func offset(t):
	return -60+12*smoothstep(.276,.37,t)

func prepare(R):
	if not outline.empty(): return
	ring=flat(R.at(R.RING,-64))
	var frame=R.shop_frame()
	door=flat(frame.origin)
	axis=flat(frame.basis.x)
	inward=flat(-frame.basis.z)
	for j in range(128):
		outline.append(ring+Vector2.RIGHT.rotated(j*TAU/128)*OUTER)
	# An inland bend gives the parking court room for two rows and an aisle.
	for i in range(13,83):
		var t=i*STATION
		route.append(flat(R.at(t,offset(t))))
	var start=route[-1]
	var handle=start+(start-route[-2]).normalized()*18
	for j in range(1,17):
		var t=j/16.0
		var u=1-t
		route.append(start*u*u*u+handle*3*u*u*t+shop(0,-18)*3*u*t*t+door*t*t*t)
	var left=[]
	var right=[]
	for i in range(route.size()):
		var delta=route[min(i+1,route.size()-1)]-route[max(i-1,0)]
		var wing=delta.normalized().tangent()*LANE
		left.append(route[i]-wing)
		right.push_front(route[i]+wing)
	join(left+right)
	join([Vector2(427,110),Vector2(455,110),Vector2(455,125),Vector2(427,125)])
	join(rectangle(LOT))
	# The ends exactly match stations where the race-side rail is absent.
	for t in R.EXITS:
		var first=int(ceil((t-.026)/STATION))
		var last=int(ceil((t+.026)/STATION))
		edges.append([first,last])
		var mouth=[]
		for i in range(first,last+1): mouth.append(flat(R.at(i*STATION,-8.6)))
		for i in range(last,first-1,-1): mouth.append(flat(R.at(i*STATION,-48)))
		join(mouth)
	fillet(R)
	triangles=Geometry.triangulate_polygon(outline)
	assert(triangles.size()==3*(outline.size()-2))
	# Pre-index non-horizontal edges by ordinate. Half-open intervals
	# count a shared vertex once, even on the exact height of a kerb join.
	for j in range(144): zones.append([])
	for i in range(outline.size()):
		var a=outline[i]
		var b=outline[(i+1)%outline.size()]
		if a.y==b.y: continue
		var slope=(b.x-a.x)/(b.y-a.y)
		var edge=[min(a.y,b.y),max(a.y,b.y),a.x,a.y,slope]
		for j in range(int(edge[0]*.5),int(edge[1]*.5)+1): zones[j].append(edge)
	# Static obstacles use their actual rectangular footprints. The aisle
	# and reverse lane through the full width of the entrance stay open.
	solids=[MEDIAN, Rect2(447,85,25,2.2), Rect2(447,85,1.7,20), Rect2(470.3,85,1.7,20)]
	for p in BAYS: solids.append(Rect2(p-Vector2(2.56,1.08),Vector2(5.12,2.16)))

func in_lane(p):
	var dist=p.distance_squared_to(ring)
	if dist<31.98*31.98: return dist>=ISLAND*ISLAND
	var n=int(floor(p.y*.5))
	if n<0 or n>=zones.size(): return false
	var on_road=false
	for e in zones[n]:
		if p.y>=e[0] and p.y<e[1] and p.x<e[2]+(p.y-e[3])*e[4]:
			on_road=not on_road
	return on_road

func inside(p):
	return ROOF.has_point(flat(p)) and p.y<LEVEL+5.7

func obstacle(p,end=Vector2.ZERO,across=Vector2.ZERO):
	# Project the oriented hull against the island and dock stop line.
	if p.distance_squared_to(ring)<81.0:
		var delta=ring-p
		for side in [end,across]:
			var unit=side.normalized()
			delta-=unit*clamp(delta.dot(unit),-side.length(),side.length())
		if delta.length_squared()<ISLAND*ISLAND: return true
	# Do not extend the stop line past the A1 building onto the main road.
	if p.y>217 and abs((p-door).dot(axis))<14:
		if (p-door).dot(inward)+abs(end.dot(inward))+abs(across.dot(inward))>-.32: return true
	if p.x<437 or p.y<82 or p.y>142: return false
	# SAT keeps the narrow median and parked corners solid even at an
	# oblique angle where none of the six road-edge probes would hit.
	var size=end.abs()+across.abs()
	for box in solids:
		var half=box.size*.5
		var delta=p-box.position-half
		if abs(delta.x)>half.x+size.x or abs(delta.y)>half.y+size.y: continue
		if abs(delta.dot(end))>end.length_squared()+half.dot(end.abs()): continue
		if abs(delta.dot(across))>across.length_squared()+half.dot(across.abs()): continue
		return true
	return false

# Pull the chase camera in before the rear/side walls, using the open
# frontage as the entrance. Raise it as it approaches the bumper.
func garage_eye(from,eye):
	var start=flat(from)
	var end=flat(eye)
	if not ROOF.grow(8).has_point(start): return eye
	var body=ROOF.grow(-1.99)
	body.size.y+=2.5
	if not body.has_point(start) and start.y<105: return eye
	var t=1.0
	for j in range(1,19):
		var p=start.linear_interpolate(end,j/18.0)
		if p.y>105.5: continue
		if not body.has_point(p) and ROOF.grow(.7).has_point(p):
			t=(j-1)/18.0
			break
	return world(start.linear_interpolate(end,t),eye.y-LEVEL+(1-t)*1.85)
