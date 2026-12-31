shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// One linear lookup packs a continuous rounded pool, the contact shadow
// and their joint coverage. Normal depth test keeps wheels/kerbs in front.
uniform sampler2D footprint;
uniform vec3 hue;
uniform float level;
void fragment() {
	vec4 mask = texture(footprint, UV);
	vec3 tint = OUTPUT_IS_SRGB ? hue * 0.94 : hue * hue * 0.43;
	vec3 shade = OUTPUT_IS_SRGB ? vec3(0.035,0.047,0.075) : vec3(0.003,0.004,0.007);
	ALBEDO = shade * mask.g + tint * (level * mask.r);
	ALPHA = mask.a;
}
