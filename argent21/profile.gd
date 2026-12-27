extends Reference
const FILE="user://argent-v1.cfg"
var car=0
var quality=2
var daytime=1
var muted=false
var adaptive=true
var best=[0.0,0.0,0.0]

func load_settings():
	var cfg=ConfigFile.new()
	if cfg.load(FILE)!=OK and cfg.load(FILE+".bak")!=OK: return
	read_values(cfg)

func read_values(cfg):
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
	cfg.set_value("v1","daytime",daytime)
	cfg.set_value("v1","car",car)
	cfg.set_value("v1","quality",quality)
	cfg.set_value("v1","muted",muted)
	cfg.set_value("v1","adaptive",adaptive)
	for i in range(best.size()): cfg.set_value("v1","best"+str(i),best[i])
	if cfg.save(FILE+".new")!=OK: return false
	var dir=Directory.new()
	if dir.file_exists(FILE):
		if dir.file_exists(FILE+".bak"): dir.remove(FILE+".bak")
		if dir.rename(FILE,FILE+".bak")!=OK: return false
	return dir.rename(FILE+".new",FILE)==OK
