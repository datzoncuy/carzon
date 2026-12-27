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
uniform vec3 tint=vec3(1.);
void fragment(){
 vec3 c=texture(weave,vec2(COLOR.b<.5?1.0-UV.x:UV.x,UV.y)).rgb*(.91+.09*fold-.085*cos(UV.x*23.-TIME*4.)*UV.x);
 c=mix(c,vec3(.95,.7,.31),1.-smoothstep(.005,.018,abs(UV.y-.039)));
 c*=tint;
	ALBEDO=OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
}
