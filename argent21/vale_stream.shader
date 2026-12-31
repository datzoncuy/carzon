shader_type spatial;
render_mode cull_disabled,unshaded;

// Local river UVs keep flow coherent around bends and across the two falls.
// Red = surf, green = shallows, blue = illumination from the open sky.
uniform sampler2D ripples;
uniform vec3 tint=vec3(1.);
uniform float world_fog=0.;
uniform vec3 world_mist=vec3(.55,.65,.74);
varying float haze;
void vertex(){
	haze=smoothstep(12.,162.,distance(VERTEX,CAMERA_MATRIX[3].xyz));
	VERTEX.y+=.033*sin(TIME*1.2+VERTEX.x*.83+VERTEX.z*.2);
}
void fragment(){
	vec2 p=UV;
	float a=texture(ripples,p*vec2(.17,.059)+vec2(.0,.075)*TIME).r;
	float b=texture(ripples,p.yx*vec2(.14,.31)+vec2(.14,.0)*TIME).r;
	float streak=texture(ripples,p*vec2(.47,.10)+vec2(.0,.39)*TIME).r;
	float foam=smoothstep(.46,.99,COLOR.r*.42+.71*streak+.14*a-.09*b);
	float sparkle=smoothstep(.67,.9,.5*(a+b));
	vec3 col=mix(vec3(.055,.275,.305),vec3(.34,.6,.48),COLOR.g);
	col=mix(col,vec3(.66,.84,.85),.37*a+.08*b+.22*sparkle)*COLOR.b;
	col=mix(col,vec3(.82,.94,.93),foam*.90);
	col=mix(col*tint,world_mist,haze*world_fog*.82);
	ALBEDO=OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2));
}
