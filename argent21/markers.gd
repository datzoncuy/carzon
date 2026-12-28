extends Spatial
const B=preload("res://batch.gd")
const R=preload("res://road.gd")
const UP=Vector3.UP
const COAL=Color("14202c")
const ICE=Color("e4f2ef")
const TEAL=Color("34edca")
var beacons=[]
var last=-1
var cloth=ShaderMaterial.new()

func quality(tier):
	cloth.set_shader_param("gust",.34+tier*.19)

func _ready():
	var posts=B.new()
	var banners=B.new()
	cloth.shader=preload("res://standard.shader")
	cloth.set_shader_param("weave",preload("res://art/cloth.png"))
	for i in range(8):
		var t=i*TAU/8
		var gate=B.new()
		for s in [-1,1]:
			var a=R.at(t,5.24*s)
			if i>0: _board(posts,t,s,i)
			var f=Vector3(sin(t),0,cos(t))
			var right=Vector3(cos(t),0,-sin(t))
			var foot=R.at(t,6.22*s,-.26)+f*2.75
			posts.box(foot+UP*2.44,Vector3(.044,2.48,.044),ICE)
			posts.box(foot+UP*.5,Vector3(.114,.5,.114),COAL)
			for j in range(10):
				var q=foot+UP*4.84+right*s*(.04+j*.147)
				var step=right*s*.147
				banners.quad(q,q+step,q+step-UP*3.11,q-UP*3.11,Color(1,1,1.0 if s==1 else 0.0),Vector2(j*.1,0),Vector2((j+1)*.1,1))
			for y in [1.78,4.82]:
				posts.box(foot+UP*y,Vector3(.08,.055,.08),COAL)
			posts.box(a+UP*.39,Vector3(.23,.39,.23),ICE)
			posts.box(a+UP*4.32,Vector3(.21,.11,.21),TEAL)
			posts.box(a+UP*2.24,Vector3(0.108,2.24,0.106),COAL)
			for h in [0.72,1.48,2.24,3.0,3.76]:
				var p=a+UP*h+f*0.2
				var q=p+right*0.52*s
				gate.quad(p,q+UP*0.18,q+UP*0.70,p+UP*0.52,Color.white)
			if i==0:
				posts.box(a+UP*4.99,Vector3(0.119,0.58,0.119),COAL)
		beacons.append(gate.emit(self,B.flat()))
		var x=R.at(t,-5.24,4.52)
		var y=R.at(t,5.24,4.52)
		if i==0:
			posts.quad(x,y,y+UP,x+UP,COAL)
			posts.quad(x,y,y-Vector3.BACK*0.45,x-Vector3.BACK*0.45,COAL)
			for j in range(34):
				var a=x.linear_interpolate(y,j/34.0)+Vector3.BACK*0.03
				var b=x.linear_interpolate(y,(j+1)/34.0)+Vector3.BACK*0.03
				var c=ICE if j%2==0 else TEAL
				posts.quad(a,b,b+UP*0.12,a+UP*0.12,c)
				for k in range(2):
					var p=R.at(t,-5.1+0.30*j,0.039)+Vector3.BACK*k*0.3
					var q=R.at(t,-4.8+0.30*j,0.039)+Vector3.BACK*k*0.3
					posts.quad(p,q,q+Vector3.BACK*0.3,p+Vector3.BACK*0.3,ICE if (j+k)%2==0 else COAL)
			for j in range(6):
				var p=x.linear_interpolate(y,0.5)+UP*0.63+Vector3.RIGHT*(j-2.5)*0.72+Vector3.BACK*0.03
				_letter(posts,p,"CARZON"[j])
		else:
			for j in range(20):
				var a=R.at(t,-4.95+j*0.5,0.032)
				posts.quad(a,a+Vector3.RIGHT.rotated(UP,t)*0.28,a+Vector3.RIGHT.rotated(UP,t)*0.28+Vector3.BACK.rotated(UP,t)*0.17,a+Vector3.BACK.rotated(UP,t)*0.17,ICE)
	posts.emit(self,B.flat())
	banners.emit(self,cloth)
	select(1)

func _letter(g,p,c):
	var patterns={"C":[15,16,16,16,16,16,15],"A":[14,17,17,31,17,17,17],"R":[30,17,17,30,20,18,17],"Z":[31,1,2,4,8,16,31],"O":[14,17,17,17,17,17,14],"N":[17,25,25,21,19,19,17]}
	for row in range(7):
		for col in range(5):
			if patterns[c][row] & (16>>col):
				var q=p+Vector3((col-2)*0.093+(3-row)*0.019,(3-row)*0.088,0)
				g.quad(q,q+Vector3.RIGHT*0.094,q+Vector3(0.115,0.089,0),q+Vector3(0.019,0.089,0),ICE)

func select(i):
	if i==last: return
	last=i
	for j in range(8):
		beacons[j].material_override=null
		beacons[j].mesh.surface_get_material(0).albedo_color=TEAL if j==i%8 else Color("e97c42")
# Paired timing boards sit on the existing gate, outside the playable lane.
func _board(mesh,t,s,index):
	var right=Vector3(cos(t),0,-sin(t))
	var facing=Vector3(sin(t),0,cos(t))
	var pos=R.at(t,s*5.76,3.85)+facing*.35
	var p=pos-right*.52-UP*.66
	mesh.quad(p,p+right*1.04,p+right*1.04+UP*1.32,p+UP*1.32,COAL)
	p+=facing*.018
	mesh.quad(p,p+right*1.04,p+right*1.04+UP*.082,p+UP*.082,TEAL)
	var mask=[0,6,91,79,102,109,125,7][index]
	for i in range(7):
		if not (mask & (1<<i)): continue
		var center=pos+facing*.032+right*[0,.22,.22,0,-.22,-.22,0][i]+UP*[.444,.22,-.22,-.444,-.22,.22,0][i]
		var dx=right*(.224 if i in [0,3,6] else .043)
		var dy=UP*(.041 if i in [0,3,6] else .213)
		mesh.quad(center-dx-dy,center+dx-dy,center+dx+dy,center-dx+dy,ICE)
