extends SceneTree
const Race=preload("res://race.gd")
const Road=preload("res://road.gd")
const Car=preload("res://vehicle.gd")
var problems=0
func expect(condition,why):
	if not condition:
		problems+=1
		print("FAIL ",why)

func _init():
	var length=0.0
	for i in range(1000): length+=Road.at(TAU*i/1000).distance_to(Road.at(TAU*(i+1)/1000))
	print("Length ",length)
	expect(Road.at(0).distance_to(Road.at(TAU))<0.0001,"closed curve")
	for model in range(3):
		var v=Car.new()
		v.variant=model
		v.reset()
		var wall=0.0
		var peak_roll=0.0
		for i in range(160):
			v.reset(i*TAU/160)
			v.speed=46
			v.yaw+=1.22 if i%2 else -1.22
			for j in range(25):
				v.step(1,0,0)
				wall=max(wall,abs(Road.lateral(v.pos)))
				peak_roll=max(peak_roll,abs(v.roll))
		print("Model ",model," rail tests 160 hits ",v.hits," max lateral ",wall," max roll ",peak_roll)
		expect(v.hits>=160 and wall<5.6 and peak_roll<0.6,"rail")
		v.reset()
		for i in range(120): v.step(1,0,0)
		print("Two seconds ",v.speed," m/s")
		var count=0
		while v.speed>0.05 and count<180:
			v.step(0,1,0)
			count+=1
		print("Brake ticks ", count)
		expect(count>30 and count<150,"brake")
		var r=Race.new()
		r.begin(model)
		while r.ticks<4000 and r.gates[0]<3:
			r.step(r.player.test_inputs())
		expect(r.times[0]==0 and r.gates[0]==3,"midway")
		r.restore(0)
		expect(r.penalty==2 and r.gates[0]==3 and abs(r.current[0]-3*PI/4)<0.001,"CP3 reset")
		while r.ticks<4000 and r.times[0]==0: r.step(r.player.test_inputs())
		expect(r.gates[0]==8 and r.times[0]>0 and abs(r.times[0]-r.ticks/60.0-2.0)<0.0001,"after reset")
		print("Post-reset finish ",r.times," hits ",r.player.hits," contacts ",r.touches)
		r.begin(model)
		for i in range(1,601): r.progress(0,-i*TAU/600,0)
		expect(r.gates[0]==0 and r.times[0]==0,"reverse circuit")
		r.begin(model)
		for i in range(1,601): r.progress(0,i*TAU/600,9)
		expect(r.invalid and r.times[0]==0,"off-road bypass")
		r.begin(model)
		r.player.pos=r.cpu.pos+Vector3.RIGHT*1.5
		r.step(Vector3.ZERO)
		expect(r.touches==1 and abs(Road.lateral(r.player.pos)-Road.lateral(r.cpu.pos))>1.99,"side separation")
	for model in range(7):
		var unit=Car.new()
		unit.variant=model
		unit.reset()
		unit.speed=16
		for k in range(25):
			var before=unit.pos
			unit.step(.42,0,1.0 if k<12 else -1.0)
			expect(abs((unit.pos-before).normalized().dot(unit.forward().cross(Vector3.UP)))<.075,"normal travel")
	print("HANDLING FAILURES ",problems)
	quit(1 if problems else 0)
