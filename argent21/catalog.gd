extends Reference
# Append-only IDs. Zero always means factory spec. Height is the only
# signed part ID. A paint swatch resolves to the original Color save field.
const KEYS=["paint","finish","wheel","rim","caliper","spoiler","body","height","tint","neon"]
const PARTS={"finish":14,"wheel":14,"rim":16,"caliper":16,"spoiler":14,"body":14,"height":2,"tint":5,"neon":15}
const PALETTE=["f13e12","086881","f3cb13","19d3ac","8b58e9","2364bf","b42c33"]
const FACTORY=["b7c8d0","dba967","eeeeea","a6b1c2","eacd9e","a6b1c2","606271"]
const PAINT=["","f9f9f4","b4c0cc","687482","353942","151921","751928","d42336","ff595b","fe7659","ef7508","edb937","f9e874","cced50","55bf52","0f643f","0ba375","15e3d3","0f97b5","0368ea","123189","1b214e","452a8a","922bef","e0b5fe","ef46a7","f199ab","bc6649","775041","625451","7d8253","d5bb95"]
const ACCENT=["","c8d1dc","252835","cc8149","e82d25","e9cf43","23ded3","32a8fd","3045c3","b849fe","f02f90","ff7711","bbff23","338d50","fff3e0","565f70","151619"]
const NEON=["000000","ff1431","ff5310","ffac17","ffed28","abff10","00ff46","10ffba","02e8ff","009bff","1842ff","8623ff","df00ff","ff0e91","ff94a7","e6faff"]
const NAMES={
	"finish":["Gloss","Metal","Matte","Satin","Chrome","Pearl","Carbon","Frost","Candy","Bronze","Jade / Iris","Aqua / Biru","Emas / Api","Iris / Biru","Ruby / Teal"],
	"wheel":["Standar","Empat","Tujuh","Balap 12","Tiga","Bintang","Turbin","Kipas","Rally","Orbit","Sarang","Cakra","Vector","Delta","Jari 16"],
	"spoiler":["Standar","Tanpa","GT","Bibir","Ducktail","Sprint","Busur","Twin","V","Jembatan","Swan","Rally","Pusat","Bilah","Enduro"],
	"body":["Standar","Sport","Touring","Sirkuit","Street","Rally","Blade","Vector","Sprint","Club","Trek","Evo","Split","Aero","Enduro"],
	"tint":["Bening","Asap","Gelap","Pekat","Biru","Perunggu"]
}
const DROP=[-.045,-.032,0.0,.032,.048]
# Schema 3 uses millimetres at the wheel centres. Keep old part IDs for
# loading P39, including named presets other tools can still select.
const MAX_HEIGHT=48
const KIT_OFFSET=[0,0,10,-17,6,23,-13,13,-15,11,-24,18,-21,-7,-19]
const EXTENTS=[2.221,2.343,2.066,2.305,2.192,2.386,2.451]

static func height_min(car,kit):
	# Reserve 22–26 mm at the lip on a level surface, with more allowance
	# for longer overhangs. The strut's compression stop is 98 mm.
	var margin=22+int(round((EXTENTS[car]-2.066)*10))
	var sill=120+min(0,KIT_OFFSET[kit.get("body",0)])
	return int(max(-96,margin-sill))

static func height_mm(kit,front):
	var n=kit.get("front_mm" if front else "rear_mm")
	if typeof(n)==TYPE_INT: return n
	var id=kit.get("height",0)
	if typeof(id)!=TYPE_INT or id< -2 or id>2: return 0
	return int(round(DROP[id+2]*1000))

static func bound_axles(kit,car):
	var low=height_min(car,kit)
	kit.front_mm=int(clamp(height_mm(kit,true),low,MAX_HEIGHT))
	kit.rear_mm=int(clamp(height_mm(kit,false),low,MAX_HEIGHT))

static func set_height_mm(kit,car,front,value):
	if not kit.has("front_mm") or not kit.has("rear_mm"): bound_axles(kit,car)
	kit["front_mm" if front else "rear_mm"]=int(clamp(round(value),height_min(car,kit),MAX_HEIGHT))
	kit.erase("height")
	if kit.has("unavailable"): kit.unavailable.erase("height")

const SHIFT=[["12bf69","a117ea"],["0bebec","1941c2"],["ffcb46","ec202c"],["b92efd","126bff"],["ed2055","00bcad"]]

func ids(key,kit):
	if key=="paint": return range(-1 if kit.has("legacy") else 0,PAINT.size())
	return range(-2 if key=="height" else 0,PARTS[key]+1)

func label(key,id):
	if key=="paint" and id<0: return "Arsip"
	if key=="neon" and id==0: return "OFF"
	if key=="height": return str(round(DROP[id+2]*1000))+" mm"
	if NAMES.has(key): return NAMES[key][id]
	return "Standar" if id==0 else "%02d"%id

func swatch(key,id,kit,car):
	match key:
		"paint":
			if id<0: return kit.legacy
			return Color(PAINT[id] if id else PALETTE[car])
		"neon": return Color(NEON[id])
		"rim": return Color(ACCENT[id] if id else FACTORY[car])
		"caliper": return Color(ACCENT[id] if id else "ce391a")
	return null

func selected(key,kit):
	if key!="paint": return kit.get(key,0)
	if not kit.has("paint"): return 0
	var id=PAINT.find(kit.paint.to_html(false))
	return id if id>0 else -1

func apply(key,id,kit,car):
	if not key in KEYS or not id in ids(key,kit): return false
	if key=="paint":
		if id==0: kit.erase("paint")
		else: kit.paint=swatch(key,id,kit,car)
	else:
		kit[key]=id
		if key=="height":
			kit.erase("front_mm")
			kit.erase("rear_mm")
			bound_axles(kit,car)
		elif key=="body" and kit.has("front_mm"):
			bound_axles(kit,car)
		if kit.has("unavailable"): kit.unavailable.erase(key)
	return true

# Never apply an unknown part, nor silently replace it with the last known
# style. Retain the raw ID so a future build can restore a missing choice.
func read_kit(d,old,car=0):
	var kit={}
	if d.get("legacy") is Color: kit.legacy=d.legacy
	if d.get("paint") is Color:
		kit.paint=d.paint
		# Never replace an explicit archived swatch with the currently active paint.
		if not kit.has("legacy") and (old or selected("paint",kit)<0): kit.legacy=d.paint
	var extra={}
	if d.get("unavailable") is Dictionary: extra=d.unavailable.duplicate()
	for key in PARTS:
		if not d.has(key) and not extra.has(key): continue
		var id=d.get(key,extra.get(key))
		if typeof(id)!=TYPE_INT: continue
		if id in ids(key,kit):
			kit[key]=id
			extra.erase(key)
		else: extra[key]=id
	if kit.has("height") or d.has("front_mm") or d.has("rear_mm"):
		for field in ["front_mm","rear_mm"]:
			if typeof(d.get(field))==TYPE_INT: kit[field]=d[field]
		bound_axles(kit,car)
	if not extra.empty(): kit.unavailable=extra
	return kit
