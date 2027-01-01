extends SceneTree
var checks=0
var failures=0
const Loader=preload("res://p42_loading.gd")
const Route=preload("res://route_hud.gd")
func _init(): call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		print("P43 FAIL ",label)
func run():
	var last=0.0
	for i in range(101):
		var x=i/100.0
		var y=Loader.logo_ease(x)
		check(y>=last and y>=0 and y<=1,"monotone bezier")
		last=y
	check(Loader.logo_ease(0)==0 and Loader.logo_ease(1)==1,"exact endpoints")
	check(Loader.logo_ease(.5)>.75,"asymmetric owner easing")
	for j in range(4):
		check(Loader.logo_progress(0,j)==0 and Loader.logo_progress(1,j)==1,"same alpha and translation progress")
	var route=Route.new()
	var lengths=[]
	for i in [0,1,2]:
		route.prepare_selected(i)
		check(route.points.size()==257 and route.meters.size()==257 and route.bounds.size.x>10,"selected route exact "+str(i))
		lengths.append(route.meters[256])
	check(lengths[0]!=lengths[1] and lengths[1]!=lengths[2],"distinct route length")
	for i in [2,0,1,0,2]:
		route.prepare_selected(i)
		check(abs(route.meters[256]-lengths[i])<.001,"selected route cache")
	check(route.preview_routes.size()==3,"all maps cached")
	var loader=Loader.new()
	for m in range(3):
		for i in range(8):
			loader.deck.append("race-%d-%d.jpg.raw"%[m,i])
	loader.rng.seed=73
	for r in range(3):
		loader.shuffle()
		var prior=""
		var count=0
		for path in loader.deck:
			check(path!=prior,"no repeated gallery item")
			if prior!="" and loader.photo_map(prior)!=loader.photo_map(path): count+=1
			prior=path
		check(count>=20,"varied map adjacency")
		loader.shown=[prior]
	loader.free()
	print("P43 LOGIC CHECKS ",checks," FAILURES ",failures)
	quit(1 if failures else 0)
