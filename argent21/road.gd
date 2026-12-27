extends Reference
# Closed, star-shaped route with a single-valued polar road envelope.
static func radius(t):
	return 114.0 + 14.0*cos(2*t) + 6.0*sin(3*t) - 3.0*sin(6*t)

static func height(t, side=0.0):
	return 14.0 + 7.0*sin(2*t+1.2) + 2.2*sin(4*t-1.6) + side*0.044*sin(3*t+1.0)

static func at(t, side=0.0, lift=0.0):
	var r = radius(t)+side
	return Vector3(r*cos(t),height(t,side)+lift,-r*sin(t))

static func direction(t):
	var v = at(t+0.002)-at(t-0.002)
	return atan2(-v.x,-v.z)

static func angle(p):
	return atan2(-p.z,p.x)

static func lateral(p):
	return Vector2(p.x,p.z).length()-radius(angle(p))

static func floor_at(p):
	var t = angle(p)
	var x = lateral(p)
	return height(t,x)+sin(t*159)*0.011+max(0.0,abs(x)-4.85)*0.05*sin(t*296)
