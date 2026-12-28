extends Reference
# Only used on the 60 Hz human input path. No automatic braking or passing.
var feed=0.0
var correction=0.0
var backing=false
var previous_lane=0.0
var steering_hold=0
func clear():
	feed=0
	correction=0
	backing=false
	steering_hold=0
	previous_lane=0

func apply(r,axes,lever,level):
	var car=r.player
	car.handbrake=lever and car.speed>5.0 and axes.y==0
	var steer=abs(axes.z)>.025
	var t=r.R.angle(car.pos)
	var side=r.R.lateral(car.pos)
	var has_lane=abs(side)<(7.1 if r.port else 4.2) and not (r.port and r.free_drive and r.R.exit_at(t))
	var heading=wrapf(r.R.direction(t)-car.yaw,-PI,PI)
	if car.speed<-.12: backing=true
	if backing and car.speed>=-.1 and axes.x>0: backing=false
	if steer or lever or feed<.01:
		previous_lane=clamp(side,-3.9 if r.port else -2.2,3.9 if r.port else 2.2)
		steering_hold=18
	steering_hold=max(0,steering_hold-1)
	if axes.y>0 or lever or backing or not level or r.recovery>0 or r.times[0]>0 or abs(heading)>1.38:
		feed=0
		correction=0
		if axes.y>0: axes.x=0
		return axes
	feed=move_toward(feed,[0,.60,.82,1.0][level],.042)
	axes.x=max(axes.x,feed)
	if steer or steering_hold or not has_lane or abs(heading)>.45 or car.speed<4:
		correction=0
		return axes
	var look=8.0+car.speed*.42
	var units=r.R.at(t+.005).distance_to(r.R.at(t-.005))*100
	var to=r.R.at(t+look/max(1,units),previous_lane)-car.pos
	var err=wrapf(atan2(-to.x,-to.z)-car.yaw,-PI,PI)
	correction=move_toward(correction,clamp(2.3*err,-.185,.185),.012)
	axes.z=correction
	return axes
