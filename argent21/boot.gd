extends "res://p42_loading.gd"
# Only actual foreground display counts toward the standalone logo phase.
var resource_worker=null
var resource_mutex=Mutex.new()
var resource_progress=0.0
var app=null
var start_ticks=0
var failed=false
var logo_summary={}
func _ready():
	start_ticks=OS.get_ticks_msec()
	connect("finished",self,"logo_finished",[],CONNECT_ONESHOT)
	begin("splash")
	ready()
func logo_finished():
	logo_summary=summary.duplicate(true)
	begin("startup")
	call_deferred("start_resources")
func start_resources():
	while not displayed: yield(get_tree(),"idle_frame")
	resource_progress=0.0
	resource_worker=Thread.new()
	if resource_worker.start(self,"load_resources")!=OK:
		resource_worker=null
		failure()
	else: stage("MEMBUKA SUMBER DAYA",0)

# Only resource loading/decoding here. Scene instance and scene-tree mutation
# remain on the main thread; no game state is changed by this worker.
func load_resources(_unused=null):
	var interactive=ResourceLoader.load_interactive("res://main.tscn")
	if not interactive: return null
	while true:
		var rc=interactive.poll()
		if rc==ERR_FILE_EOF: return interactive.get_resource()
		if rc!=OK: return null
		resource_mutex.lock()
		resource_progress=.36*float(interactive.get_stage())/max(1,interactive.get_stage_count())
		resource_mutex.unlock()
		OS.delay_msec(1)
func failure():
	failed=true
	phase="GAGAL MEMUAT / KETUK UNTUK ULANG"
func _exit_tree():
	clear_prefetch()
	if resource_worker:
		resource_worker.wait_to_finish()
		resource_worker=null
func _gui_input(event):
	if (failed or fail) and (event is InputEventScreenTouch or event is InputEventMouseButton) and not event.pressed:
		failed=false
		if is_instance_valid(app):
			app.queue_free()
			app=null
		begin("startup")
		call_deferred("start_resources")
func _process(dt):
	._process(dt)
	if context!="startup" or failed or not resource_worker or not displayed: return
	resource_mutex.lock()
	var current=resource_progress
	resource_mutex.unlock()
	stage("MEMBUKA SUMBER DAYA",current)
	if resource_worker.is_alive(): return
	var scene=resource_worker.wait_to_finish()
	resource_worker=null
	if not scene:
		failure()
		return
	stage("MENYIAPKAN GARASI",.38)
	app=scene.instance()
	app.startup_host=self
	get_parent().get_parent().call_deferred("add_child",app)
func ready_lobby():
	ready()
	yield(self,"finished")
	close()
	print("P42 BOOT resources ready ms=",OS.get_ticks_msec()-start_ticks)
