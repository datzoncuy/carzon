shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D panorama;
uniform sampler2D vapor;
varying vec3 ray;
void vertex(){ ray=VERTEX; }
void fragment(){
	vec3 dir=normalize(ray);
	vec3 sky=texture(panorama,vec2(UV.x,UV.y*.64)).rgb;
	float cloud=texture(vapor,UV*vec2(1.,.35)+vec2(TIME*.0009,0.)).r;
	float band=smoothstep(.10,.33,dir.y)*smoothstep(.39,.74,cloud);
	sky=mix(sky,vec3(.97,.96,.93),band*.13);
	sky=mix(sky,vec3(.72,.81,.9),.65*(1.-smoothstep(.04,.3,dir.y)));
	ALBEDO=OUTPUT_IS_SRGB?sky:pow(sky,vec3(2.2));
}
