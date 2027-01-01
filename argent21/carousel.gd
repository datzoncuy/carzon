extends Reference
# Drive the two cached coaches on the SAME axis. Closest approach is 7.75 m.
# Neither physics nor a partly advanced selection can leak out of the lobby.
const LENGTH=15.5
const DURATION=1.20
var active=false
var target=0
var sign_dir=1
var age=0.0
var entrant=preload("res://vehicle.gd").new()

func start(g,direction):
	if active or g.orb.full or g.orb.queued or g.state!="garage": return
	sign_dir=direction
	target=posmod(g.cfg.car+direction,g.cars.size())
	g.ensure_car(target)
	entrant.variant=target
	entrant.Road=g.R
	age=0.0
	active=true
	g.hud.held.clear()
	g.orb.finger=-99

func tick(g,dt):
	if not active: return
	age+=min(dt,.105)
	if age>=DURATION:
		finish(g)
		return
	var v=g.race.player
	var progress=smoothstep(0,1,age/DURATION)
	for id in [g.cfg.car,target]:
		var model=g.cars[id]
		var travel=progress if id!=target else 1-progress
		var distance=travel*travel*LENGTH*sign_dir*(-1 if id==target else 1)
		entrant.pos=v.pos+v.forward()*distance
		entrant.pos.y=g.R.floor_at(entrant.pos)
		entrant.yaw=v.yaw
		entrant.pitch=v.pitch
		entrant.roll=v.roll
		entrant.wheel_radians=distance/.345
		entrant.speed=sign_dir*sin(PI*age/DURATION)*13
		entrant.variant=id
		model.visible=true
		model.sync(entrant,g.camera.translation,g.cfg.quality,g.driver=="GLES3")
		model.shade.visible=true
		model.glass.set_shader_param("inside",false)

func finish(g):
	if not active: return
	active=false
	g.cars[g.cfg.car].visible=false
	g.cfg.car=target
	g.race.player.variant=target
	g.race.player.wheel_radians=0
	g.cars[target].visible=true
	g.hud.held.clear()
	g.hud.zones.clear()
	g.save()
