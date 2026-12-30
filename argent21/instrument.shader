shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 digits;
uniform float tach;
void fragment() {
	// Shared material for all lit segments. Every face has constant UVs.
	float bank=floor(UV.x+.5);
	float slot=floor(UV.y+.5);
	float mask=bank<1.?digits.x:(bank<2.?digits.y:(bank<3.?digits.z:digits.w));
	float light=bank>3.?step(slot,tach):mod(floor(mask/exp2(slot)),2.);
	vec3 c=mix(vec3(.072,.116,.164),COLOR.rgb,light);
	ALBEDO=OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
}
