extends SceneTree
var g
var failures=0
var source=""
func _init(): call_deferred("run")
func frame():
	yield(self,"idle_frame")
	yield(VisualServer,"frame_post_draw")
func run():
	var out=OS.get_environment("P42_MEDIA_OUT")
	source=OS.get_environment("P42_CAPTURE_SOURCE")
	Directory.new().make_dir_recursive(out)
	g=preload("res://main.tscn").instance()
	g.testing=true
	get_root().add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.cfg.adaptive=false
	g.set_quality(4)
	var manifest=[]
	for map in range(3):
		for j in range(8):
			g.cfg.options.map=map
			g.cfg.car=(map*2+j)%7
			g.cfg.options.racers=6
			g.cfg.options.laps=1
			g.cfg.options.weather=[0,0,2,1,0,3,4,5][j]
			g.cfg.options.climate=0
			g.set_time([0,1,2,3,1,0,2,3][j])
			g.free=false
			g.auto_drive=true
			g.start_race(true)
			# Every image is captured from actual advancing race physics.
			for k in range(125+j*53): g._physics_process(1.0/60)
			g.mode=0 if j%3!=2 else 2
			g.refresh(1)
			g.world.size=Vector2(3840,2160)
			yield(frame(),"completed")
			yield(frame(),"completed")
			var im=g.world.get_texture().get_data()
			if not im or im.is_empty() or im.get_size()!=Vector2(3840,2160):
				failures+=1
				continue
			im.convert(Image.FORMAT_RGB8)
			var sample=im.duplicate()
			sample.resize(16,9)
			sample.lock()
			var good=0
			for x in range(16):
				for y in range(9):
					if sample.get_pixel(x,y).v>.08: good+=1
			sample.unlock()
			if good<20: failures+=1
			var file="race-%d-%d.png"%[map,j]
			if im.save_png(out+"/"+file)!=OK: failures+=1
			var models=[]
			for i in range(g.race.count): models.append(g.race.grid[i].variant)
			manifest.append({"file":file,"capture_source":source,"renderer":g.driver,"width":3840,"height":2160,"map":map,"car":g.cfg.car,"models":models,"time":g.cfg.daytime,"weather":g.cfg.options.weather,"seed":g.selection_seed,"ticks":g.race.ticks,"mode":"race","timestamp":OS.get_unix_time()})
			print("P42 UHD ",file," map=",map," cars=",models," ticks=",g.race.ticks," nonblank=",good)
			g.world.size=Vector2(1280,720)
	var f=File.new()
	f.open(out+"/capture.json",File.WRITE)
	f.store_string(JSON.print(manifest,"  "))
	f.close()
	print("P42 GALLERY ",manifest.size()," FAILURES ",failures)
	quit(1 if failures or manifest.size()!=24 else 0)
