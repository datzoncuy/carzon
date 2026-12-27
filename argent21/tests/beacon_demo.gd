extends SceneTree
# Offline replay at 20 fps. Step the shipping Lighthouse mode at 60 Hz.
# Use the normal lab input script and steering. No wall-clock results.
var g
var frames=0
const OUT="res://../build/p31/"
func _init(): call_deferred("run")

func run():
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.command("model2")
	g.command("lab")
	var lab=g.lab
	lab.selection=6
	lab.tier=3
	lab.daytime=3
	lab.start()
	g.hud.hide()
	g.interpolation=false
	var r=g.race
	var lamp=g.valley.beacon
	var trace=File.new()
	var sparse=OS.get_environment("POSE31")=="1"
	trace.open(OUT+("poses.csv" if sparse else "leader.csv"),File.WRITE)
	trace.store_line("frame,tick,leader,beam,player_rad,ai_rad,CP,aim_distance,transform_error")
	for i in range(650):
		for _j in range(3): g._physics_process(1.0/60)
		g.refresh(.05)
		if r.ticks<1281: continue
		if sparse and not r.ticks in [1302,1440,1542,1590,1611,1650,1770,1842,1920]: continue
		var cam=g.camera
		lab.tower_view()
		g.valley.update_lod(cam.translation,g.cfg.quality)
		var v=r.player if r.leading() else r.cpu
		var error=lamp.aim.distance_to(lamp.shaft.to_global(Vector3.FORWARD))
		trace.store_line("%d,%d,%d,%d,%.5f,%.5f,%d,%.3f,%.3f"%[frames,r.ticks,0 if r.leading() else 1,lamp.target,r.current[0],r.current[1],r.gates[0],lamp.aim.distance_to(v.pos),error])
		if sparse: print(r.ticks," ",lamp.target," ",lamp.aim," ",v.pos," err ",error)
		yield(self,"idle_frame")
		yield(VisualServer,"frame_post_draw")
		var img=get_root().get_texture().get_data()
		img.flip_y()
		if img.save_png(OUT+"frames/%04d.png"%frames)!=OK:
			quit(1)
			return
		frames+=1
	trace.close()
	print("REPLAY ",frames," ",lab.row.tracking," contacts ",r.touches," hits ",r.player.hits)
	quit()
