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

# Run in an isolated worker thread so export never blocks HUD / touch rendering.
func export_all(info):
	var result={"ok":false,"count":0,"path":"","error":"","warnings":[]}
	var dir=Directory.new()
	var archive_dir=root.get_base_dir()+"/inspection_exports"
	if dir.make_dir_recursive(archive_dir)!=OK and not dir.dir_exists(archive_dir):
		result.error="Folder ekspor tidak tersedia"
		return result
	var t=OS.get_datetime()
	var stamp="%04d%02d%02d_%02d%02d%02d"%[t.year,t.month,t.day,t.hour,t.minute,t.second]
	var out=archive_dir+"/CARZON_VisualReports_"+stamp+"_"+str(OS.get_ticks_usec())+".zip"
	var tmp=out+".part"
	var zip=preload("res://report_zip.gd").new()
	if not zip.start(tmp):
		result.error="Ruang penyimpanan / akses gagal"
		return result
	var all=list_reports()
	var report_ids=[]
	var entries=[]
	var maps={}
	var priorities={}
	var summaries=[]
	var counts=0
	if dir.open(root)==OK:
		dir.list_dir_begin(true,true)
		var n=dir.get_next()
		while n!="":
			if dir.current_is_dir() and valid_id(n) and read(n).empty(): result.warnings.append("Invalid/missing report packet: "+n)
			n=dir.get_next()
		dir.list_dir_end()
	for d in all:
		var id=d.report_id
		report_ids.append(id)
		var map_name=str(d.get("map_name","Unknown"))
		var prio=str(d.get("issue_priority","Unknown"))
		maps[map_name]=maps.get(map_name,0)+1
		priorities[prio]=priorities.get(prio,0)+1
		summaries.append(summary(d))
		if d.get("kind","issue")=="capture": counts+=1
		for ext in ["screenshot.png","report.json","report.txt"]:
			var f=path(id,ext)
			var relative="reports/"+id+"/"+ext
			if not File.new().file_exists(f):
				result.warnings.append("Missing: "+relative)
				continue
			if not zip.add_path(relative,f):
				zip.abort()
				dir.remove(tmp)
				result.error=zip.failure
				return result
			entries.append({"path":relative,"sha256":File.new().get_sha256(f)})
	var manifest={"archive_schema_version":1,"export_timestamp":stamp,"application_version":info.get("version",null),"build_identifier":info.get("build_identifier",null),"source_commit":info.get("source_commit",null),"total_reports":all.size(),"total_captures":counts,"total_files":entries.size()+2,"report_ids":report_ids,"map_distribution":maps,"priority_distribution":priorities,"files":entries,"missing_file_warnings":result.warnings}
	var title="CARZON Visual Reports\n"+stamp+"\nVersion "+str(info.get("version","Unknown"))+"\nTotal: "+str(all.size())+"\n\n"
	if not zip.add_bytes("manifest.json",JSON.print(manifest,"  ").to_utf8()) or not zip.add_bytes("SUMMARY.txt",(title+PoolStringArray(summaries).join("\n\n")).to_utf8()) or not zip.finish():
		zip.abort()
		dir.remove(tmp)
		result.error="Gagal menulis ZIP"
		return result
	if dir.rename(tmp,out)!=OK:
		dir.remove(tmp)
		result.error="Gagal finalisasi ZIP"
		return result
	result.ok=true
	result.count=all.size()
	result.path=out
	var f=File.new()
	if f.open(out,File.READ)==OK:
		result.bytes=f.get_len()
		f.close()
	return result
