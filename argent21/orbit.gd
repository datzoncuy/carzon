extends Reference
# Shared angular controls. Keep unwrapped angles during a turn, even at 2pi.
var turn=0.0
var queued=0
var phase=0.0
var full=false
var mix_in=0.0
var yaw=0.0
var pitch=.244
var zoom=0.0
var finger=-99
var last=Vector2.ZERO
var desired=0.0

func reset():
	finger=-99
	full=false
	mix_in=0
	zoom=0
	pitch=.244
	queued=0
	phase=0
	desired=0

func tick(dt,shop):
	if queued:
		var portion=min(1.0,phase+dt/.49)
		var delta=(smoothstep(0,1,portion)-smoothstep(0,1,phase))*PI*.25
		if shop: yaw+=delta
		else: turn+=delta
		phase=portion
		if phase>=1:
			queued-=1
			phase=0
			turn=wrapf(turn,0,TAU)
	mix_in=move_toward(mix_in,1.0 if full else 0.0,dt*2.45)
	zoom=lerp(zoom,desired,1-exp(-dt*13))

func touch(g,id,p,pressed,drag):
	var shop=g.shop.editing()
	if not (g.state=="garage" or shop): return false
	# Synthetic control probes can use named fingers. Accept arbitrary
	# identities without a mixed-type comparison on the Godot 3 VM.
	if typeof(finger)==typeof(id) and finger==id:
		if not pressed:
			finger=-99
		elif drag:
			var d=p-last
			if full or shop or d.length()>16:
				if not full and not shop:
					full=true
					yaw=turn-.81-.16*sin(g.orbit*.41)
					pitch=.164
					desired=0
					zoom=0
					g.hud.zones.clear()
				yaw-=d.x*.009
				pitch=clamp(pitch+d.y*.005,.14,.98)
				last=p
		return true
	if not pressed or drag or not (g.state=="garage" or shop): return false
	for zone in g.hud.zones.values():
		if zone.has_point(p): return false
	if full or shop or (p.x>g.hud.m+327 and p.y>97 and p.y<431 and not queued):
		if typeof(finger)==TYPE_INT and finger==-99 and (not shop or p.x>g.hud.m+334):
			finger=id
			last=p
		return true
	return false

func controls(h):
	if full: h.button("return_view",h.width-h.m-146,24,146,54,"KEMBALI")
	var y=514 if full else 24
	h.button("farther",h.width-h.m-135,y,62,59,"−",false,true)
	h.button("nearer",h.width-h.m-67,y,62,59,"+",true,true)

func preview(g,v,eye,target,fov):
	var t=smoothstep(0,1,mix_in)
	var a=lerp_angle(turn-.81-.16*sin(g.orbit*.41),yaw,t)
	var dir=v.forward().rotated(Vector3.UP,-a)
	var centre=v.pos+Vector3.UP*.68
	var dist=(7.28-zoom+g.cars[v.variant].extent-2.3)
	var offset=dir*cos(pitch)+Vector3.UP*sin(pitch)
	var focus=centre+dir.cross(Vector3.UP)*1.62*(1-t)
	var start=v.pos+dir*7.28+Vector3.UP*1.86
	return [start.linear_interpolate(centre+offset*dist,t),focus,lerp(fov,max(fov,33.0+pitch*8),t)]
