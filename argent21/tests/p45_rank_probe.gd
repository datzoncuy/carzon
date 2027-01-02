extends SceneTree
# Native CPU-only probe, uses fixture data constructed by the real map.
const CELL=52.0
var g
func _init(): call_deferred("run")
func old(rows,eye):
	var ranked=[]
	for i in range(rows.size()):
		var dist=rows[i][0].distance_squared_to(eye)
		if dist>52.0*52.0: continue
		var idx=0
		while idx<ranked.size() and ranked[idx][0]<dist: idx+=1
		ranked.insert(idx,[dist,i])
		if ranked.size()>6: ranked.pop_back()
	return ranked
func index(rows):
	var bins={}
	for i in range(rows.size()):
		var p=rows[i][0]
		var key=Vector2(floor(p.x/CELL),floor(p.z/CELL))
		if not bins.has(key): bins[key]=[]
		bins[key].append(i)
	return bins
func fast(rows,bins,eye):
	var ranked=[]
	var center=Vector2(floor(eye.x/CELL),floor(eye.z/CELL))
	for x in range(-1,2):
		for z in range(-1,2):
			for i in bins.get(center+Vector2(x,z),[]):
				var dist=rows[i][0].distance_squared_to(eye)
				if dist>52.0*52.0: continue
				var at=0
				while at<ranked.size() and (ranked[at][0]<dist or (ranked[at][0]==dist and ranked[at][1]>i)): at+=1
				if at>=6: continue
				ranked.insert(at,[dist,i])
				if ranked.size()>6: ranked.pop_back()
	return ranked
func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	var output=[]
	var errors=0
	for map in range(3):
		g.cfg.options.map=map
		g.start_race(true)
		var field=g.valley.vale_lighting if map==2 else (g.valley.port_lighting if map==1 else g.valley.lake_lighting)
		var rows=field.fixtures
		var bins=index(rows)
		var eyes=[]
		# Fixture positions, exact boundary offsets and deterministic varied eye points.
		for row in rows:
			for offset in [Vector3.ZERO,Vector3(0,4,0),Vector3(52,0,0),Vector3(-52,0,0),Vector3(0,0,52),Vector3(0,0,-52),Vector3(26,15,26)]:
				eyes.append(row[0]+offset)
		var rng=RandomNumberGenerator.new()
		rng.seed=451
		for i in range(1000):
			eyes.append(Vector3(rng.randf_range(-field.extent,field.extent),rng.randf_range(-15,65),rng.randf_range(-field.extent,field.extent)))
		for eye in eyes:
			if old(rows,eye)!=field.rank_near(eye): errors+=1
		var old_ns=[]
		var fast_ns=[]
		for rep in range(3):
			var before=OS.get_ticks_usec()
			for eye in eyes: old(rows,eye)
			old_ns.append(OS.get_ticks_usec()-before)
			before=OS.get_ticks_usec()
			for eye in eyes: field.rank_near(eye)
			fast_ns.append(OS.get_ticks_usec()-before)
		var result={"map":map,"fixtures":rows.size(),"queries":eyes.size(),"old_us":old_ns,"indexed_us":fast_ns}
		output.append(result)
		print("P45 RANK ", JSON.print(result))
	var f=File.new()
	f.open(OS.get_environment("P45_RANK_OUT"),File.WRITE)
	f.store_string(JSON.print({"rows":output,"failures":errors},"  "))
	f.close()
	print("P45 RANK FAILURES ",errors)
	quit(0 if errors==0 else 1)
