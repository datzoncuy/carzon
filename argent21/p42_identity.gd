extends Reference
const POOLS={
	"JP":["Haruto Mori","Ren Sato","Akira Kondo","Sora Ishii","Yuto Arai","Riku Ono"],
	"IT":["Luca Bellini","Marco Riva","Enzo Serra","Matteo Valli","Dario Moretti","Nico Ferri"],
	"FR":["Louis Martin","Hugo Laurent","Theo Bernard","Jules Petit","Evan Moreau","Leo Dubois"],
	"DE":["Lukas Weber","Felix Braun","Leon Keller","Jonas Vogel","Milo Wolf","Noah Stein"],
	"NL":["Daan de Vries","Lars Bakker","Milan Bos","Finn Jansen","Bram Smit","Noud Visser"],
	"PL":["Jan Nowak","Adam Kowal","Oskar Lis","Kamil Mazur","Tomasz Wilk","Pawel Zajac"],
	"ID":["Raka Wijaya","Dimas Pratama","Aris Wibowo","Fajar Putra","Rafi Santoso","Bima Nugraha"]
}
static func make(grid,count,seed_value):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value+742130
	var rows=[{"id":0,"name":"Kamu","country":"ID","variant":grid[0].variant}]
	var used=["Kamu"]
	var countries=POOLS.keys()
	for i in range(1,count):
		var code=countries[rng.randi_range(0,countries.size()-1)]
		var pool=POOLS[code]
		var name=pool[rng.randi_range(0,pool.size()-1)]
		while name in used: name=pool[(pool.find(name)+1)%pool.size()]
		used.append(name)
		rows.append({"id":i,"name":name,"country":code,"variant":grid[i].variant})
	return rows
static func flag(canvas,code,r):
	# Original mathematical flag artwork; no downloaded assets or emoji.
	var w=r.size.x
	var h=r.size.y
	var p=r.position
	var colors=[]
	var vertical=false
	match code:
		"JP":
			canvas.draw_rect(r,Color.white)
			canvas.draw_circle(r.position+r.size*.5,h*.28,Color("bc002d"))
			return
		"ID": colors=[Color("ce1126"),Color.white]
		"PL": colors=[Color.white,Color("dc143c")]
		"DE": colors=[Color("141414"),Color("dd0000"),Color("ffce00")]
		"NL": colors=[Color("ae1c28"),Color.white,Color("21468b")]
		"FR":
			colors=[Color("0055a4"),Color.white,Color("ef4135")]
			vertical=true
		"IT":
			colors=[Color("009246"),Color.white,Color("ce2b37")]
			vertical=true
	for i in range(colors.size()):
		var d=Vector2(w/colors.size(),0) if vertical else Vector2(0,h/colors.size())
		var size=Vector2(d.x,h) if vertical else Vector2(w,d.y)
		canvas.draw_rect(Rect2(p+d*i,size),colors[i])
