extends SceneTree
const Store=preload("res://inspector_store.gd")
var fails=0
func expect(ok,msg):
	if not ok:
		fails+=1
		print("FAIL ",msg)
func _init(): call_deferred("run")
func run():
	var s=Store.new()
	s.root="user://inspection-test-"+str(OS.get_ticks_usec())
	var img=Image.new()
	img.create(16,8,false,Image.FORMAT_RGB8)
	img.fill(Color(.2,.4,.7))
	var id=s.save_report(img,{"map_name":"PORT VELORA","owner_description":"QA fixture, not rendered screenshot","selected_object_id":null,"timestamp":"2026-12-28T00:00:00Z","game_version":"0.4.3-p321"})
	expect(s.valid_id(id),"id")
	expect(not s.valid_id("../bad"),"path restriction")
	var r=s.read(id)
	expect(r.get("schema_version",0)==1 and r.get("report_id","")==id,"metadata")
	expect(r.get("screenshot_filename","")=="screenshot.png" and r.get("selected_object_id","wrong")==null,"linked area")
	var reload=Store.new()
	reload.root=s.root
	expect(reload.list_reports().size()==1,"reload fresh object")
	var actual=Image.new()
	expect(actual.load(s.path(id,"screenshot.png"))==OK and actual.get_width()==16,"PNG readback")
	expect(reload.remove(id) and reload.list_reports().empty(),"delete only report")
	Directory.new().remove(s.root)
	print("P321 STORE FAILURES ",fails)
	quit(1 if fails else 0)
