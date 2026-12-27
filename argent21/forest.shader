shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D leaves;
uniform float wind=1.0;
varying float depth_fade;
void vertex(){
 float h=1.0-UV.y;
 VERTEX.x+=h*h*wind*(.082*sin(1.73*TIME+VERTEX.z*.15)+.04*sin(3.8*TIME+VERTEX.x));
 depth_fade=smoothstep(52.0,275.0,distance(VERTEX,CAMERA_MATRIX[3].xyz));
}
void fragment(){
 vec4 c=texture(leaves,UV);
 vec3 tone=c.rgb*COLOR.rgb*(1.19-.42*UV.y);
 tone=mix(tone,vec3(dot(tone,vec3(.3,.6,.1))),.24);
 if(tone.r>tone.b*1.7)tone*=vec3(.89,.76,.92);
 tone=mix(tone,vec3(.52,.66,.73),depth_fade*.63);
 ALBEDO=OUTPUT_IS_SRGB?tone:pow(tone,vec3(2.2));
 ALPHA=c.a;
 ALPHA_SCISSOR=.43-.17*depth_fade;
}
