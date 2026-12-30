extends SceneTree
var errors=0
var g
func expect(ok,label):
	if not ok:
		print("P39 FAIL ",label)
		errors+=1
func _init(): call_deferred("run")

func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	var r=g.race
	for k in [1,-1,-1,1]:
		var old=g.cfg.car
		g.command("next_car" if k==1 else "prev_car")
		var target=posmod(old+k,7)
		for i in range(26):
			if i<10:
				g.command("next_car")
				g.command("prev_car")
				g.command("quick")
			g.refresh(.05)
			if i==10:
				var a=g.cars[old]
				var b=g.cars[target]
				expect(a.visible and b.visible and a.translation.distance_to(b.translation)>7.72,"separation")
				expect(abs(a.wheels[0][0].rotation.x)>.02 and abs(b.wheels[0][0].rotation.x)>.02,"rolling")
		expect(g.cfg.car==target and g.state=="garage" and not g.carousel.active,"wrap and spam")
	g.command("next_car")
	g._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	g._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
	g.refresh(.02)
	expect(g.cfg.car==1 and not g.carousel.active and g.cars[1].visible,"interrupted")
	g.set_quality(4)
	var old_msaa=g.world.msaa
	g.command("photo")
	g.command("tele")
	g.refresh(.02)
	g.command("expose")
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	yield(self,"idle_frame")
	expect(g.photo.preview!=null,"preview")
	g.command("save_photo")
	var image=Image.new()
	expect(not g.photo.path.empty() and image.load(g.photo.path)==OK and image.get_size()==g.world.size,"photo round trip")
	var thumb=image.duplicate()
	thumb.resize(16,8)
	thumb.lock()
	var high=0.0
	for x in range(16):
		for y in range(8): high=max(high,thumb.get_pixel(x,y).v)
	thumb.unlock()
	expect(high>.18,"non-black")
	g.command("retry")
	g.command("back")
	expect(g.cfg.car==1 and g.state=="garage" and not g.photo.preview and g.world.msaa==old_msaa,"return")
	g.set_quality(2)
	for track in range(3):
		g.cfg.options.map=track
		g.set_time(track+1)
		for rank in [1,3,6]:
			for laps in [1,2,3,5]:
				g.cfg.options.laps=laps
				g.cfg.options.weather=rank%6
				g.start_race(true)
				crossing(r,rank,laps)
				expect(g.state=="coast" and g.finish_rank==rank,"rank transition")
				var when=r.elapsed()
				var gates=r.gates[0]
				var origin=r.player.pos
				g.command("reset")
				g.command("pause")
				for _i in range(6): g._physics_process(r.DT)
				expect(r.player.pos==origin and g.state=="pause","pause")
				g.command("back")
				for _i in range(221): g._physics_process(r.DT)
				expect(g.state=="coast" and origin.distance_to(r.player.pos)>10,"cruising")
				g._physics_process(r.DT)
				expect(g.state=="results","delayed overlay")
				var snapshots=[]
				for vehicle in r.grid: snapshots.append(vehicle.pos)
				for _i in range(100): g._physics_process(r.DT)
				for i in range(6):
					expect(r.grid[i].pos.distance_to(snapshots[i])>.1,"live car "+str(i))
				expect(r.rank_of(0)==rank and r.elapsed()==when and r.times[0]==when and g.finish_rank==rank and r.gates[0]==gates and r.lap_times[0].size()==laps,"score freeze")
				expect(rank==6 or r.times[5]>when-r.penalty,"late arrival")
				g.command("restart")
				expect(r.elapsed()==0 and g.finish_rank==0 and g.coast_ticks==0,"exit")
			print("P39 map ",track," rank ",rank," laps 1 2 3 5")
		g.command("garage")
	print("P39 FAILURES ",errors)
	quit(1 if errors else 0)

# Boundary fixture. Drive the actual final gate after priming completed
# sectors. Full-route endurance is a separate test.
func crossing(r,rank,laps):
	r.ticks=5400*laps
	r.penalty=2 if laps==3 else 0
	for i in range(6):
		var ahead=i>0 and i<rank
		var t=((i*7.5) if ahead else (-.09-i*7.5))/r.R.radius(0)
		r.grid[i].reset(t)
		r.grid[i].speed=18.0
		r.current[i]=laps*TAU+t
		r.last[i]=t
		r.gates[i]=laps*r.SECTORS-(0 if ahead else 1)
		r.laps_start[i]=(laps-1)*90
		for _j in range(laps-1): r.lap_times[i].append(90.0)
		if ahead: r.times[i]=r.ticks*r.DT-i*.29
	g._physics_process(r.DT)
