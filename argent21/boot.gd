extends "res://p42_loading.gd"
# Only actual foreground display counts toward the standalone logo phase.
var loader=null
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
	loader=ResourceLoader.load_interactive("res://main.tscn")
	if not loader: failure()
	else: stage("MEMBUKA SUMBER DAYA",0)
func failure():
	failed=true
	phase="GAGAL MEMUAT / KETUK UNTUK ULANG"
	loader=null
func _gui_input(event):
	if failed and (event is InputEventScreenTouch or event is InputEventMouseButton) and not event.pressed:
		failed=false
		begin("startup")
		call_deferred("start_resources")
func _process(dt):
	._process(dt)
	if context!="startup" or failed or not loader or not displayed: return
	var rc=loader.poll()
	if rc==OK: stage("MEMBUKA SUMBER DAYA",.36*float(loader.get_stage())/max(1,loader.get_stage_count()))
	elif rc==ERR_FILE_EOF:
		var scene=loader.get_resource()
		loader=null
		stage("MENYIAPKAN GARASI",.38)
		if not scene:
			failure()
			return
		app=scene.instance()
		app.startup_host=self
		get_parent().get_parent().call_deferred("add_child",app)
	else: failure()
func ready_lobby():
	ready()
	yield(self,"finished")
	close()
	print("P42 BOOT resources ready ms=",OS.get_ticks_msec()-start_ticks)
