shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment(){
	float tread = smoothstep(.07,.19,abs(fract(UV.x * 4.0)-.5));
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * (.67+.33*tread)*(1.-smoothstep(.84,1.,abs(UV.x*2.-1.)));
}
