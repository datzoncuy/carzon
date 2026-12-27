shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D weave;
uniform float gust=1.0;
varying float fold;
void vertex(){
 float k=UV.x;
 float phase=k*8.4-3.15*TIME+UV.y*2.2+VERTEX.x*.13;
 fold=sin(phase);
 VERTEX+=k*gust*vec3(.085*cos(phase),.052*fold-.08,.17*fold+.06*sin(phase*1.6));
}
void fragment(){
 vec3 c=texture(weave,vec2(COLOR.b<.5?1.0-UV.x:UV.x,UV.y)).rgb*(.89+.11*fold);
 ALBEDO=OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
}
