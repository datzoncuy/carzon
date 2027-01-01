extends Reference
# Screen-native HUD remains independent of the bounded offscreen 3D target.
# Limits below are conservative allocation policy, NOT measured GPU capability.
const LEGACY=0
const LOW=1
const MEDIUM=2
const HIGH=3
const ULTRA=4
const MAX=5
const COUNT=6
const NAMES=["LEGACY","LOW","MEDIUM","HIGH","ULTRA","MAX"]
const HEIGHTS=[540,630,675,765,900,900]
const CAPS=[30,60,60,60,60,60]
const TIERS=[0,1,2,3,4,5]
const MAX_SCALES=[1.5,1.25,1.15]
const MAX_WIDTH=3840
const MAX_HEIGHT=2160
const GLES2_PIXELS=3600000
const GLES3_PIXELS=6220800
const MAX_DESKTOP_PIXELS=8294400

static func normalize(value):
	return int(clamp(int(value),LEGACY,MAX))

static func features(value):
	return min(normalize(value),ULTRA)

static func floor_for(value):
	var tier=normalize(value)
	return .84 if tier<=LOW else (.70 if tier<=HIGH else .78)

static func budget(api,platform):
	if api=="GLES2": return GLES2_PIXELS
	return GLES3_PIXELS if platform=="Android" else MAX_DESKTOP_PIXELS

static func size_at(root,factor):
	return Vector2(max(1,floor(root.x*factor)),max(1,floor(root.y*factor)))

static func fits(size,api,platform):
	var w=MAX_WIDTH if size.x>=size.y else MAX_HEIGHT
	var h=MAX_HEIGHT if size.x>=size.y else MAX_WIDTH
	return size.x<=w and size.y<=h and size.x*size.y<=budget(api,platform)

static func qualify(root,value,api,platform):
	var tier=normalize(value)
	if root.x<1 or root.y<1:
		return {"valid":false,"size":Vector2(1,1),"scale":0.0,"status":"MENUNGGU LAYAR","supersample":false}
	var w=MAX_WIDTH if root.x>=root.y else MAX_HEIGHT
	var h=MAX_HEIGHT if root.x>=root.y else MAX_WIDTH
	var safe=min(1.0,min(float(w)/root.x,min(float(h)/root.y,sqrt(float(budget(api,platform))/(root.x*root.y)))))
	var factor=safe
	var status="NATIVE"
	if tier<ULTRA:
		factor=min(safe,float(HEIGHTS[tier])/root.y)
		status="TARGET PROFIL"
	else:
		if tier==MAX and factor>=.999:
			# Selecting MAX opts into the highest bounded scale available.
			# No claim that it meets 60 FPS; actual device assessment required.
			for scale in MAX_SCALES:
				if size_at(root,scale).x>root.x and size_at(root,scale).y>root.y and fits(size_at(root,scale),api,platform):
					factor=scale
					break
		if tier==MAX:
			status="MAX %.2fx · BATAS ALOKASI"%factor if factor>1.001 else "MAX TIDAK DIDUKUNG · TARGET AMAN"
		elif factor<.999:
			status="ULTRA TERBATAS · TARGET AMAN"
	var target=size_at(root,factor)
	return {"valid":true,"size":target,"scale":factor,"status":status,"supersample":factor>1.001,"pixel_budget":budget(api,platform)}

static func effective(root,value,api,platform,adaptive_enabled,adaptive_scale):
	var q=qualify(root,value,api,platform)
	if not q.valid: return q
	var z=clamp(adaptive_scale,floor_for(value),1.0) if adaptive_enabled else 1.0
	q["fixed_size"]=q.size
	q.size=size_at(root,q.scale*z)
	q["adaptive_scale"]=z
	q["actual_scale"]=q.size.y/root.y
	return q

static func aa(api,tier,inspection,size,supersample):
	# P43 compatibility: readback in GLES2 inspection/photo can be black with MSAA.
	# Actual P43 GLES2 Ultra world/intro captures were black with MSAA on llvmpipe.
	# No standard MSAA on the offscreen world; keep explicit Lab diagnostics.
	# Avoid redundant AA during real supersampling. Keep established
	# GLES3 FXAA at ordinary scales until matched renderer evidence says otherwise.
	var multisample=false
	return {"msaa":Viewport.MSAA_2X if multisample else Viewport.MSAA_DISABLED,"fxaa":api=="GLES3" and not supersample}


# Yield rendering/prewarm tasks to an existing loading photo transition.
# Only schedule work; do not alter the loader's gallery, clocks, or fade state.
static func staged_frame(tree, observer=null, reserve=.10):
	yield(tree,"idle_frame")
	while is_instance_valid(observer) and observer.active and observer.displayed and observer.foreground and (observer.dip_state!=0 or (observer.next_tex!=null and observer.image_age>=observer.SLIDE_INTERVAL-reserve)):
		yield(tree,"idle_frame")
