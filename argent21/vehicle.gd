extends Reference
const Road = preload("res://road.gd")
const WHEELBASE = 2.68
const STEP = 1.0/60.0
const WIDTH = 0.99
const LENGTH = 2.10
var pos = Vector3.ZERO
var yaw = 0.0
var pitch = 0.0
var roll = 0.0
var speed = 0.0
var steer = 0.0
var brake = false
var reverse_hold = 0.0
var spring = [0.0,0.0,0.0,0.0]
var vertical = [0.0,0.0,0.0,0.0]
var hits = 0
var impact = 0.0
var slip = 0.0
var throttle = 0.0
var wheel_radians = 0.0
var distance = 0.0
var variant = 0
var drift = 0.0
var yaw_rate = 0.0
var load_front = 0.5
var accel = 0.0
var lane = 1.65

func reset(t=0.0):
	pos = Road.at(t,lane)
	yaw_rate=0
	drift=0
	accel=0
	load_front=0.5
	yaw = Road.direction(t)
	speed = 0.0
	steer = 0.0
	reverse_hold = 0.0
	impact = 0.0
	slip = 0.0
	throttle = 0.0
	brake = false
	suspension(0,0,true)

func forward():
	return Vector3(-sin(yaw),0,-cos(yaw))

func gear():
	return -1 if speed < -0.12 else int(clamp(1+floor(speed/9.0),1,6))

func rpm():
	return 915.0 + abs(speed)/(1+0.7*(abs(gear())-1))*[387,322,427][variant] + throttle*540

func lock_angle():
	return [0.56,0.49,0.59][variant]/(1+abs(speed)*0.095)

# A bicycle model with speed-dependent rack, gravity, rolling and aero losses.
func step(gas,pedal,wheel):
	steer = move_toward(steer,clamp(wheel,-1,1),STEP*([3.8,2.92,4.35][variant] if wheel else 5.0))
	throttle = gas
	brake = pedal > 0.0
	var old = speed
	var slope = (Road.floor_at(pos+forward())-Road.floor_at(pos-forward()))*0.5
	var acc = -sign(speed)*(0.42+speed*speed*0.0029)-slope*9.81
	var shoulder=clamp((abs(Road.lateral(pos))-3.78)*1.6,0.0,1.0)
	var grip=[12.9,11.85,13.6][variant]*(1.0-0.25*shoulder)
	# Reduced combined traction during braking and on the dusty shoulder.
	var brake_limit=grip*sqrt(max(0.29,1-pow(clamp(speed*yaw_rate/grip,-0.93,0.93),2)))
	if brake:
		if speed>0.05:
			speed = max(0.0,speed-STEP*(brake_limit*pedal+9.81*slope))
			reverse_hold = 0.0
		else:
			reverse_hold += STEP
			speed = max(-8.3,speed-STEP*4.3*pedal) if reverse_hold>0.38 else min(speed,0.0)
	else:
		reverse_hold = 0.0
		if speed<0 and gas>0:
			speed = min(0.0,speed+STEP*11)
		elif abs(speed)<0.08 and gas==0:
			speed = 0.0
		else:
			var drive=min(grip*(1.26-load_front),[8.65,10.8,7.95][variant]-min(abs(speed)*0.116,5.2))
			speed = clamp(speed+(gas*drive+acc)*STEP,-8.3,[41,46,38][variant])
	accel=lerp(accel,(speed-old)/STEP,0.23)
	load_front=clamp([0.48,0.54,0.58][variant]-accel*0.018,0.27,0.76)
	var wanted = speed*tan(steer*lock_angle())/WHEELBASE
	var available=grip*sqrt(max(0.23,1.0-pow(accel/grip,2)))
	var limit=available/max(1.0,abs(speed))
	yaw_rate=lerp(yaw_rate,clamp(wanted,-limit,limit),[0.32,0.245,0.36][variant])
	var rate=yaw_rate
	slip=lerp(slip,clamp(abs(wanted-rate)*abs(speed)/grip,0,1),0.22)
	drift=lerp(drift,sign(rate)*slip*[0.13,0.24,0.09][variant],0.13)
	yaw = wrapf(yaw+rate*STEP,-PI,PI)
	pos += forward().rotated(Vector3.UP,-drift)*speed*STEP
	wheel_radians = fmod(wheel_radians+speed*STEP/0.345,TAU)
	distance += abs(speed)*STEP
	impact = max(0.0,impact-STEP*3)
	# Swept containment: travel per tick <=0.77 m. Project all four
	# bumper corners back inside the continuous rail, retain tangential speed.
	var f = forward()
	var right = Vector3(-f.z,0,f.x)
	var t = Road.angle(pos)
	var side = Road.lateral(pos)
	var push = 0.0
	if abs(side)>3.25:
		for x in [-WIDTH,WIDTH]:
			for z in [-LENGTH,LENGTH]:
				var s = Road.lateral(pos+f*z+right*x)
				var excess = s-clamp(s,-5.59,5.59)
				if abs(excess)>abs(push):
					push = excess
	if push!=0:
		pos -= Vector3(cos(t),0,-sin(t))*(push+sign(push)*0.025)
		var error = wrapf(yaw-Road.direction(t),-PI,PI)
		if abs(error)>PI/2:
			error -= sign(error)*PI
		if impact<=0:
			hits += 1
			impact = 1.0
		speed *= clamp(abs(cos(error))*0.96,0.22,0.96)
		yaw -= 0.42*error
	suspension(clamp((speed-old)/STEP,-14,10),rate*speed,false)

func suspension(acc,lateral,snap):
	var f = forward()
	var right = Vector3(-f.z,0,f.x)
	for i in range(4):
		var front = 1 if i<2 else -1
		var side = -1 if i%2==0 else 1
		var h = Road.floor_at(pos+f*(front*WHEELBASE/2)+right*(side*0.83))
		var target = h + front*acc*0.004 - side*lateral*0.004
		if snap:
			spring[i] = target
			vertical[i] = 0.0
		else:
			vertical[i] += ((target-spring[i])*[410,332,365][variant]-vertical[i]*[29,25,27][variant])*STEP
			spring[i] += vertical[i]*STEP
	var front_y = 0.5*(spring[0]+spring[1])
	var back_y = 0.5*(spring[2]+spring[3])
	pos.y = lerp((front_y+back_y)/2,Road.floor_at(pos),0.76)
	pitch = atan2(front_y-back_y,WHEELBASE)
	roll = atan2(spring[1]+spring[3]-spring[0]-spring[2],3.32)

# Repeatable timed driving through the same inputs as manual play.
func test_inputs(tempo=1.0):
	var t = Road.angle(pos)
	var look = 6.0+abs(speed)*0.52
	var aim = Road.at(t+look/Road.radius(t),lane+0.32*sin(t*5))-pos
	var error = wrapf(atan2(-aim.x,-aim.z)-yaw,-PI,PI)
	var curve = abs(wrapf(Road.direction(t+0.22)-Road.direction(t),-PI,PI))
	var target = clamp(30-21*curve,14,26)*tempo
	return Vector3(clamp((target-speed)*0.85+0.26,0,1),clamp((speed-target)*0.6,0,1),clamp(atan(2*WHEELBASE*sin(error)/look)/lock_angle(),-1,1))
