shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D base_tex;
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
void fragment(){
 vec4 c=texture(base_tex,UV);
 vec3 col=c.rgb*COLOR.rgb;
 col=mix(col,vec3(.88,.93,.96),snowfall*smoothstep(.30,.8,c.g)*(1.-.45*UV.y));
 col*=tint;
 ALBEDO=OUTPUT_IS_SRGB?col:pow(max(col,vec3(.001)),vec3(2.2));
 ALPHA=c.a;
 ALPHA_SCISSOR=.49;
}
