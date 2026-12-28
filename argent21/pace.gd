extends Reference
# Speed envelope in metres, not polar angle. Built only on Hard / Expert.
const N=1024
var arc=[]
var curvature=[]
var plans={}
var road
func prepare(route):
	if road==route: return
	road=route
	arc.clear()
	curvature.clear()
	plans.clear()
	var points=[]
	for i in range(N): points.append(road.at(TAU*i/N))
	for i in range(N):
		var a=points[i]-points[(i+N-1)%N]
		var b=points[(i+1)%N]-points[i]
		arc.append(b.length())
		var bend=abs(atan2(a.x*b.z-a.z*b.x,a.x*b.x+a.z*b.z))
		curvature.append(max(.0001,2.0*bend/(a.length()+b.length())))

func plan(car,port):
	var model=car.variant
	if plans.has(model): return plans[model]
	var v2=[]
	var grip=car.GRIP[model]
	var ceiling=min(car.TOP[model],42.0 if port else 29.0)
	for k in range(N):
		var c=max(curvature[k],max(curvature[(k+1)%N],curvature[(k+N-1)%N]))
		v2.append(min(ceiling*ceiling,grip*.59/c))
	# Reverse braking pass across the lap seam. Reserve grip for steering.
	for k in range(2*N-1,-1,-1):
		var i=k%N
		v2[i]=min(v2[i],v2[(i+1)%N]+.80*grip*arc[i])
	for k in range(N): v2[k]=sqrt(v2[k])
	plans[model]=v2
	return v2
