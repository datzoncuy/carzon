shader_type spatial;
render_mode cull_disabled,unshaded;

uniform sampler2D world_light;
uniform float world_extent=650.;
uniform float night_amount=0.;
uniform float world_fog=0.;
uniform vec3 world_mist=vec3(.55,.65,.74);
vec3 surface_light(vec3 wp) {
 vec2 uv=wp.xz/(2.*world_extent)+.5;
 if(night_amount<.005 || uv.x<0. || uv.y<0. || uv.x>1. || uv.y>1.) return vec3(0.);
 vec4 field=texture(world_light,uv);
 float receiver=field.a*128.-32.;
 return field.rgb*night_amount*(1.-smoothstep(3.,18.,abs(wp.y-receiver)));
}
vec3 weather_haze(vec3 col,vec3 wp,vec3 eye) {
 float d=length(wp-eye);
 float extinction=smoothstep(5.,77.,d)*world_fog*world_fog;
 return mix(col,world_mist,extinction*.96);
}
uniform sampler2D leaves;
uniform float wind=1.0;
varying vec3 wp;
varying float depth_fade;
varying float lightness;
void vertex(){
	float h=1.0-UV.y;
	VERTEX.x+=h*h*wind*(.086*sin(1.73*TIME+VERTEX.z*.15)+.038*sin(3.8*TIME+VERTEX.x));
	wp=(WORLD_MATRIX*vec4(VERTEX,1.)).xyz;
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
	tone+=surface_light(wp)*(.15+.34*c.rgb);
	tone=weather_haze(tone,wp,CAMERA_MATRIX[3].xyz);
	ALBEDO=OUTPUT_IS_SRGB?tone:pow(max(tone,vec3(.001)),vec3(2.2));
	float taper=.034+.57*abs(side-.5);
	ALPHA=c.a*smoothstep(taper,taper+.065,UV.y);
	ALPHA_SCISSOR=.45-.14*depth_fade;
}
