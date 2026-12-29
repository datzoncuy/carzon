extends Reference
# Polar chainage, in radians. The service quay is open through three gates.
const HALF=8.5
const PLAN=preload("res://district_plan.tres")
const RING=.08
const EXITS=[RING,.34,.62]
static func radius(t):
	return 422.0+53*cos(2*t)+34*sin(4*t)-23*cos(6*t)+11*sin(9*t)+32*exp(-pow((wrapf(t,0,TAU)-1.58)*11,2))
static func height(t,_side=0):
	return 3.5+21*smoothstep(2.94,3.49,t+TAU if t<0 else t)*(1-smoothstep(3.64,4.17,t+TAU if t<0 else t))
static func at(t,side=0.0,lift=0.0):
	var r=radius(t)+side
	return Vector3(r*cos(t),height(t)+lift,-r*sin(t))
static func angle(p):
	return atan2(-p.z,p.x)
static func direction(t):
	var v=at(t+.001)-at(t-.001)
	return atan2(-v.x,-v.z)
static func lateral(p):
	return Vector2(p.x,p.z).length()-radius(angle(p))
static func floor_at(p):
	return height(angle(p))
static func apron(t):
	return t>.162 and t<.31
static func exit_at(t):
	for a in EXITS:
		if abs(t-a)<.026: return true
	return false
static func allowed(p,forward=Vector3.ZERO):
	var t=angle(p)
	var s=lateral(p)
	if abs(s)<HALF-3.5: return true
	if t<-.01 or t>.72 or s>0 or s< -111:
		return abs(s)<HALF-1.31
	if PLAN.outline.empty(): PLAN.prepare(load("res://velora.gd"))
	var point=PLAN.flat(p)
	var axis=PLAN.flat(forward)
	if axis.length_squared()<.5:
		return abs(s)<HALF-1.31 or (exit_at(t) and s>=-8.66) or (PLAN.in_lane(point) and not PLAN.obstacle(point))
	# Oriented envelope covering the Bravon's 2.451 m half length, trim and
	# mirrors. Check both flanks, nose and tail against the same paved edge.
	var end=axis*2.60
	var across=axis.tangent()*1.15
	for side in [-1,1]:
		var q=point+across*side
		for offset in [-end,Vector2.ZERO,end]:
			var v=q+offset
			if s> -13 and abs(lateral(PLAN.world(v)))<=8.61: continue
			if not PLAN.in_lane(v): return false
	return not PLAN.obstacle(point,end,across)
static func tunnel(t):
	t=wrapf(t,0,TAU)
	return t>4.34 and t<4.86

# Port geometry and water both use this same continuous shore profile.
# Preserve the bridge channel and the original driving ribbon.
static func outer_edge(t):
	t=wrapf(t,0,TAU)
	return 14.0+66.0*smoothstep(.48,.70,t)*(1.0-smoothstep(5.11,5.30,t))
static func inner_edge(t):
	t=wrapf(t,0,TAU)
	return -124.0-15.0*sin(t*.5)*sin(t*.5)

# Bay at warehouse 105. Z+ points out of the opening; the service road is
# slightly oblique to this wall. One frame for guidance, collision and art.
const BAY=105.0*TAU/896.0
static func shop_frame():
	var axes=Basis(Vector3.UP,BAY)
	return Transform(axes,at(BAY,-37.65)+axes.z*13)
