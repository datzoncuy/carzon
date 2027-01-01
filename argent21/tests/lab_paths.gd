extends SceneTree
# Accelerated lifecycle fixtures only. Never publish these numbers as performance.
class Hot:
	func sdk(): return 29
	var token=0
	func sample(id,_mem):
		token=id
		return id
	func snapshot(): return str(token)+",3,390,-1,91234,250,260,0"

var failures=0
func _init(): call_deferred("test")

func expect(value,label):
	if not value:
		failures+=1
		print("FAIL ",label)

func test():
	var a=preload("res://main.tscn").instance()
	a.testing=true
	get_root().add_child(a)
	a.command("lab")
	var l=a.lab
	l.bridge=Hot.new()
	l.start()
	l.tick()
	expect(l.report.status=="THERMAL STOP" and l.row.battery_max_c==39 and l.row.thermal_max==3,"thermal fixture")
	l.bridge=null
	var q=preload("res://lab_store.gd").new()
	q.prefix=l.store.prefix
	for mode in [1,2,3,4]:
		l.command("exit")
		l.command("mode"+str(mode))
		l.start()
		expect(q.load_history()[0].status=="PARTIAL","recovery")
		if mode==4:
			for _i in range(2400): a._physics_process(1.0/60)
		while a.qa=="lab":
			var m=a.metrics
			m.started=OS.get_ticks_usec()-6000000
			m.duration=100000
			yield(self,"idle_frame")
		expect(l.report.status=="COMPLETE","mode "+str(mode))
		expect(l.report.rows.size()==(6 if mode==1 else 1),"profile count")
		if mode==1:
			var names=[]
			for row in l.report.rows: names.append(row.profile)
			expect(names==["LEGACY","LOW","MEDIUM","HIGH","ULTRA","MAX"],"all six profiles in order")
		if mode==1:
			yield(self,"idle_frame")
			yield(VisualServer,"frame_post_draw")
			for k in a.hud.zones:
				expect(Rect2(Vector2.ZERO,a.hud.rect_size).encloses(a.hud.zones[k]),"bounds "+k)
	print("LAB PATH FAILURES ",failures)
	quit(1 if failures else 0)
