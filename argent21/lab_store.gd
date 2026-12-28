extends Reference
# Two alternating snapshots. A failed write always leaves the other generation intact.
var history=[]
var generation=0
var prefix="user://carzon-history-"
var warning=""

func load_history():
	history=[]
	generation=0
	for i in range(2):
		var f=File.new()
		if f.open(prefix+str(i),File.READ)!=OK: continue
		var parsed=JSON.parse(f.get_as_text())
		f.close()
		if parsed.error!=OK or not parsed.result is Dictionary: continue
		var d=parsed.result
		if d.get("generation",0)>generation and d.get("history",null) is Array:
			generation=int(d.generation)
			history=d.history
	return history

func persist():
	var f=File.new()
	var path=prefix+str((generation+1)%2)
	var content=JSON.print({"generation":generation+1,"history":history})
	if f.open(path,File.WRITE)==OK:
		f.store_string(content)
		f.close()
		if f.open(path,File.READ)==OK:
			var ok=f.get_as_text()==content
			f.close()
			if ok:
				generation+=1
				return true
	warning="Riwayat gagal ditulis"
	return false

func add(report):
	history.push_front(report)
	if history.size()>12:
		var old=history.pop_back()
		for ext in ["png","json","txt","csv"]:
			var path=filename(old,ext)
			if File.new().file_exists(path): Directory.new().remove(path)
	return persist()

func filename(report,ext):
	return "user://lab-"+report.id+"."+ext

func summary(d):
	var text="CARZON %s / %s / %s / %s / %s / %s\n" % [d.version,d.os,d.renderer,d.car,d.scenario,d.status]
	text+=d.get("daytime","-")+" / "+d.get("view","-")+" / Diagnosis "+d.get("diagnostic","STANDAR")+" / adaptif "+str(d.adaptive)+"\n"
	if d.has("map"): text+="%s / %s / %s / %d mobil / %s / %s / seed %d\n"%[d.map,d.weather_mode,d.weather,d.racers,d.difficulty,d.camera,d.seed]
	for r in d.rows:
		text+="%s %s  %.1fs  %.1f FPS  low1 %.1f  p95/99 %.1f/%.1f ms  >50ms %d  baterai %s C  termal %s\n" % [r.profile,r.render,r.seconds,r.fps,r.low1_fps,r.p95_ms,r.p99_ms,r.stalls,str(r.battery_max_c),str(r.thermal_max)]
	if not d.partial.empty(): text+="Parsial %s / %.1fs / %d interval\n" % [d.partial.profile,d.partial.seconds,d.partial.n]
	for r in d.rows:
		text+="MSAA enum %d / FXAA %s / perubahan resolusi %d / sensor maks %.2f ms / simpan maks %.2f ms\n" % [r.msaa,str(r.fxaa),r.adaptive_changes,r.get("sensor_max_ms",0),r.get("store_max_ms",0)]
		if r.has("worker_max_ms"):
			text+="Worker %s ms / PSS %s ms / umur maks %s ms / glow %s / interpolasi %s / stall sesudah sensor %d, simpan %d, resize %d\n"%[str(r.worker_max_ms),str(r.pss_max_ms),str(r.sensor_age_max_ms),str(r.glow),str(r.interpolation),r.post_sensor_stalls,r.post_store_stalls,r.post_resize_stalls]
			if d.scenario=="Lighthouse": text+="Alih %d / keluar %d / salah %d\n"%[r.tracking.handoffs,r.tracking.exits,r.tracking.errors]
	return text+"Saran: "+d.advice+" | Tidak mengukur latensi sentuh."

func export_report(d,ext):
	var path=filename(d,ext)
	if ext=="png": return path if File.new().file_exists(path) else ""
	var f=File.new()
	if f.open(path,File.WRITE)!=OK: return ""
	if ext=="csv":
		var fields=PoolStringArray(["version","id","os","api","engine","gpu","muted","adaptive","manual","diagnostic","daytime","view","renderer","car","scenario","status","requested_s","screen","map","weather","weather_mode","camera","controls","transmission","seed","configuration","difficulty","racers","method","advice"])
		var keys=PoolStringArray(["profile","render","scale","cap","seconds","n","fps","fps_min","fps_max","low1_fps","min_ms","median_ms","p95_ms","p99_ms","max_ms","over_16_67","over_33_33","stalls","over_100","laps","checkpoints","ai_gates","hits","contacts","resets","pss_peak_kib","engine_peak_bytes","battery_max_c","thermal_max","adaptive_changes","resolution_log","min_scale","msaa","fxaa","sensor_ms","sensor_max_ms","store_ms","store_max_ms","post_sensor_stalls","post_store_stalls","post_resize_stalls","vsync_requested","interpolation","glow","lighting","tracking","ticks_zero","ticks_multiple","sensor_source","sensor_replies","sensor_pending","worker_max_ms","pss_max_ms","sensor_age_max_ms","resize_max_ms","resize_events","stall_trace","sensors","physics","draw_calls_peak","vertices_peak","cameras","rivals","prior_grids","transitions","weather_changes","archived_weather","grip"])
		var head=PoolStringArray(fields)
		head.append_array(keys)
		f.store_csv_line(head)
		var rows=d.rows.duplicate()
		if not d.partial.empty(): rows.append(d.partial)
		for r in rows:
			var line=PoolStringArray()
			for k in fields: line.append(JSON.print(d[k]) if k=="configuration" and d.has(k) else str(d.get(k,"unavailable")))
			for k in keys: line.append(JSON.print(r[k]) if k in ["archived_weather","rivals","cameras","prior_grids","transitions","resolution_log","sensors","physics","lighting","tracking","resize_events","stall_trace"] and r.has(k) else str(r.get(k,"unavailable")))
			f.store_csv_line(line)
	else:
		if ext=="txt": f.store_string(summary(d)+"\n\n")
		f.store_string(JSON.print(d,"  "))
	var ok=f.get_error()==OK and f.get_position()>0
	f.close()
	return path if ok else ""
