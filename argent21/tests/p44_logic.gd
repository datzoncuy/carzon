extends SceneTree
const Policy=preload("res://quality_policy.gd")
const Profile=preload("res://profile.gd")
var checks=0
var failures=0
func _init():call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		print("P44 LOGIC FAIL ",label)
func run():
	check(Policy.NAMES==["LEGACY","LOW","MEDIUM","HIGH","ULTRA","MAX"],"six stable ids")
	check(Policy.features(5)==4 and Policy.normalize(-5)==0 and Policy.normalize(99)==5,"clamps and feature tier")
	for api in ["GLES2","GLES3"]:
		for platform in ["Android","X11"]:
			for root in [Vector2(1280,576),Vector2(2000,900),Vector2(2400,1080),Vector2(3840,2160),Vector2(2160,3840),Vector2(7680,4320),Vector2(1,1)]:
				for tier in range(6):
					var q=Policy.qualify(root,tier,api,platform)
					check(q.valid and Policy.fits(q.size,api,platform),"bounded target")
					check(abs(q.size.x/q.size.y-root.x/root.y)<=max(1,root.x/root.y)/q.size.y+.002,"aspect preserved")
					var off=Policy.effective(root,tier,api,platform,false,.1)
					check(off.size==q.size and off.adaptive_scale==1,"OFF ignores pressure")
					var on=Policy.effective(root,tier,api,platform,true,.1)
					check(on.size.x<=q.size.x and on.size.y<=q.size.y and on.adaptive_scale==Policy.floor_for(tier),"ON floor")
					if tier==5:
						check(q.supersample or q.status.begins_with("MAX TIDAK DIDUKUNG"),"truthful MAX")
	check(Policy.qualify(Vector2.ZERO,5,"GLES3","Android").valid==false,"zero screen")
	check(Policy.qualify(Vector2(2400,1080),4,"GLES3","Android").size==Vector2(2400,1080),"native Ultra")
	check(Policy.qualify(Vector2(2400,1080),5,"GLES3","Android").size==Vector2(3600,1620),"supersampled MAX")
	check(Policy.qualify(Vector2(3840,2160),5,"GLES3","X11").status.begins_with("MAX TIDAK DIDUKUNG"),"unsupported shown")
	check(Policy.aa("GLES2",4,true,Vector2(960,432),false).msaa==Viewport.MSAA_DISABLED,"inspect safety")
	check(Policy.aa("GLES3",5,false,Vector2(3000,1350),true).fxaa==false,"no FXAA over SSAA")
	var profile=Profile.new()
	check(not profile.adaptive,"fresh default OFF")
	var cf=ConfigFile.new()
	cf.set_value("v1","quality",4)
	profile.read_values(cf)
	check(not profile.adaptive and profile.quality==4,"missing adaptive OFF")
	cf.set_value("v1","adaptive",true)
	cf.set_value("v1","quality",5)
	profile.read_values(cf)
	check(profile.adaptive and profile.quality==5,"explicit old ON and new MAX")
	cf.set_value("v1","adaptive",false)
	profile.read_values(cf)
	check(not profile.adaptive and profile.quality==5,"explicit OFF")
	profile.path="user://p44-test-only.cfg"
	profile.kits[0]={"plate":"P44","height_f":-16,"height_r":18}
	profile.records["2-2-0"]=123.4
	profile.options["control"]=1
	profile.touch_layouts={"TOMBOL":{"gas":Vector2(.8,.9)}}
	check(profile.store(),"atomic store")
	var loaded=Profile.new()
	loaded.path=profile.path
	loaded.load_settings()
	check(loaded.quality==5 and not loaded.adaptive,"restore MAX and OFF")
	check(loaded.kits[0].plate=="P44","restore plate")
	check(abs(loaded.records["2-2-0"]-123.4)<.0001,"restore record")
	check(loaded.options.control==1,"restore control")
	check(loaded.touch_layouts.has("TOMBOL") and loaded.touch_layouts["TOMBOL"].has("gas") and loaded.touch_layouts["TOMBOL"]["gas"].distance_to(Vector2(.8,.9))<.00001,"restore control layout")
	print("P44 LOGIC CHECKS ",checks," FAILURES ",failures)
	quit(0 if failures==0 else 1)
