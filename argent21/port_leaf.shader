shader_type spatial;
render_mode unshaded,cull_disabled;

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
 float extinction=smoothstep(11.,151.,d)*world_fog*world_fog*(1.-.30*smoothstep(11.,68.,wp.y));
 return mix(col,world_mist,extinction*.79);
}
uniform sampler2D base_tex;
uniform sampler2D pinna;
uniform float wind=1.;
varying float fade;
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
varying vec3 wp;
void vertex(){
 wp=(WORLD_MATRIX*vec4(VERTEX,1.)).xyz;
 float gust=sin(TIME*1.38+wp.z*.51+wp.x*.17)+.44*sin(TIME*2.75+wp.x*.9);
 fade=1.;
 if(UV.x>3.5){
  float age=fract(TIME*(.132+.045*wind)+floor(UV.x*.5)*.381);
  float sway=sin(age*14.+floor(UV.x*.5));
  VERTEX+=vec3(wind*age*1.06+.49*sway,-COLOR.a*12.*age,.47*cos(age*18.));
  fade=smoothstep(.0,.13,age)*(1.-smoothstep(.8,.99,age));
 }else if(UV.x>1.5){
  float f=UV.y*UV.y*wind;
  VERTEX+=vec3(.36*gust,-.22*gust,.15*sin(TIME*1.7+wp.z))*f;
 }else{
  VERTEX+=vec3(.19*gust,.048*sin(wp.x+TIME*3.),.091*gust)*wind*smoothstep(3.6,7.,wp.y);
 }
}
void fragment(){
 vec4 c;
 if(UV.x>3.5){
  vec2 d=vec2(fract(UV.x)-.5,UV.y-.5);
  c=vec4(vec3(1.),fade*(1.-smoothstep(.12,.20,dot(d,d))));
 }else if(UV.x>1.5){
  c=texture(pinna,vec2(UV.x-2.,UV.y));
 }else{
  c=texture(base_tex,UV);
 }
 vec3 col=c.rgb*COLOR.rgb*(.91+.19*sin(wp.x*2.17+wp.z)+.14*clamp(wp.y-5.,0.,2.));
 col=mix(col,vec3(.88,.93,.96),snowfall*smoothstep(.30,.8,c.g)*(1.-.45*UV.y));
 col*=tint;
 col+=surface_light(wp)*(.14+.33*c.rgb);
 col=weather_haze(col,wp,CAMERA_MATRIX[3].xyz);
 ALBEDO=OUTPUT_IS_SRGB?col:pow(max(col,vec3(.001)),vec3(2.2));
 ALPHA=c.a;
 ALPHA_SCISSOR=UV.x>1.5?.24:.36;
}
