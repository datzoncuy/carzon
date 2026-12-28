shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D leaves;
uniform float wind=1.0;
varying float depth_fade;
varying float lightness;
void vertex(){
	float h=1.0-UV.y;
	VERTEX.x+=h*h*wind*(.086*sin(1.73*TIME+VERTEX.z*.15)+.038*sin(3.8*TIME+VERTEX.x));
	depth_fade=smoothstep(65.,310.,distance(VERTEX,CAMERA_MATRIX[3].xyz));
	lightness=.97+.11*sin(VERTEX.z*.24+VERTEX.x*.31);
}
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
void fragment(){
	vec4 c=texture(leaves,UV);
	vec3 tone=c.rgb*COLOR.rgb*(1.24-.55*UV.y)*lightness;
	float side=fract(UV.x*4.);
	tone*=.84+.33*side;
	tone=mix(tone,vec3(dot(tone,vec3(.3,.6,.1))),.16);
	tone*=vec3(1.09,1.03,.83);
	if(tone.r>tone.b*1.7)tone*=vec3(1.0,.82,.79);
	float distant=smoothstep(.0,.94,depth_fade);
	tone=mix(tone,vec3(.25,.337,.328),distant*.60);
	tone=mix(tone,vec3(.88,.92,.95),snowfall*smoothstep(.35,.85,c.g)*(1.-.55*UV.y));
	tone*=tint;
	ALBEDO=OUTPUT_IS_SRGB?tone:pow(max(tone,vec3(.001)),vec3(2.2));
	float taper=.034+.57*abs(side-.5);
	ALPHA=c.a*smoothstep(taper,taper+.065,UV.y);
	ALPHA_SCISSOR=.45-.14*depth_fade;
}
