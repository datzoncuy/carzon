extends SceneTree
# Same app and 3D materials as game. Offline capture optional.
var failed=0
var g
var out=OS.get_environment("P40_NEON")
const C=preload("res://catalog.gd")
func check(ok,label):
	if not ok:
		failed+=1
		print("P40 FAIL ",label)
func _init():call_deferred("run")
func capture(name):
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
	var image=g.world.get_texture().get_data()
	check(image.save_png(out+"/"+g.driver+"-"+name+".png")==OK,"save "+name)
func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.cfg.path="user://stance-neon40.cfg"
	g.cfg.adaptive=false
	g.cfg.options.map=1
	g.cfg.options.traffic=0
	g.cfg.car=6
	g.set_quality(3)
	g.set_time(3)
	g.open_garage()
	var old={"height":-2,"neon":4,"body":5,"wheel":4}
	C.bound_axles(old,6)
	check(old.front_mm==-45 and old.rear_mm==-45,"legacy")
	for id in range(7):
		g.cfg.car=id
		var kit={"body":(3*id+1)%15,"neon":[1,3,6,8,10,13,4][id],"wheel":6}
		var low=C.height_min(id,kit)
		C.set_height_mm(kit,id,true,low)
		C.set_height_mm(kit,id,false,low if id%2==0 else C.MAX_HEIGHT)
		g.cfg.kits[id]=kit
		g.open_garage()
		g.rebuild()
		var c=g.cars[id]
		var node_count=c.get_child_count()
		g.orb.full=true
		g.orb.mix_in=1.0
		g.orb.yaw=-1.79
		g.orb.pitch=.36
		for hour in [1,0,2,3]:
			g.set_time(hour)
			g.refresh(.25)
			check(c.glow.visible==(hour>=2) and c.shade.mesh==(c.glow.lit if hour>=2 else c.glow.normal),"time")
			if out!="" and (hour==3 or id==6):yield(capture("car-%d-time-%d"%[id,hour]),"completed")
		for j in range(40):
			c.preview(true)
			c.preview(false)
		check(c.get_child_count()==node_count and c.shade.mesh.get_surface_count()==1,"reuse")
		check(c.shade.mesh.surface_get_array_len(0)==4,"one quad")
		check(c.glow.material.get_shader_param("hue")==c.rgb(C.NEON[kit.neon]),"hue")
		if out!="":
			c.night_level=0
			g.refresh(.25)
			yield(capture("car-%d-off"%id),"completed")
			c.night_level=1.0
		print("NEON ",id," ",kit," ",c.shade.translation.y)
	g.cfg.kits[6].neon=0
	g.rebuild()
	check(not g.cars[6].glow,"off")
	g.cfg.kits[6].neon=4
	g.rebuild()
	g.orb.reset()
	g.set_time(1)
	g.command("custom")
	g.hud.choose("neon")
	g.refresh(.2)
	check(g.cars[6].glow.visible,"preview")
	g.hud.choose("height")
	g.refresh(.2)
	check(not g.cars[6].glow.visible and g.cfg.daytime==1,"restore")
	g.command("back")
	g.set_time(3)
	for track in range(3):
		g.cfg.options.map=track
		g.open_garage()
		var v=g.race.player
		var c=g.cars[6]
		for j in range(64):
			var t=(j+.5)*TAU/64
			v.reset(t)
			for _k in range(4): c.sync(v,v.pos+Vector3.UP*2,3,false)
			var height=c.shade.global_transform.origin.y-g.R.floor_at(v.pos)
			check(height>.002 and height<.080,"height "+str(track)+" "+str(j)+" "+str(height))
		if out!="":
			v.reset([.83,3.22,.65][track])
			g.orb.full=true
			g.orb.mix_in=1.0
			g.orb.yaw=-1.2
			g.orb.pitch=.33
			g.refresh(.25)
			yield(capture("slope-"+str(track)),"completed")
	print("P40 FAILURES ",failed)
	quit(1 if failed else 0)
