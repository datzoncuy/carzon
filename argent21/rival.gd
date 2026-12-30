extends Reference
const ROLES=["Professional","Opportunist","Strategist","Aggressor","Wildcard"]
const LEVELS=["Easy","Normal","Hard","Expert"]
var role
var delay
var tempo
var style
var home
var goal
var target=-1
var cooldown=0
var stats={}
var close=false
var blocked=0
var last_cancel=-99999
var events=[]
var wiggle
var stuck=0
var envelope=[]
var target_speed=0.0
var lookahead=0.0
var ticks_driven=0
func racing_inputs(r,me,pace):
	var t=r.R.angle(me.pos)
	var index=wrapf(t,0,TAU)*r.pace_map.N/TAU
	var k=int(index)%r.pace_map.N
	var arc=r.pace_map.arc[k]
	var bend=r.pace_map.curvature[k]
	var speed_limit=lerp(envelope[k],envelope[(k+1)%r.pace_map.N],fposmod(index,1.0))
	target_speed=min(me.TOP[me.variant],speed_limit*sqrt(me.traction)*clamp(1+(pace-1)*.62,.88,1.0 if me.GRIP[me.variant]<12 else 1.032))
	if (r.port or r.vale) and me.traction<1:
		target_speed*=1.0-0.34*(1.0-me.traction)
	if me.GRIP[me.variant]<12:
		# Leave recovery grip for the heavier and oversteering chassis.
		target_speed*=1.0-.09*smoothstep(.16,.62,abs(me.steer))
	lookahead=(5.6+abs(me.speed)*.447)*clamp(1.05-4*bend,.75,1.0)
	var next=t+TAU*lookahead/(r.pace_map.N*arc)
	var aim=r.R.at(next,me.lane)-me.pos
	var error=wrapf(atan2(-aim.x,-aim.z)-me.yaw,-PI,PI)
	var steer=clamp(atan(2*me.WHEELBASE*sin(error)/max(3.0,aim.length()))/me.lock_angle(),-1,1)
	if r.port and me.traction<1 and (abs(r.R.lateral(me.pos))>5.7 or me.impact>0):
		return Vector3(0 if me.speed>4 else .32,0,steer)
	var diff=target_speed-me.speed
	return Vector3(clamp(.55+diff*.69,0,1),clamp(-diff*.57,0,1),steer)

func setup(kind,difficulty,start,rng):
	role=kind
	home=start
	goal=home
	delay=[14,10,7,5][difficulty]+rng.randi_range(0,3)
	tempo=[.76,.91,.99,1.065][difficulty]*[1.03,.994,1.01,1.024,.984][kind]*rng.randf_range(.982,1.017)
	style=[.62,.37,.52,.89,.72][kind]+rng.randf_range(-.07,.07)
	wiggle=rng.randf_range(0,TAU)
	stats={"personality":ROLES[role],"reaction_ticks":delay,"pace":tempo,"risk":style,"attempts":0,"success":0,"cancel":0,"retry":0,"near_miss":0,"collisions":0,"resets":0}

func mark(t,key,other):
	stats[key]+=1
	if events.size()<64: events.append([t,key,other])

# Evaluate both ends of the candidate lane and predict encroachment.
func safe(r,i,lane):
	var me=r.grid[i]
	for j in range(r.count):
		if j==i or r.times[j]>0: continue
		var other=r.grid[j]
		var delta=other.pos-me.pos
		if delta.length_squared()>900: continue
		var gap=me.forward().dot(delta)
		var side=r.side[j]
		var next=side+r.side_velocity[j]*.49
		if min(abs(side-lane),abs(next-lane))>2.28 and (side-lane)*(next-lane)>0: continue
		var future=gap+(other.speed-me.speed)*(.88-.3*style)
		if min(gap,future)<7.5 and max(gap,future)>-6: return false
	return true

func decide(r,i):
	var me=r.grid[i]
	var gap=40.0
	var front=-1
	var rear=false
	var near=false
	for j in range(r.count):
		if j==i or r.times[j]>0: continue
		var delta=r.grid[j].pos-me.pos
		if delta.length_squared()>1600: continue
		var ahead=me.forward().dot(delta)
		var across=abs(r.side[j]-r.side[i])
		if delta.length_squared()<26 and across>2 and across<2.65: near=true
		if ahead<0 and ahead> -15: rear=true
		if ahead>0 and ahead<gap and across<2.4:
			gap=ahead
			front=j
	if near and not close: mark(r.ticks,"near_miss",front)
	close=near
	cooldown=max(0,cooldown-delay)
	var t=r.R.angle(me.pos)
	var bend=wrapf(r.R.direction(t+.14)-r.R.direction(t),-PI,PI)
	var width=4.45 if r.port else 2.04
	if not envelope.empty(): width=3.5 if r.port else 1.75
	if target>=0:
		if r.times[target]>0 or (r.grid[target].pos-me.pos).length_squared()>4900:
			mark(r.ticks,"cancel",target)
			target=-1
			cooldown=100
		elif r.current[i]-r.current[target]>5.1/r.R.radius(t):
			mark(r.ticks,"success",target)
			target=-1
			cooldown=68
		elif not safe(r,i,goal):
			mark(r.ticks,"cancel",target)
			last_cancel=r.ticks
			target=-1
			goal=clamp(r.side[i],-width,width)
			if safe(r,i,home): goal=home
			cooldown=78
			blocked=1
	if target<0 and cooldown==0:
		var desired=home
		if role==0: desired=clamp(home-bend*1.85,-width,width)
		if role==2: desired=clamp(home+bend*2.2,-width,width)
		if role==4: desired=clamp(home+.68*sin(.017*r.ticks+wiggle),-width,width)
		if rear and role==3 and not r.free_drive: desired=home*.54
		if safe(r,i,desired): goal=desired
		var reach=(11+style*12)*me.traction
		if (envelope.empty() or abs(bend)<.31) and front>=0 and gap<reach and me.speed>4 and me.speed>r.grid[front].speed-.35 and (role!=2 or abs(bend)<.38 or gap<9):
			var sign_side=-1 if r.side[front]>=0 else 1
			for candidate in [width*sign_side,-width*sign_side,0]:
				if abs(candidate-r.side[front])<2.7 or not safe(r,i,candidate): continue
				goal=candidate
				target=front
				if blocked: mark(r.ticks,"retry",front)
				blocked=0
				mark(r.ticks,"attempts",front)
				break
	return front

func drive(r,i):
	var me=r.grid[i]
	if r.ticks==1 or (r.ticks+3*i)%delay==0: decide(r,i)
	var lateral_speed=2.3+style*1.9
	if not envelope.empty(): lateral_speed*=1.0-.56*smoothstep(24.0,37.0,me.speed)
	if (r.port or r.vale) and not envelope.empty() and me.traction<1:
		# Leave grip for braking and steering when crossing lanes on wet pavement.
		lateral_speed*=me.traction*me.traction
	me.lane=move_toward(me.lane,goal,lateral_speed/60.0)
	var pace=tempo*(.72 if r.free_drive else 1.0)
	if role==4 and sin(.013*r.ticks+wiggle)>.96: pace*=.88
	ticks_driven+=1
	var u=me.test_inputs(pace) if envelope.empty() else racing_inputs(r,me,pace)
	if envelope.empty(): target_speed=me.requested_speed
	for j in range(r.count):
		if j==i or r.times[j]>0: continue
		var delta=r.grid[j].pos-me.pos
		if delta.length_squared()>529: continue
		var gap=me.forward().dot(delta)
		if gap<=0 or abs(r.side[j]-r.side[i])>2.22: continue
		var closing=me.speed-r.grid[j].speed
		if not envelope.empty() and gap<7.0+max(0,closing)*1.14 and closing>-.4:
			u.x=0
			u.y=max(u.y,clamp((closing+6.3-gap)*.29,0,1))
		elif gap<5.0+max(0,closing)*.93+me.speed*.093 and closing>-.5:
			u.x=0
			u.y=clamp((closing+6.0-gap)*.3,0,1)
	if ticks_driven%30==1:
		stats.drive_ticks=ticks_driven
		stats.target_kmh=target_speed*3.6
		stats.actual_kmh=me.speed*3.6
		stats.lookahead_m=lookahead if not envelope.empty() else (7.5+abs(me.speed)*.56 if r.port else 6+abs(me.speed)*.52)
		stats.controls=[u.x,u.y,u.z]
	return u
