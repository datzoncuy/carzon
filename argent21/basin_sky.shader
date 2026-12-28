shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D panorama;
uniform sampler2D vapor;
uniform vec3 tint=vec3(1.);
uniform vec3 source=vec3(.5,.2,.75);
uniform float hour=1.;
uniform float cloud_cover=0.;
varying vec3 ray;
void vertex(){ray=VERTEX;}
void fragment(){
	vec3 dir=normalize(ray);
	vec2 plane=vec2(atan(dir.x,dir.z),dir.y);
	float cloud=texture(vapor,UV*vec2(1.,.35)+vec2(TIME*.0007,0.)).r;
	float band=smoothstep(.07,.35,dir.y)*smoothstep(.38,.72,cloud);
	vec3 sky=texture(panorama,vec2(UV.x,UV.y*.64)).rgb;
	float angle=max(dot(dir,source),0.);
	float height=smoothstep(.055,.57,dir.y);
	if(hour>2.5){
		vec2 star=plane*143.;
		float seed=fract(sin(dot(floor(star),vec2(31.13,57.83)))*4325.31);
		float sparkle=step(.977,seed)*(1.-smoothstep(.02,.22,length(fract(star)-.5)));
		sky=mix(vec3(.12,.215,.34),vec3(.019,.042,.123),height)+.09*sky*band;
		sky+=vec3(.69,.86,1.)*(sparkle*height*.72+.22*pow(angle,59.)+.81*smoothstep(.99947,.99966,angle));
	}else{
		vec3 glow=hour<.5?vec3(1.,.794,.639):vec3(1.,.49,.235);
		if(hour>.5 && hour<1.5)glow=vec3(.74,.84,.95);
		sky=mix(sky,vec3(.97,.96,.93),band*.17)*tint;
		sky=mix(glow,sky,.19+.81*height);
		sky+=vec3(1.,.81,.51)*(.53*pow(angle,21.)+.47*pow(angle,314.)+smoothstep(.9994,.9998,angle));
	}
	float horizon=exp(-max(dir.y,.0)*8.);
	sky+=horizon*(hour>2.5?vec3(.057,.043,.06):vec3(.012,.036,.076));
	sky=mix(sky,vec3(.37,.44,.54)*tint*(.6+cloud*.72),cloud_cover*.9);
	ALBEDO=OUTPUT_IS_SRGB?sky:pow(max(sky,vec3(.0)),vec3(2.2));
}
