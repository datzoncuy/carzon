shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform bool night=false;
varying float pulse;

void vertex(){
	float d=distance(CAMERA_MATRIX[3].xyz,VERTEX);
	float phase=dot(VERTEX.xz,vec2(.116,.085));
	pulse=.78+.22*smoothstep(-.25,.91,sin(TIME*3.36+phase));
	// Preserve the angular size of the core in distant views.
	float size=6.3+min(10.,d*.036);
	VERTEX+=mat3(CAMERA_MATRIX)*vec3((UV-.5)*size,.46);
}
void fragment(){
	float r=length(UV-.5)*2.;
	float core=1.-smoothstep(.08,.157,r);
	float halo=pow(max(0.,1.-r),3.);
	vec3 hue=vec3(1.,.035+.21*core,.01+.11*core);
	ALBEDO=OUTPUT_IS_SRGB?hue:pow(hue,vec3(2.2));
	ALPHA=min(1.,core+.92*halo*pulse*(night?1.:.54));
}
