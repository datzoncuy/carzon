extends Reference
# Both setup and driving use this projection of the current 3D racing line.
# Rebuild only when changing circuits. Distances follow the bends and grades.
const SAMPLES=256
var road
var points=PoolVector2Array()
var meters=PoolRealArray()
var bounds=Rect2()
var atlas
var preview_routes={}
const ROADS=[preload("res://road.gd"),preload("res://velora.gd"),preload("res://vale_route.tres")]

func prepare(r):
	prepare_road(r.R,r.vale)

func prepare_selected(index):
	if not preview_routes.has(index):
		prepare_road(ROADS[index],index==2)
		preview_routes[index]={"points":points,"meters":meters,"bounds":bounds}
	else:
		road=ROADS[index]
		points=preview_routes[index].points
		meters=preview_routes[index].meters
		bounds=preview_routes[index].bounds
	if atlas==null: atlas=load("res://art/routes.png")

func prepare_road(source,is_vale):
	if road==source and points.size()>0: return
	road=source
	points=PoolVector2Array()
	meters=PoolRealArray()
	var last=road.at(0)
	bounds=Rect2(Vector2(last.x,last.z),Vector2.ZERO)
	var length=0.0
	for j in range(SAMPLES+1):
		# Subdivide the longest circuit for odometry, keeping the small
		# display polyline at 256 segments on all devices.
		if j>0 and is_vale:
			for k in range(1,4):
				var mid=road.at((j-1+k*.25)*TAU/SAMPLES)
				length+=last.distance_to(mid)
				last=mid
		var p=road.at(j*TAU/SAMPLES)
		length+=last.distance_to(p)
		last=p
		meters.append(length)
		var q=Vector2(p.x,p.z)
		points.append(q)
		bounds=bounds.expand(q)

func distance_at(t):
	var slot=t*SAMPLES/TAU
	var lap=floor(slot/SAMPLES)
	slot-=lap*SAMPLES
	var index=min(SAMPLES-1,int(slot))
	return lap*meters[SAMPLES]+lerp(meters[index],meters[index+1],slot-index)

func scenery(h,index):
	if atlas==null and ResourceLoader.exists("res://art/routes.png"): atlas=load("res://art/routes.png")
	if atlas==null: return
	var w=min(199,(h.width-h.m*2-328)/3)
	for i in range(3):
		var x=h.width-h.m-(3-i)*w+i*8-16
		var y=566-w*.5
		h.surface(x-4,y-4,w+8,w*.5+8,h.FOG)
		h.draw_texture_rect_region(atlas,Rect2(x,y,w,w*.5),Rect2(i*320,index*160,320,160))

func render(h,center,size,setup):
	var r=h.g.race
	if setup: prepare_selected(h.g.cfg.options.map)
	else: prepare(r)
	var scale_map=min(size.x/bounds.size.x,size.y/bounds.size.y)
	var origin=center-(bounds.position+bounds.size*.5)*scale_map
	h.draw_set_transform(origin,0,Vector2.ONE*scale_map)
	h.draw_polyline(points,h.MILK,(2.7 if setup else 2.1)/scale_map,true)
	if (h.g.cfg.options.map==1 if setup else r.port) and h.g.free:
		var d=road.PLAN
		var flip=Vector2(1,-1)
		h.draw_arc(d.ring*flip,19,0,TAU,18,h.TEAL,1.4/scale_map,true)
		for j in range(0,d.route.size()-1,4):
			var pt=d.route[min(j+4,d.route.size()-1)]
			h.draw_line(d.route[j]*flip,pt*flip,h.TEAL,1.6/scale_map)
		h.draw_line(Vector2(429,-117),Vector2(d.AISLE,-117),h.TEAL,1.5/scale_map)
		h.draw_line(Vector2(d.AISLE,-91),Vector2(d.AISLE,-136),h.TEAL,1.5/scale_map)
		for t in road.EXITS:
			var p=road.at(t)
			var q=road.at(t,-48)
			h.draw_line(Vector2(p.x,p.z),Vector2(q.x,q.z),h.TEAL,2/scale_map)
	h.slide_by(0)
	if setup:
		var start=origin+points[0]*scale_map
		h.draw_circle(start,8,h.INK)
		h.draw_circle(start,5,h.TEAL)
	else:
		for i in range(r.count-1,-1,-1):
			var p=r.grid[i].pos
			var pos=origin+Vector2(p.x,p.z)*scale_map
			h.draw_circle(pos,7 if i==0 else 4,h.INK)
			h.draw_circle(pos,5 if i==0 else 3,h.TEAL if i==0 else h.FIRE)
