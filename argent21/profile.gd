extends Reference
const Quality=preload("res://quality_policy.gd")
var path="user://argent-v1.cfg"
var car=0
var touch_layouts={}
var quality=2
var daytime=1
var muted=false
var adaptive=false
var best=[0.0,0.0,0.0,0.0,0.0,0.0,0.0]

func load_settings():
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK:
		# A failed parse may have left sections in the parser. Do not mix
		# them into a valid fallback profile from the prior atomic save.
		cfg=ConfigFile.new()
		if cfg.load(path+".bak")!=OK: return
	read_values(cfg)

func read_values(cfg):
	for key in options: options[key]=int(clamp(int(cfg.get_value("harbor",key,options[key])),1 if key=="laps" else (2 if key=="racers" else 0),CAPS[key]))
	var layouts=cfg.get_value("input","layouts",{})
	touch_layouts={}
	if layouts is Dictionary:
		for key in layouts:
			if key is String and layouts[key] is Dictionary: touch_layouts[key]=layouts[key].duplicate()
	var scores=cfg.get_value("harbor","records",{})
	if scores is Dictionary:
		for key in scores:
			if float(scores[key])>9 and float(scores[key])<36000: records[key]=float(scores[key])
	for i in range(7):
		var d=cfg.get_value("kits",str(i),{})
		kits[i]={}
		if not d is Dictionary: continue
		kits[i]=catalog.read_kit(d,int(cfg.get_value("kits","schema",1))<2,i)
		if d.has("plate"): kits[i].plate=plate(d.plate)
	car=int(clamp(int(cfg.get_value("v1","car",0)),0,best.size()-1))
	quality=Quality.normalize(cfg.get_value("v1","quality",2))
	daytime=int(clamp(int(cfg.get_value("v1","daytime",1)),0,3))
	muted=bool(cfg.get_value("v1","muted",false))
	adaptive=bool(cfg.get_value("v1","adaptive",false))
	for i in range(best.size()):
		var s=float(cfg.get_value("v1","best"+str(i),0))
		best[i]=s if s>=10 and s<36000 else 0.0

func store():
	var cfg=ConfigFile.new()
	for key in options: cfg.set_value("harbor",key,options[key])
	cfg.set_value("harbor","records",records)
	cfg.set_value("input","layouts",touch_layouts)
	cfg.set_value("kits","schema",3)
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

const CAPS={"map":2,"laps":5,"racers":6,"difficulty":3,"traffic":1,"weather":5,"climate":2,"camera":3,"control":2,"manual":1,"sensitivity":4,"deadzone":4,"volume":5,"wheel_side":1,"assist":3,"fps":4}
var options={"map":0,"laps":1,"racers":6,"difficulty":1,"traffic":1,"weather":0,"climate":0,"camera":0,"control":0,"manual":0,"sensitivity":2,"deadzone":1,"volume":4,"wheel_side":0,"assist":0,"fps":0}
var kits=[{},{},{},{},{},{},{}]
var records={}
const Catalog=preload("res://catalog.gd")
const PARTS=Catalog.PARTS
var catalog=Catalog.new()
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
