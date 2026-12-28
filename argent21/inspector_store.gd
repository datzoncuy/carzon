extends Reference
# Independent from player profile/lab. Each report has a complete immutable packet.
var root="user://inspection_reports"
const SCHEMA=1
const CATEGORIES=["Building","Ship","Vehicle","Road","Barrier","Terrain","Vegetation","Texture","Material","Lighting","Weather","Collision","Performance","Other"]
const PRIORITIES=["Low","Medium","High","Critical"]
func valid_id(id):
	if not id is String or id.length()<3 or id.length()>64: return false
	for i in range(id.length()):
		if not id.substr(i,1) in "0123456789-": return false
	return true
func path(id,ext):
	return root+"/"+id+"/"+ext if valid_id(id) and ext in ["screenshot.png","report.json","report.txt"] else ""
func read(id):
	var f=File.new()
	if not valid_id(id) or f.open(path(id,"report.json"),File.READ)!=OK: return {}
	var p=JSON.parse(f.get_as_text())
	f.close()
	if p.error!=OK or not p.result is Dictionary: return {}
	var d=p.result
	if d.get("schema_version",0)!=SCHEMA or d.get("report_id","")!=id or not File.new().file_exists(path(id,"screenshot.png")): return {}
	return d
func list_reports():
	var found=[]
	var dir=Directory.new()
	if dir.open(root)!=OK: return found
	dir.list_dir_begin(true,true)
	var n=dir.get_next()
	while n!="":
		if dir.current_is_dir() and valid_id(n): found.append(n)
		n=dir.get_next()
	dir.list_dir_end()
	found.sort()
	found.invert()
	var result=[]
	for id in found:
		var report=read(id)
		if not report.empty(): result.append(report)
	return result
func save_image(img):
	var dir=Directory.new()
	if not dir.dir_exists(root) and dir.make_dir_recursive(root)!=OK: return ""
	var id="%d-%d"%[OS.get_unix_time(),OS.get_ticks_usec()]
	while dir.dir_exists(root+"/"+id): id+="-1"
	if dir.make_dir(root+"/"+id)!=OK: return ""
	if img==null or img.is_empty() or img.save_png(path(id,"screenshot.png"))!=OK:
		dir.remove(root+"/"+id)
		return ""
	return id
func save_report(img,metadata):
	var id=save_image(img)
	if id=="": return ""
	var d=metadata.duplicate(true)
	d.schema_version=SCHEMA
	d.report_id=id
	d.screenshot_filename="screenshot.png"
	var content=JSON.print(d,"  ")
	var f=File.new()
	if f.open(path(id,"report.txt"),File.WRITE)!=OK:
		remove(id)
		return ""
	f.store_string(summary(d)+"\n\n"+content)
	var ok=f.get_error()==OK
	f.close()
	if not ok or f.open(path(id,"report.json"),File.WRITE)!=OK:
		remove(id)
		return ""
	f.store_string(content)
	ok=f.get_error()==OK
	f.close()
	if not ok or read(id).empty():
		remove(id)
		return ""
	return id
func summary(d):
	return "CARZON %s | %s | %s / %s\n%s\n%s\nPosisi %s | Rotasi %s | FOV %s\n%s"%[d.get("game_version","?"),d.get("map_name","?"),d.get("issue_category","?"),d.get("issue_priority","?"),d.get("report_id",""),d.get("owner_description",""),str(d.get("camera_world_position",null)),str(d.get("camera_rotation",null)),str(d.get("camera_fov",null)),d.get("timestamp","")]
func remove(id):
	if not valid_id(id): return false
	var dir=Directory.new()
	for ext in ["report.json","report.txt","screenshot.png"]:
		var p=path(id,ext)
		if File.new().file_exists(p) and dir.remove(p)!=OK: return false
	return dir.remove(root+"/"+id)==OK
