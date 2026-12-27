extends Reference
const R=preload("res://road.gd")
const V=preload("res://vehicle.gd")
const SECTORS=8
const DT=1.0/60.0
var player=V.new()
var cpu=V.new()
var ticks=0
var current=[0.0,0.0]
var last=[0.0,0.0]
var gates=[0,0]
var times=[0.0,0.0]
var penalty=0
var invalid=false
var touches=0
var assisted=false
var split=0.0
var recovery=0
var wrong_way=false
var ai_stuck=0

func begin(model):
	player.variant=model
	cpu.variant=[1,0,1][model]
	player.lane=1.65
	cpu.lane=-1.65
	for v in [player,cpu]:
		v.reset()
		v.distance=0
		v.hits=0
		v.wheel_radians=0
	ticks=0
	current=[0.0,0.0]
	last=[0.0,0.0]
	gates=[0,0]
	times=[0.0,0.0]
	penalty=0
	invalid=false
	touches=0
	wrong_way=false
	recovery=0
	ai_stuck=0
	split=0.0

func elapsed():
	return ticks*DT + penalty

func progress(i,t,side):
	if times[i]>0: return
	var delta=wrapf(t-last[i],-PI,PI)
	last[i]=t
	if abs(delta)>0.024 or abs(side)>5.6:
		if i==0: invalid=true
		return
	current[i]+=delta
	if delta<=0: return
	var gate=(gates[i]+1)*TAU/SECTORS
	if current[i]+0.000001>=gate:
		gates[i]+=1
		if i==0: split=elapsed()
		if gates[i]==SECTORS:
			times[i]=ticks*DT+(penalty if i==0 else 0)

func restore(i):
	var v=player if i==0 else cpu
	var mark=gates[i]*TAU/SECTORS
	# Rejoin in the alternate lane away from the other car.
	var other=cpu if i==0 else player
	var preferred=1.65 if i==0 else -1.65
	v.lane=-preferred if other.pos.distance_to(R.at(mark,preferred))<5.0 else preferred
	v.reset(mark)
	v.lane=preferred
	current[i]=mark
	last[i]=mark
	if i==0:
		penalty+=2
		wrong_way=false
		recovery=60

func leading():
	if times[0]>0:
		return times[1]==0 or times[0]<=times[1]
	return times[1]==0 and current[0]>=current[1]

func step(axes):
	if times[0]>0: return
	ticks+=1
	recovery=max(0,recovery-1)
	player.step(axes.x,axes.y,axes.z)
	if times[1]==0:
		var u=cpu.test_inputs(0.89)
		var gap=cpu.pos.distance_to(player.pos)
		if gap<6.8 and cpu.forward().dot(player.pos-cpu.pos)>0 and abs(R.lateral(cpu.pos)-R.lateral(player.pos))<2 and player.speed>2 and cpu.speed>player.speed:
			u.x=0
			u.y=0.45
		cpu.step(u.x,u.y,u.z)
		ai_stuck=ai_stuck+1 if abs(cpu.speed)<1.0 else 0
		if ai_stuck>210:
			restore(1)
			ai_stuck=0
		if gap<5.3:
			_contact()
		progress(1,R.angle(cpu.pos),R.lateral(cpu.pos))
	progress(0,R.angle(player.pos),R.lateral(player.pos))
	wrong_way=player.forward().dot(Vector3.FORWARD.rotated(Vector3.UP,R.direction(R.angle(player.pos))))*player.speed < -2

func _contact():
	var t=R.angle(player.pos)
	var along=wrapf(t-R.angle(cpu.pos),-PI,PI)*R.radius(t)
	var across=R.lateral(player.pos)-R.lateral(cpu.pos)
	if abs(along)>4.28 or abs(across)>2.0: return
	if player.impact<0.01: touches+=1
	player.impact=1
	cpu.impact=1
	if abs(along)>2.85:
		var trailing=cpu if along>0 else player
		var ahead=player if along>0 else cpu
		trailing.speed=min(trailing.speed,max(0,ahead.speed-1.5))
	else:
		var normal=Vector3(cos(t),0,-sin(t))*(1 if across>=0 else -1)
		var gap=2.01-abs(across)
		for v in [player,cpu]:
			var adjusted=v.pos+normal*gap*(0.5 if v==player else -0.5)
			if abs(R.lateral(adjusted))<4.32: v.pos=adjusted

static func clock(seconds):
	var ms=int(round(seconds*1000))
	return "%02d:%02d.%03d" % [ms/60000,(ms/1000)%60,ms%1000]
