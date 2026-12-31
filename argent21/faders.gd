extends Reference
# Coordinates are in the same safe-area units as hud.gd. A drag belongs
# to its original finger until release, even when outside the track.
const C=preload("res://catalog.gd")
const AXLES=["front_mm","rear_mm"]
const KEYS=["front_mm","rear_mm","zoom_view","zoom_photo","zoom_fov"]
const INSET=19.0
var captures={}
var dirty=false
var framing=0.0
var custom_zoom=0.0
var target_zoom=0.0

func flush(g):
	captures.clear()
	if dirty:
		g.save()
		dirty=false

func clear(g):
	flush(g)
	framing=0.0
	custom_zoom=0.0
	target_zoom=0.0

func lane(h,key,x,y,w,height,progress,origin):
	var rect=Rect2(x,y,w,height)
	h.zones[key]=rect
	var focused=captures.values().has(key)
	var v=height-2*INSET
	var cx=x+w*.5
	var top=y+INSET
	var cy=top+v*(1.0-clamp(progress,0,1))
	var mid=top+v*(1.0-origin)
	for i in range(21):
		var major=i%5==0
		var size=10 if major else 5
		var row=top+v*float(i)/20
		h.box(cx-10-size,row,size,1,h.MUTE if major else h.SOFT)
		h.box(cx+10,row,size,1,h.MUTE if major else h.SOFT)
	h.box(cx-3,top,6,v,h.INK)
	h.box(cx-2,min(mid,cy),4,abs(cy-mid),h.TEAL)
	h.box(cx-23,mid-1,46,2,h.FIRE if key in AXLES else h.MILK)
	h.surface(cx-24,cy-13,48,26,h.MILK if focused else h.TEAL,h.INK)
	for j in [-1,0,1]: h.box(cx-10,cy+j*4-1,20,1.7,h.INK)

func axles(h):
	var g=h.g
	var kit=g.cfg.kits[g.cfg.car]
	var low=C.height_min(g.cfg.car,kit)
	var x=h.width-h.m-266
	h.surface(x,99,188,338,h.FOG)
	h.txt(x+94,126,"SETELAN    /    MM",16,h.MUTE,false,1)
	h.box(x+10,137,168,1,h.SOFT)
	h.box(x+94,146,1,248,h.SOFT)
	for i in range(2):
		var mm=C.height_mm(kit,i==0)
		var cx=x+47+94*i
		h.txt(cx,161,"DEPAN" if i==0 else "BELAKANG",17,h.MILK,true,1)
		h.txt(cx,193,"%+d"%mm if mm else "0",31,h.TEAL,true,1)
		lane(h,AXLES[i],cx-42,201,84,193,inverse_lerp(low,C.MAX_HEIGHT,mm),inverse_lerp(low,C.MAX_HEIGHT,0))
	var model=g.cars[g.cfg.car]
	var lift=model.clearance_lift
	var note="AKTUAL   %+d   /   %+d"%[model.applied_mm(true),model.applied_mm(false)] if lift>.001 else "0   /   STANDAR"
	h.txt(x+94,420,note,15,h.FIRE if lift>.001 else h.MUTE,false,1)

func lens(h,key="zoom_view"):
	var g=h.g
	var x=h.width-h.m-66
	var studio=key=="zoom_fov"
	var full=g.orb.full or key=="zoom_photo"
	var y=109 if full else 99
	var height=338
	var value
	if studio:
		y=108
		height=340
		value=inverse_lerp(100.0,35.0,g.studio.fov)
	elif key=="zoom_photo": value=inverse_lerp(11.5,3.85,g.photo.radius)
	elif g.shop.editing(): value=inverse_lerp(-.53,1.43,g.orb.desired)
	elif full: value=inverse_lerp(-1.96,1.43,g.orb.desired)
	else: value=inverse_lerp(-1.96,1.43,target_zoom)
	h.surface(x,y,66,height,h.FOG)
	h.txt(x+33,y+28,"FOV" if studio else "ZOOM",17,h.MILK,true,1)
	lane(h,key,x,y+37,66,height-80,value,0)
	h.txt(x+33,y+height-15,"%d°"%round(g.studio.fov) if studio else "%d%%"%round(100*value),16,h.TEAL,false,1)

func touch(h,id,p,pressed,drag):
	var g=h.g
	if not captures.has(id):
		if not pressed or drag: return false
		for key in KEYS:
			if h.zones.has(key) and h.zones[key].has_point(p):
				if key in captures.values(): return true
				captures[id]=key
				break
		if not captures.has(id): return false
	var key=captures[id]
	if not pressed or not h.zones.has(key):
		captures.erase(id)
		if dirty and not ("front_mm" in captures.values() or "rear_mm" in captures.values()):
			g.save()
			dirty=false
		h.update()
		return true
	var rect=h.zones[key]
	var t=clamp((rect.end.y-INSET-p.y)/(rect.size.y-2*INSET),0.0,1.0)
	if key in AXLES:
		var kit=g.cfg.kits[g.cfg.car]
		var mm=round(lerp(float(C.height_min(g.cfg.car,kit)),float(C.MAX_HEIGHT),t))
		if mm!=C.height_mm(kit,key==AXLES[0]):
			C.set_height_mm(kit,g.cfg.car,key==AXLES[0],mm)
			g.cars[g.cfg.car].set_stance(kit)
			dirty=true
	elif key=="zoom_photo":
		g.photo.radius=clamp(lerp(11.5,3.85,t),3.85,11.5)
	elif key=="zoom_fov":
		g.studio.fov=round(lerp(100.0,35.0,t))
		g.studio.apply_camera()
	elif g.shop.editing() or g.orb.full:
		g.orb.desired=lerp(-.53 if g.shop.editing() else -1.96,1.43,t)
	else: target_zoom=lerp(-1.96,1.43,t)
	h.update()
	return true

func tick(dt,show_axles):
	var weight=1.0-exp(-dt*13.0)
	custom_zoom=lerp(custom_zoom,target_zoom,weight)
	framing=lerp(framing,1.0 if show_axles else 0.0,weight)

# Keep the window between the palette and the slider column clear during
# orbit. Only the viewing angle changes. The A1 eye stays inside the bay.
func fit_view(g,eye,v):
	var h=g.hud
	var left=h.m+253
	var right=h.width-h.m-78-200*framing
	var pixels=g.screen
	var middle=(h.rect_position.x+(left+right)*.5*h.k)/pixels.x
	var space=(right-left)*h.k/pixels.y
	var aim=v.pos+Vector3.UP*.73
	var centre=aim-eye
	var dir=centre.normalized()
	var side=dir.cross(Vector3.UP).normalized()
	var radius=centre.length()
	var half_length=g.cars[g.cfg.car].extent+.08
	var zoom=g.orb.zoom if g.shop.editing() else custom_zoom
	var base=(6.28 if g.shop.editing() else 7.28)-zoom+half_length-2.38
	var half_tan=max(.325,(half_length+.24)/max(space*base,.01))
	# A diagonal view can project the nearest front or rear corner beyond
	# the side silhouette. Bound all four corners inside the usable width.
	var f=v.forward()*half_length
	var r=v.forward().cross(Vector3.UP)*1.04
	var margin=max(.01,space*.5)
	for offset in [f+r,f-r,-f+r,-f-r]:
		var d=max(1.0,radius+offset.dot(dir)-abs(dir.y)*.79)
		half_tan=max(half_tan,abs(offset.dot(side))/(2.0*d*margin))
	half_tan=max(half_tan,abs(dir.y)*.47+.26)
	var centre_shift=2.0*(.5-middle)*pixels.aspect()*radius*half_tan
	return [aim+side*centre_shift,rad2deg(2*atan(half_tan))]
