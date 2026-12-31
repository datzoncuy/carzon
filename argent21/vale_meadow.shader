shader_type spatial;
render_mode unshaded,cull_disabled;

uniform sampler2D blades;
uniform vec3 tint=vec3(1.);
uniform float wind=1.;
uniform float snowfall=0.;
uniform float world_fog=0.;
uniform vec3 world_mist=vec3(.55,.65,.74);
uniform float extent=105.;
varying vec3 tone;

void vertex(){
	float d=distance(VERTEX,CAMERA_MATRIX[3].xyz);
	float spread=sin(TIME*1.86+VERTEX.z*.43+VERTEX.x*.14);
	float gust=.15*spread+.063*sin(TIME*3.88+VERTEX.x*.99);
	float h=1.-UV.y;
	VERTEX.xz+=vec2(1.,.34)*gust*h*wind;
	VERTEX.y-=smoothstep(.55*extent,extent,d)*h*2.85;
	vec3 straw=mix(COLOR.rgb,vec3(.86,.91,.93),snowfall*.84);
	tone=straw*(.53+h*(.72+.11*spread))*tint;
	tone=mix(tone,world_mist,smoothstep(11.,151.,d)*world_fog*.8);
}
void fragment(){
	vec4 cover=texture(blades,UV);
	ALPHA=cover.a;
	ALPHA_SCISSOR=.34;
	vec3 col=tone*cover.rgb;
	ALBEDO=OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2));
}
