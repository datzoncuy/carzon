extends SceneTree
var errors=0
var count=0
func _init():call_deferred("run")
func check(value,label):
	count+=1
	if not value:
		errors+=1
		print("P42 LOGIC FAIL ",label)
func run():
	var g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	for map in range(3):
		for n in range(1,7):
			g.cfg.options.map=map
			g.race.begin(4,map,n,2,1,812,false)
			var before=g.race.identities.duplicate(true)
			check(before.size()==n and before[0].name=="Kamu" and before[0].country=="ID","roster count/player")
			var names=[]
			for i in range(n):
				var row=before[i]
				check(row.id==i and row.variant==g.race.grid[i].variant and not row.name in names,"actual stable variant/unique")
				names.append(row.name)
			g.race.begin(4,map,n,2,1,812,false)
			check(JSON.print(g.race.identities)==JSON.print(before),"isolated repeatable identity")
	g.valley.select_map(2)
	var baseline_panels=g.valley.vale_panel_base.size()
	check(g.valley.map_ready(2),"Vale actual cached")
	g.valley.select_map(0)
	g.valley.drop_extra(2)
	check(g.valley.vale==null and g.valley.panels.size()==baseline_panels,"eviction removes material registry")
	for caster in g.valley.casters:check(is_instance_valid(caster),"eviction removes stale caster")
	g.valley.configure(g.driver,3)
	g.valley.select_map(2)
	check(g.valley.map_ready(2),"evicted map rebuild")
	g.open_garage()
	g.command("custom")
	g.hud.animate_tick(1)
	for i in range(8):g.hud.animate_tick(.1)
	var root=g.hud.root_changes
	var region=g.hud.region_changes
	for i in range(12):
		g.hud.select_item("paint")
		g.hud.animate_tick(.1)
	check(g.hud.root_changes==root and g.hud.region_changes==region,"same category no replay")
	for key in ["wheel","spoiler","caliper","wheel","spoiler"]:
		g.hud.select_item(key)
		g.hud.animate_tick(.03)
	check(g.hud.category=="spoiler" and g.hud.root_changes==root and g.hud.region_changes>region,"latest region only")
	g.open_garage()
	g.command("options")
	for i in range(8):g.hud.animate_tick(.1)
	root=g.hud.root_changes
	region=g.hud.region_changes
	for i in range(12):
		g.hud.dispatch_action([true,"tab0"])
		g.hud.animate_tick(.03)
	check(g.hud.root_changes==root and g.hud.region_changes==region,"same tab no replay")
	for key in ["tab1","tab2","tab0","tab2"]:
		g.hud.dispatch_action([true,key])
		g.hud.animate_tick(.03)
	check(g.hud.settings_tab==2 and g.hud.root_changes==root and g.hud.region_changes>region,"settings region only")
	print("P42 LOGIC CHECKS ",count," FAILURES ",errors)
	quit(1 if errors else 0)
