extends Reference
const Lake=preload("res://road.gd")
const Port=preload("res://velora.gd")
const Vale=preload("res://vale_route.tres")
const V=preload("res://vehicle.gd")
const Brain=preload("res://rival.gd")
const DT=1.0/60.0
var R=Lake
var SECTORS=8
var player=V.new()
var cpu=V.new()
var grid=[player,cpu,V.new(),V.new(),V.new(),V.new()]
var minds=[]
var pace_map=preload("res://pace.gd").new()
var count=2
var rounds=1
var port=false
var vale=false
var free_drive=false
var weather=preload("res://climate.gd").new()
var ticks=0
var current=[]
var last=[]
var gates=[]
var times=[]
var lap_times=[]
var side=[]
var side_velocity=[]
var penalty=0
var invalid=false
var touches=0
var assisted=false
var split=0.0
var recovery=0
var wrong_way=false
var number=32
var level=1
var contacts={}
var laps_start=[]
var identities=[]

func begin(model,city=false,total=2,laps=1,difficulty=1,seed_value=32,free=false,first_role=-1):
	port=int(city)==1
	vale=int(city)==2
	free_drive=free
	R=Vale if vale else (Port if port else Lake)
	SECTORS=Vale.SECTORS if vale else (14 if port else 8)
	count=int(clamp(total,1,6))
	rounds=laps
	level=difficulty
	if level>=2 and not free and count>1: pace_map.prepare(R)
	number=seed_value
	var rng=RandomNumberGenerator.new()
	rng.seed=number
	var models=[0,1,2,3,4,5,6]
	models.erase(model)
	var roles=[0,1,2,3,4]
	minds=[null]
	ticks=0
	current=[]
	last=[]
	gates=[]
	times=[]
	side=[]
	side_velocity=[]
	lap_times=[]
	laps_start=[]
	contacts.clear()
	for i in range(6):
		var v=grid[i]
		v.Road=R
		v.free_drive=free
		v.manual=false
		v.traction=1.0
		v.variant=model if i==0 else models[rng.randi_range(0,models.size()-1)]
		models.erase(v.variant)
		v.lane=(1.65 if i%2==0 else -1.65)*(1.38 if port else 1)
		var t=-(int(i/2)*7.2)/R.radius(0)
		if free: t=-i*.12
		v.reset(t)
		v.distance=0
		v.hits=0
		v.wheel_radians=0
		current.append(t)
		last.append(t)
		side.append(v.lane)
		side_velocity.append(0.0)
		gates.append(0)
		times.append(0.0)
		lap_times.append([])
		laps_start.append(0.0)
		if i>0:
			var kind=first_role if i==1 and first_role>=0 else roles[rng.randi_range(0,roles.size()-1)]
			roles.erase(kind)
			var ai=Brain.new()
			ai.setup(kind,difficulty,v.lane,rng)
			if level>=2 and not free: ai.envelope=pace_map.plan(v,port or vale)
			minds.append(ai)
	identities=preload("res://p42_identity.gd").make(grid,count,number)
	penalty=0
	invalid=false
	touches=0
	wrong_way=false
	recovery=0
	split=0.0

func elapsed():
	return times[0] if not times.empty() and times[0]>0 else ticks*DT+penalty

func progress(i,t,offset):
	if times[i]>0: return
	var delta=wrapf(t-last[i],-PI,PI)
	last[i]=t
	if free_drive:
		current[i]+=delta
		return
	if abs(delta)>(.003 if vale else .024) or abs(offset)>(8.55 if port else 5.6):
		if i==0: invalid=true
		return
	current[i]+=delta
	if delta<=0: return
	if current[i]+.000001>=(gates[i]+1)*TAU/SECTORS:
		gates[i]+=1
		if i==0: split=elapsed()
		if gates[i]%SECTORS==0:
			var now=ticks*DT+(penalty if i==0 else 0)
			lap_times[i].append(now-laps_start[i])
			laps_start[i]=now
			if gates[i]>=SECTORS*rounds: times[i]=now

func restore(i):
	var v=grid[i]
	var mark=gates[i]*TAU/SECTORS if not free_drive else current[i]
	var preferred=1.65 if i%2==0 else -1.65
	for option in [preferred,-preferred,3.42,-3.42,0]:
		var clear=true
		for j in range(count):
			if j!=i and times[j]==0 and grid[j].pos.distance_to(R.at(mark,option))<4.7: clear=false
		if clear:
			v.lane=option
			break
	v.reset(mark)
	v.lane=preferred
	current[i]=mark
	last[i]=mark
	side[i]=R.lateral(v.pos)
	if i==0:
		if not free_drive: penalty+=2
		wrong_way=false
		recovery=60
	else:
		minds[i].stats.resets+=1
		minds[i].target=-1

func ahead(i,j):
	if times[i]>0 or times[j]>0:
		# Place belongs to the crossing. A reset penalty is still included
		# in the recorded time but cannot insert a late finisher above it.
		if times[i]==0 or times[j]==0: return times[i]>0
		var a=times[i]-(penalty if i==0 else 0)
		var b=times[j]-(penalty if j==0 else 0)
		return a<b-.0001 or (abs(a-b)<.0001 and i<j)
	return current[i]>current[j] or (current[i]==current[j] and i<j)

func leader():
	var best=0
	for i in range(1,count):
		if ahead(i,best): best=i
	return best

func rank_of(i):
	var rank=1
	for j in range(count):
		if j!=i and ahead(j,i): rank+=1
	return rank

func leading():
	return leader()==0

# Scored cars remain physical actors. Let unscored racers keep priority,
# moving onto a quiet line and braking behind nearby vehicles.
func cool_down(i):
	var v=grid[i]
	v.manual=false
	v.handbrake=false
	var half=3.75 if port else 2.2
	var desired=half if i%2==0 else -half
	var clearance=40.0
	var f=v.forward()
	for j in range(count):
		if i==j: continue
		var ahead_by=grid[j].pos-v.pos
		if ahead_by.length_squared()>900: continue
		var along=ahead_by.dot(f)
		if along>0 and abs(ahead_by.dot(f.cross(Vector3.UP)))<2.38:
			clearance=min(clearance,along)
		if abs(along)<6 and abs(side[j]-desired)<2.15: desired=side[i]
	v.lane=move_toward(v.lane,clamp(desired,-half,half),.019)
	var u=v.test_inputs(.73)
	if clearance<10.0:
		u.x=0
		u.y=max(u.y,1-smoothstep(4.65,10.0,clearance)) if v.speed>.3 else 0
	return u

func step(axes):
	ticks+=1
	weather.advance()
	recovery=max(0,recovery-1)
	for i in range(count):
		var v=grid[i]
		v.traction=weather.values[4]
		var offset=R.lateral(v.pos)
		side_velocity[i]=lerp(side_velocity[i],clamp((offset-side[i])*60,-6,6),.18)
		side[i]=offset
	for i in range(count):
		var v=grid[i]
		var u=cool_down(i) if times[i]>0 else (axes if i==0 else minds[i].drive(self,i))
		v.step(u.x,u.y,u.z)
		if i>0 and times[i]==0:
			var brain=minds[i]
			brain.stuck=brain.stuck+1 if abs(v.speed)<.45 else 0
			if brain.stuck>260:
				brain.stuck=0
				restore(i)
		for j in range(i):
			if times[i]>0 or times[j]>0: continue
			if v.pos.distance_squared_to(grid[j].pos)<27: contact(j,i)
			else: contacts.erase(j*10+i)
	for i in range(count): progress(i,R.angle(grid[i].pos),R.lateral(grid[i].pos))
	wrong_way=not free_drive and player.forward().dot(Vector3.FORWARD.rotated(Vector3.UP,R.direction(R.angle(player.pos))))*player.speed < -2

func contact(i,j):
	var a=grid[i]
	var b=grid[j]
	var t=R.angle(a.pos)
	var along=wrapf(t-R.angle(b.pos),-PI,PI)*R.radius(t)
	var across=R.lateral(a.pos)-R.lateral(b.pos)
	if abs(along)>4.28 or abs(across)>2.0: return
	if not contacts.has(i*10+j):
		contacts[i*10+j]=true
		touches+=1
		for id in [i,j]:
			grid[id].damage=min(3,grid[id].damage+1)
			if id>0: minds[id].stats.collisions+=1
	a.impact=1
	b.impact=1
	if abs(along)>2.85:
		var trailing=b if along>0 else a
		var front=a if along>0 else b
		trailing.speed=min(trailing.speed,max(0,front.speed-1.5))
	else:
		var normal=(R.normal(t) if vale else Vector3(cos(t),0,-sin(t)))*(1 if across>=0 else -1)
		for v in [a,b]:
			var adjusted=v.pos+normal*(2.01-abs(across))*(.5 if v==a else -.5)
			if abs(R.lateral(adjusted))<(7.0 if port else 4.32): v.pos=adjusted

func telemetry():
	var rows=[]
	for i in range(count):
		var d={} if i==0 else minds[i].stats.duplicate()
		d.vehicle=grid[i].variant
		d.rank=rank_of(i)
		d.checkpoints=gates[i]
		d.rail_hits=grid[i].hits
		d.laps=lap_times[i].duplicate()
		if i>0: d.events=minds[i].events.duplicate()
		rows.append(d)
	return rows

static func clock(seconds):
	var ms=int(round(seconds*1000))
	return "%02d:%02d.%03d" % [ms/60000,(ms/1000)%60,ms%1000]
