extends SceneTree
const R=preload("res://vale_route.tres")
const V=preload("res://vehicle.gd")
const Race=preload("res://race.gd")
const CENTRE=256*TAU/2048
var fails=0
func check(ok,label):
	if not ok:
		fails+=1
		print("P41 BRIDGE FAIL ",label)
func _init():call_deferred("run")
func run():
	check(abs(R.length-5410)<15 and R.SECTORS==16,"route length and checkpoint count")
	for dir in [1,-1]:
		var v=V.new()
		v.Road=R
		v.variant=4
		v.lane=1.25*dir
		v.free_drive=true
		v.reset(CENTRE-dir*.066)
		if dir<0:v.yaw+=PI
		v.speed=12
		var reached=false
		var max_side=0.0
		for i in range(1200):
			var t=R.angle(v.pos)
			if (t-CENTRE)*dir>.064:
				reached=true
				break
			var target=R.at(t+dir*.012,v.lane)-v.pos
			var err=wrapf(atan2(-target.x,-target.z)-v.yaw,-PI,PI)
			var diff=12-v.speed
			v.step(clamp(.13+diff*.2,0,1),clamp(-diff*.25,0,1),clamp(2.3*err,-1.0,1.0))
			max_side=max(max_side,abs(R.lateral(v.pos)))
			if v.hits: break
		print("P41 BRIDGE PLAYER dir=",dir," crossed=",reached," hits=",v.hits," max_side=",max_side)
		check(reached and v.hits==0 and max_side<4.0,"player bridge direction "+str(dir))
	# AI is normally direction-of-race only. Start real race controllers
	# before the bridge, maintain checkpoint bookkeeping; no teleport during crossing.
	var r=Race.new()
	r.begin(4,2,6,3,2,41,false)
	var ai_crossed=false
	for i in range(r.count):
		var start=CENTRE-.07-i*.008
		r.grid[i].reset(start)
		r.grid[i].speed=12
		r.last[i]=start
		r.current[i]=start
		r.gates[i]=1
	for i in range(1000):
		r.step(r.player.test_inputs())
		if R.angle(r.grid[1].pos)>CENTRE+.063:
			ai_crossed=true
			break
	print("P41 BRIDGE AI crossed=",ai_crossed," hits=",r.grid[1].hits)
	check(ai_crossed and r.grid[1].hits==0,"AI normal direction")
	print("P41 BRIDGE FAILURES ",fails)
	quit(1 if fails else 0)
