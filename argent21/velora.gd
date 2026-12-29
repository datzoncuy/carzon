extends Reference
# Polar chainage, in radians. The service quay is open through three gates.
const HALF=8.5
const EXITS=[.08,.34,.62]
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
	return t>.212 and t<.30
static func exit_at(t):
	for a in EXITS:
		if abs(t-a)<.026: return true
	return false
static func allowed(p):
	var t=angle(p)
	var s=lateral(p)
	if abs(s)<HALF-1.31: return true
	if t>.64 and t<.716 and s< -15:
		var q=shop_frame().xform_inv(p)
		if q.z<2.93: return false
		if q.z<17.8 and abs(q.x)<7.6: return true
	if t<.08 and p.distance_squared_to(at(.043,-48))<11.29*11.29: return true
	if t<.043 or t>.686 or s>0: return false
	if apron(t):
		var local=Basis(Vector3.UP,36*TAU/896.0).xform_inv(p-at(36*TAU/896.0,-66))
		if abs(local.x)<2.35 and (abs(abs(local.z)-4)<2.99 or abs(local.z)<1.5): return false
	return (abs(s+48)<6.8 or (exit_at(t) and s>=-48) or (apron(t) and s< -15 and s> -82))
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
