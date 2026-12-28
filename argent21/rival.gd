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
		if front>=0 and gap<reach and me.speed>4 and me.speed>r.grid[front].speed-.35 and (role!=2 or abs(bend)<.38 or gap<9):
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
	me.lane=move_toward(me.lane,goal,(2.3+style*1.9)/60.0)
	var pace=tempo*(.72 if r.free_drive else 1.0)
	if role==4 and sin(.013*r.ticks+wiggle)>.96: pace*=.88
	var u=me.test_inputs(pace)
	for j in range(r.count):
		if j==i or r.times[j]>0: continue
		var delta=r.grid[j].pos-me.pos
		if delta.length_squared()>529: continue
		var gap=me.forward().dot(delta)
		if gap<=0 or abs(r.side[j]-r.side[i])>2.22: continue
		var closing=me.speed-r.grid[j].speed
		if gap<5.0+max(0,closing)*.93+me.speed*.093 and closing>-.5:
			u.x=0
			u.y=clamp((closing+6.0-gap)*.3,0,1)
	return u
