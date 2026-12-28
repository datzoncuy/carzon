extends Reference
const NAMES=["CERAH","MENDUNG","HUJAN RINGAN","HUJAN DERAS","KABUT","SALJU"]
const MODES=["TETAP","ACAK","DINAMIS"]
# cloud, water, fog, snow, grip
const DATA=[[0,0,0,0,1],[.65,0,.12,0,1],[.72,.4,.22,0,.90],[1,1,.48,0,.78],[.72,.12,1,0,.95],[.83,0,.57,1,.64]]
const NEXT=[1,2,3,4,5,0]
var values=[0.0,0.0,0.0,0.0,1.0]
var mode=0
var index=0
var tick=0
var events=[]
func begin(which,kind,number):
	mode=kind
	index=which if kind!=1 else int(abs(number))%6
	tick=0
	events=[[0,NAMES[index]]]
	blend(0)
func blend(factor):
	for i in range(5): values[i]=lerp(float(DATA[index][i]),float(DATA[NEXT[index]][i]),factor)
func advance():
	if mode!=2: return
	tick+=1
	if tick%900==0:
		index=NEXT[index]
		if events.size()<128: events.append([tick,NAMES[index]])
	blend(smoothstep(240,900,tick%900))
