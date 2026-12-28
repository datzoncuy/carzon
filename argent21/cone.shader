shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float power=1.0;
uniform float mist=0.0;
void fragment(){
	float d=length(VERTEX);
	float rim=pow(abs(dot(normalize(NORMAL),VIEW)),1.4);
	float fade=smoothstep(1.7,5.,d)*(1.-smoothstep(39.,89.,d));
	float scatter=(1.-smoothstep(.0,.96,UV.y))*(.038+.105*mist);
	ALBEDO=COLOR.rgb;
	ALPHA=power*rim*scatter*fade;
}
