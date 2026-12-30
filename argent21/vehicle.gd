extends Reference
const Lake=preload("res://road.gd")
const Port=preload("res://velora.gd")
const Vale=preload("res://vale_route.tres")
var Road=Lake
var free_drive=false
var traction=1.0
var manual=false
var selected_gear=1
var damage=0
const MASS=[1280,1620,1160,1375,1245,1545,1810]
const POWER=[208,302,185,409,249,323,358]
const TORQUE=[330,480,308,531,395,465,675]
const RED=[9.0,9.0,9.0,10.5,8.6,9.7,10.0]
const TOP=[41,46,38,57,44,50,49]
const TURN=[.56,.49,.59,.52,.62,.54,.47]
const GRIP=[12.9,11.85,13.6,14.9,11.3,14.25,11.65]
func shift(change):
	if manual and speed>=0:
		var n=int(clamp(selected_gear+change,1,6))
		if speed<(n+.47)*RED[variant]:
			shifted=n!=selected_gear
			selected_gear=n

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
var handbrake=false
var slide=0.0
var slide_side=0.0
var rear_slip=0.0
var burn=0.0
var drift_load=0.0
var heat=0.0
var accent=0.0
var loaded=false
var shifted=false
var ignitions=0
var ignition_ttl=0.0
var fueled=0.0
var requested_speed=0.0
var drift = 0.0
var yaw_rate = 0.0
var load_front = 0.5
var accel = 0.0
var lane = 1.65

func reset(t=0.0):
	pos = Road.at(t,lane)
	damage=0
	ignition_ttl=0.0
	fueled=0.0
	rear_slip=0
	burn=0
	drift_load=0
	heat=0
	accent=0
	loaded=false
	shifted=false
	selected_gear=1
	handbrake=false
	slide=0
	slide_side=0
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
	return -1 if speed < -0.12 else (selected_gear if manual else int(clamp(1+floor(speed/RED[variant]),1,6)))

func rpm():
	return 915.0 + abs(speed)/(1+0.7*(abs(gear())-1))*[387,322,427,505,412,375,267][variant] + throttle*540

func lock_angle():
	return [0.56,0.49,0.59,.52,.62,.54,.47][variant]/(1+abs(speed)*0.095)

# Arcade flame envelope, independent of render cadence. The coast floor
# requires a previous combustion event (a car placed on a slope stays cold).
func exhaust(old_gear,gas):
	ignition_ttl=max(0,ignition_ttl-STEP)
	var moving=smoothstep(.01,.42,speed)
	var demand=max(gas,drift_load*smoothstep(4,9,speed)) if handbrake else gas
	drift_load=0.0
	var work=clamp(rpm()/7800.0,.14,1.0)
	var lift=fueled>.61 and demand<.24
	fueled=demand
	if moving==0 or brake or impact>0:
		heat=0
		burn=0
		accent=0
		loaded=false
		shifted=false
		return
	loaded=moving>0 and demand>.05
	var upshift=loaded and (shifted or old_gear<gear())
	if upshift: accent=.13
	if (lift or upshift) and ignition_ttl<=0 and speed>7 and heat>.46 and rpm()>2350:
		ignitions+=1
		ignition_ttl=.29+.027*((variant+ignitions)%5)
		accent=.28 if lift else .19
	shifted=false
	accent=max(0,accent-STEP)
	var fuel=sqrt(demand)*(.79+.21*work)
	heat=lerp(heat,fuel, .16 if fuel>heat else .015)
	var coast=(.14*smoothstep(.4,13,speed)+.30*heat) if burn>.005 else 0.0
	var target=moving*min(1.0,max(fuel,coast)+accent)
	burn=lerp(burn,target,.39 if target>burn else .14)

# A bicycle model with speed-dependent rack, gravity, rolling and aero losses.
func step(gas,pedal,wheel):
	var old_gear=gear()
	steer = move_toward(steer,clamp(wheel,-1,1),STEP*([3.8,2.92,4.35,4.15,4.8,3.52,2.68][variant] if wheel else 5.0))
	throttle = gas
	brake = pedal > 0.0
	var old = speed
	var slope = (Road.floor_at(pos+forward())-Road.floor_at(pos-forward()))*0.5
	var acc = -sign(speed)*(0.42+speed*speed*0.0029)-slope*9.81
	var shoulder=clamp((abs(Road.lateral(pos))-(99 if free_drive and Road==Port else (7.4 if Road==Port else 3.78)))*1.6,0.0,1.0)
	var grip=GRIP[variant]*traction*(1.0-0.25*shoulder)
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
			var drive=min(grip*(1.26-load_front),[8.65,10.8,7.95,13.65,9.62,12.44,12.85][variant]-min(abs(speed)*0.116,5.2))
			if variant>=3:
				var torque_limit=TORQUE[variant]*36.0/MASS[variant]
				drive=min(drive,min(torque_limit,POWER[variant]*940.0/(MASS[variant]*max(1,abs(speed)))))
			if manual:
				var ratio=speed/RED[variant]
				drive*=clamp(1.15-abs(selected_gear-1-ratio)*.31,.23,1)*clamp((selected_gear+.24-ratio)*7,0,1)
			speed = clamp(speed+(gas*drive+acc)*STEP,-8.3,TOP[variant])
	accel=lerp(accel,(speed-old)/STEP,0.23)
	load_front=clamp([0.48,0.54,0.58,.43,.51,.56,.55][variant]-accel*0.018,0.27,0.76)
	# Slip angle beta = heading - course. Keep a signed, continuous course
	# across rack reversals. Saturated steering is NOT rear breakaway.
	var release=handbrake and speed>5 and not brake
	var entry=smoothstep(5.0,14.0,speed)*smoothstep(.09,.61,abs(steer))
	if release and slide<.04 and entry>.01: slide_side=sign(steer)
	var counter=max(0,-steer*slide_side)
	var loose=clamp(1.14-.016*GRIP[variant]+(1-traction)*.23,.75,1.08)
	slide=move_toward(slide,entry*loose if release and counter==0 else 0.0,STEP*((3.26 if release else 2.0)+counter*3.6))
	if release: speed=max(0,speed-STEP*(2.72+slide*1.68))
	var wanted = speed*tan(steer*lock_angle())/WHEELBASE
	var available=grip*sqrt(max(0.23,1.0-pow(accel/grip,2)))
	var limit=available/max(1.0,abs(speed))
	yaw_rate=lerp(yaw_rate,clamp(wanted,-limit,limit),[0.32,0.245,0.36,.38,.30,.317,.222][variant])
	var demand=clamp(yaw_rate*abs(speed)/grip,-1.0,1.0)
	var compliance=[.034,.044,.028,.032,.059,.027,.052][variant]
	var equilibrium=demand*compliance*(1.0+.66*(1-traction))
	# The rear loses aligning force under lock. Yaw continues while the
	# ground velocity lags; countersteering restores grip before release.
	var balance=[.75,.66,.58,.72,1.0,.55,.90][variant]
	var torque=slide*balance*slide_side*clamp(1440.0/MASS[variant],.8,1.12)
	var rate=clamp(yaw_rate+torque*min(.96,limit*1.51)*(1-counter),-1.55,1.55)
	var loss=slide*slide*(3.0-2.0*slide)
	var rear_force=lerp(10.8,1.78,loss)+counter*4.4
	var course_rate=rate*(1.0-.93*loss)+(drift-equilibrium)*rear_force
	drift+=STEP*(rate-course_rate)
	var bound=.16+balance*.37
	drift=clamp(drift,-bound,bound)
	var prior_yaw=yaw
	yaw = wrapf(yaw+rate*STEP,-PI,PI)
	var origin=pos
	var velocity=forward().rotated(Vector3.UP,-drift)*speed
	pos+=velocity*STEP
	# Tangential velocity at the rear axle, not steering saturation.
	rear_slip=velocity.dot(forward().cross(Vector3.UP))+rate*WHEELBASE*.5
	slip=lerp(slip,clamp(abs(rear_slip)*.22,0,1),.22)
	exhaust(old_gear,gas)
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
	var edge=8.5 if Road==Port else 5.59
	if free_drive and Road==Port:
		if not Port.allowed(pos,f):
			pos=origin
			yaw=prior_yaw
			yaw_rate=0
			slide=0
			drift=0
			rear_slip=0
			burn=0
			if impact<=0:
				hits+=1
				damage=min(3,damage+1)
				impact=1
			speed*=-.18
	elif abs(side)>edge-2.35:
		for x in [-WIDTH,WIDTH]:
			for z in [-LENGTH,LENGTH]:
				var s = Road.lateral(pos+f*z+right*x)
				var excess = s-clamp(s,-edge,edge)
				if abs(excess)>abs(push):
					push = excess
	if push!=0:
		rear_slip=0
		burn=0
		slide=0
		drift=0
		pos -= (Road.normal(t) if Road==Vale else Vector3(cos(t),0,-sin(t)))*(push+sign(push)*0.025)
		var error = wrapf(yaw-Road.direction(t),-PI,PI)
		if abs(error)>PI/2:
			error -= sign(error)*PI
		if impact<=0:
			hits += 1
			damage=min(3,damage+1)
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
		var target = h + front*acc*0.004 - side*lateral*0.004*(1+.43*slide)
		if snap:
			spring[i] = target
			vertical[i] = 0.0
		else:
			vertical[i] += ((target-spring[i])*[410,332,365,475,352,395,318][variant]-vertical[i]*[29,25,27,32,24,30,26][variant])*STEP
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
	var meters=Road.radius(t)
	if Road==Port:
		meters=max(250.0,(Road.at(t+.005)-Road.at(t-.005)).length()*100)
		look=7.5+abs(speed)*.56
	var aim = Road.at(t+look/meters,lane+0.32*sin(t*5))-pos
	var error = wrapf(atan2(-aim.x,-aim.z)-yaw,-PI,PI)
	var curve = abs(wrapf(Road.direction(t+0.22)-Road.direction(t),-PI,PI))
	var target = clamp(30-21*curve,14,26)*tempo
	if Road==Port:
		var curve2=abs(wrapf(Road.direction(t+.09)-Road.direction(t),-PI,PI))
		target=clamp(39-35*max(curve2,.72*curve),13,37)*tempo
		if wrapf(t,0,TAU)>1.36 and wrapf(t,0,TAU)<1.7: target=min(target,17.0)
	if Road==Vale:
		var station=int(fposmod(t*Vale.N/TAU,Vale.N))%Vale.N
		target=Vale.pace[station]*min(1.0,tempo)
	target*=sqrt(traction)
	requested_speed=target
	return Vector3(clamp((target-speed)*0.85+0.26,0,1),clamp((speed-target)*0.6,0,1),clamp(atan(2*WHEELBASE*sin(error)/look)/lock_angle(),-1,1))
