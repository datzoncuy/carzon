extends SceneTree
const Store=preload("res://inspector_store.gd")
func _init(): call_deferred("run")
func run():
	var s=Store.new()
	s.root="user://p33-zip-fixture-"+str(OS.get_ticks_usec())+"/inspection_reports"
	var count=0
	var failed=0
	for target in [0,1,12,17]:
		while count<target:
			var img=Image.new()
			img.create(48,32,false,Image.FORMAT_RGB8)
			img.fill(Color(float(count)/18,.2,.65))
			var id=s.save_report(img,{"map_name":"PORT VELORA" if count%2 else "LAKE ARGENT","owner_description":"Fixture distinct %d"%count,"issue_category":"Building","issue_priority":"High","kind":"issue","game_version":"0.5.0-p33"})
			if id=="": failed+=1
			count+=1
		var out=s.export_all({"version":"0.5.0-p33","build_identifier":"QA"})
		if not out.ok or out.count!=target or s.list_reports().size()!=target:
			print("FAIL",out)
			failed+=1
		else: print("ZIP ",target," ",ProjectSettings.globalize_path(out.path))
	print("P33 ZIP FAILURES ",failed)
	quit(1 if failed else 0)
