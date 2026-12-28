extends Reference
var path="user://argent-v1.cfg"
var car=0
var quality=2
var daytime=1
var muted=false
var adaptive=true
var best=[0.0,0.0,0.0,0.0,0.0,0.0,0.0]

func load_settings():
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK and cfg.load(path+".bak")!=OK: return
	read_values(cfg)

func read_values(cfg):
	for key in options: options[key]=int(clamp(int(cfg.get_value("harbor",key,options[key])),1 if key=="laps" else 0,CAPS[key]))
	var scores=cfg.get_value("harbor","records",{})
	if scores is Dictionary:
		for key in scores:
			if float(scores[key])>9 and float(scores[key])<36000: records[key]=float(scores[key])
	for i in range(7):
		var d=cfg.get_value("kits",str(i),{})
		kits[i]={}
		if not d is Dictionary: continue
		if d.has("paint") and d.paint is Color: kits[i].paint=d.paint
		if d.has("plate"): kits[i].plate=plate(d.plate)
		for key in PARTS:
			if d.has(key): kits[i][key]=int(clamp(int(d[key]),-1 if key=="height" else 0,PARTS[key]))
	car=int(clamp(int(cfg.get_value("v1","car",0)),0,best.size()-1))
	quality=int(clamp(int(cfg.get_value("v1","quality",2)),0,4))
	daytime=int(clamp(int(cfg.get_value("v1","daytime",1)),0,3))
	muted=bool(cfg.get_value("v1","muted",false))
	adaptive=bool(cfg.get_value("v1","adaptive",true))
	for i in range(best.size()):
		var s=float(cfg.get_value("v1","best"+str(i),0))
		best[i]=s if s>=10 and s<36000 else 0.0

func store():
	var cfg=ConfigFile.new()
	for key in options: cfg.set_value("harbor",key,options[key])
	cfg.set_value("harbor","records",records)
	for i in range(7): cfg.set_value("kits",str(i),kits[i])
	cfg.set_value("v1","daytime",daytime)
	cfg.set_value("v1","car",car)
	cfg.set_value("v1","quality",quality)
	cfg.set_value("v1","muted",muted)
	cfg.set_value("v1","adaptive",adaptive)
	for i in range(best.size()): cfg.set_value("v1","best"+str(i),best[i])
	if cfg.save(path+".new")!=OK: return false
	var dir=Directory.new()
	if dir.file_exists(path):
		if dir.file_exists(path+".bak"): dir.remove(path+".bak")
		if dir.rename(path,path+".bak")!=OK: return false
	return dir.rename(path+".new",path)==OK

const CAPS={"map":1,"laps":5,"difficulty":3,"traffic":1,"weather":5,"climate":2,"camera":3,"control":2,"manual":1,"sensitivity":4,"deadzone":4,"volume":5,"wheel_side":1,"assist":3,"fps":4}
var options={"map":0,"laps":1,"difficulty":1,"traffic":1,"weather":0,"climate":0,"camera":0,"control":0,"manual":0,"sensitivity":2,"deadzone":1,"volume":4,"wheel_side":0,"assist":0,"fps":0}
var kits=[{},{},{},{},{},{},{}]
var records={}
const PARTS={"finish":2,"wheel":3,"rim":6,"caliper":6,"spoiler":2,"body":1,"height":1,"tint":3}
func plate(value):
	var s=""
	for ch in str(value).to_upper():
		if "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ".find(ch)>=0 and s.length()<7: s+=ch
	return s.strip_edges()
func record_key():
	return "%d-%d-%d"%[options.map,options.laps,car]
func personal():
	return best[car] if options.map==0 and options.laps==1 else records.get(record_key(),0.0)
func improve(value):
	if personal()>0 and personal()<=value: return false
	if options.map==0 and options.laps==1: best[car]=value
	else: records[record_key()]=value
	return true
