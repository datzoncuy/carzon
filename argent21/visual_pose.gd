extends Reference
# Reused display state. Never forwarded to race.step or checkpoint code.
var prev=preload("res://vehicle.gd").new()
var view=preload("res://vehicle.gd").new()
var ready=false

func remember(v):
	prev.pos=v.pos
	prev.yaw=v.yaw
	prev.pitch=v.pitch
	prev.roll=v.roll
	prev.wheel_radians=v.wheel_radians
	prev.steer=v.steer
	prev.speed=v.speed
	prev.hits=v.hits
	prev.impact=v.impact
	ready=true

func sample(v,t):
	if not ready or prev.hits!=v.hits or v.impact>prev.impact or prev.pos.distance_squared_to(v.pos)>1.44: return v
	view.pos=prev.pos.linear_interpolate(v.pos,t)
	view.yaw=lerp_angle(prev.yaw,v.yaw,t)
	view.pitch=lerp(prev.pitch,v.pitch,t)
	view.roll=lerp(prev.roll,v.roll,t)
	view.wheel_radians=lerp_angle(prev.wheel_radians,v.wheel_radians,t)
	view.steer=lerp(prev.steer,v.steer,t)
	view.speed=lerp(prev.speed,v.speed,t)
	view.variant=v.variant
	view.damage=v.damage
	view.Road=v.Road
	view.impact=v.impact
	view.brake=v.brake
	return view
