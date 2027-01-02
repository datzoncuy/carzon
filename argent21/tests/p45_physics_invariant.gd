extends SceneTree
# Actual deterministic physics at identical fixed tick count. Engine render
# cap is varied, simulation itself remains 60 Hz. Not a presentation test.
const Race=preload("res://race.gd")
var checks=0
var failures=0
func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		print("P45 PHYSICS FAIL ",label)
func trial(map,weather,cap,free):
	Engine.target_fps=cap
	var r=Race.new()
	r.begin(4,map,1 if free else 6,1,1,32,free)
	r.weather.begin(weather,0,32)
	for i in range(600): r.step(r.player.test_inputs())
	var grid=[]
	for i in range(r.count):
		var v=r.grid[i]
		grid.append([v.pos,v.speed,v.yaw,v.variant,v.hits,v.gear()])
	return [r.ticks,r.gates.duplicate(),r.times.duplicate(),r.touches,r.telemetry(),grid]
func _init():
	var prior=Engine.target_fps
	check(Engine.iterations_per_second==60,"fixed physics frequency")
	for map in range(3):
		for weather in [0,3,5]:
			for free in [false,true]:
				var a=trial(map,weather,60,free)
				var b=trial(map,weather,120,free)
				check(Marshalls.variant_to_base64(a)==Marshalls.variant_to_base64(b) and a[0]==600,"equal physics/AI/weather/map %d/%d/%s"%[map,weather,str(free)])
	Engine.target_fps=prior
	print("P45 PHYSICS CHECKS ",checks," FAILURES ",failures)
	quit(1 if failures else 0)
