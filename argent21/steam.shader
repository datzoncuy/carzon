shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform sampler2D plume;
uniform bool night=false;
uniform float breeze=1.;
varying float veil;
varying float light;

void vertex(){
	float k=floor(UV.x*.5);
	UV.x-=2.*k;
	float age=fract(TIME*(.103+.054*COLOR.r)+k/12.+COLOR.g);
	float phase=age*8.+COLOR.b*26.+TIME*.55;
	float drift=age*age*(12.+5.*COLOR.r)*breeze;
	vec3 rise=vec3(drift,age*(18.+11.*COLOR.g),drift*.38);
	rise.xz+=vec2(sin(phase),cos(phase*1.43))*(1.8*age+.1);
	vec2 quad=(UV-.5)*vec2(1.,-1.);
	vec2 size=vec2(3.65,4.7)+age*vec2(11.,10.);
	float d=distance(CAMERA_MATRIX[3].xyz,VERTEX);
	VERTEX+=rise+mat3(CAMERA_MATRIX)*vec3(quad*size,0.);
	veil=(.46+.27*COLOR.b)*smoothstep(0.,.086,age)*(1.-smoothstep(.21,1.,age));
	veil*=1.-smoothstep(324.,530.,d);
	light=.85+.16*COLOR.r+.15*age;
}
void fragment(){
	vec4 p=texture(plume,UV);
	vec3 c=(night?vec3(.48,.55,.63):vec3(.86,.87,.89))*light;
	ALBEDO=OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
	ALPHA=veil*p.a;
}
