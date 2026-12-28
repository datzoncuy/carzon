extends SceneTree
const Port=preload("res://velora.gd")
var failures=0
func _init(): call_deferred("run")
func expect(ok,msg):
	if not ok:
		failures+=1
		print("FAIL ",msg)
func run():
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.command("studio")
	var s=g.studio
	s.map_id=1
	s.quality=4
	s.hour=3
	s.command("ds_enter")
	yield(self,"idle_frame")
	var harbor=g.valley.port
	expect(harbor.parking_sites.size()>20,"multiple authored parking sites")
	var seen={}
	var has_empty=false
	var has_full=false
	for seed_value in [1,7,32,65,103]:
		var combos=[]
		var active=0
		for site in harbor.parking_sites:
			var slots=harbor.occupancy(seed_value,site.id,site.capacity)
			expect(slots==harbor.occupancy(seed_value,site.id,site.capacity),"seed_value deterministic")
			expect(slots.size()<=site.capacity,"capacity")
			var used={}
			for slot in slots:
				expect(slot>=0 and slot<site.capacity and not used.has(slot),"valid unique slot")
				used[slot]=true
			if slots.empty(): has_empty=true
			if slots.size()==3: has_full=true
			if not slots.empty(): active+=1
			combos.append(slots)
			expect(site.lit==(not site.occupied.empty()),"occupancy fixture enable")
			expect(abs(Port.lateral(site.position))>Port.HALF+3.2,"parking out of path")
		expect(active>1,"multiple groups simultaneously populated")
		seen[str(combos)]=true
	expect(seen.size()==5 and has_empty and has_full,"five varied seeds/zero/three occupancy")
	var end=Port.outer_edge(0.0)
	for i in range(1,897):
		var t=i*TAU/896
		var edge=Port.outer_edge(t)
		expect(edge>=14.0 and edge<=80.0 and abs(edge-end)<4.1,"continuous coast")
		end=edge
	var field=g.valley.port_lighting
	expect(field.fixtures.size()>200 and field.map_texture!=null,"port fixture registry and field")
	var img=field.map_texture.get_data()
	img.lock()
	var hit=0
	for row in field.fixtures:
		var t=(Vector2(row[1].x,row[1].z)+Vector2.ONE*field.extent)*field.SIZE/(2*field.extent)
		if t.x>=0 and t.y>=0 and t.x<field.SIZE and t.y<field.SIZE:
			if img.get_pixel(int(t.x),int(t.y)).r>.15: hit+=1
	img.unlock()
	expect(hit>field.fixtures.size()*.90,"authored receiver illumination")
	s.weather.begin(4,0,1)
	s.weather_id=4
	s.world_update()
	expect(g.valley.asphalt.get_shader_param("world_fog")>.99,"Port actual shader fog")
	s.weather.begin(0,0,1)
	s.weather_id=0
	s.world_update()
	expect(g.valley.asphalt.get_shader_param("world_fog")<.01,"clear fog restored")
	s.leave()
	g.command("studio")
	s.map_id=0
	s.hour=3
	s.quality=4
	s.command("ds_enter")
	expect(g.valley.lake_lighting.fixtures.size()>35,"Lake fixture registry")
	var b=g.valley.beacon
	expect(b.active and b.shaft.visible,"night beacon active")
	var at=b.aim
	for i in range(15): b.preview(.1)
	expect(b.aim.distance_to(at)>10.0 and b.target==-1,"independent inspection sweep")
	for i in range(20): b.update_beam(.1,true)
	expect(b.pass_events==1,"one accent on entry")
	for i in range(100): b.update_beam(.1,true)
	expect(b.pass_events==1,"no repeat while occupied")
	for i in range(80): b.update_beam(.1,false)
	b.update_beam(.1,true)
	expect(b.pass_events==2,"cooldown and reentry")
	s.weather.begin(4,0,1)
	s.weather_id=4
	s.world_update()
	expect(g.valley.asphalt.get_shader_param("world_fog")>.99 and b.fog_amount>.99,"Lake fog and beam coherence")
	expect(g.valley.alpine.cabin_lamps.size()==2 and g.valley.alpine.cabin_lamps[0].visible,"gondola lighting attached")
	g.set_time(1)
	expect(not b.active and not b.shaft.visible and not g.valley.alpine.cabin_lamps[0].visible,"daytime lights off")
	print("P34 RUNTIME FAILURES ",failures)
	quit(1 if failures else 0)
