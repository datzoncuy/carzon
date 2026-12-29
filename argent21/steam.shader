shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
uniform sampler2D plume;
uniform bool night=false;
uniform float breeze=1.;
varying float veil;
void vertex(){
 float k=floor(UV.x*.5);
 float age=fract(TIME*.12+k/12.+floor(VERTEX.z*.002)*.11);
 UV.x-=2.*k;
 float phase=age*9.+k;
 vec3 c=VERTEX+vec3(.8*sin(phase)+age*age*17.*breeze,age*26.,age*4.);
 vec2 quad=(UV-.5)*vec2(1.,-1.);
 c+=mat3(CAMERA_MATRIX)*vec3(quad*(4.3+11.*age),0.);
 VERTEX=c;
 veil=.65*smoothstep(.0,.1,age)*(1.-smoothstep(.26,1.,age));
}
void fragment(){
 vec4 p=texture(plume,UV);
 ALBEDO=night?vec3(.34,.39,.48):vec3(.76,.78,.8);
 ALPHA=veil*p.a;
}
