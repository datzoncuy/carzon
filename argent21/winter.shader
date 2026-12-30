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
uniform bool textured=false;
uniform bool meadow=false;
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
varying vec3 wp;
varying vec3 wn;
void vertex(){
 wp=(WORLD_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize((WORLD_MATRIX*vec4(NORMAL,0.)).xyz);
}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
 vec3 col=COLOR.rgb;
 if(meadow){
  float grain=texture(base_tex,UV).r;
  float row=sin(wp.x*.68-wp.z*1.63);
  vec2 slopes=normalize(wn).xz;
  float diffuse=clamp(dot(slopes,vec2(.48,-.24)),-.17,.21);
  col*=.53+grain*.94+smoothstep(.6,.8,col.r)*row*.083+diffuse;
  col=mix(col,vec3(.39,.51,.50),.58*smoothstep(54.,446.,distance(wp,CAMERA_MATRIX[3].xyz)));
 }else if(textured) col*=texture(base_tex,UV).rgb;
 float patch=.65*noise2(wp.xz*.29)+.35*noise2(wp.xz*1.41);
 float up=smoothstep(.25,.79,abs(normalize(wn).y));
 float amount=snowfall*up*smoothstep(.29,.68,patch+.11*up);
 col=mix(col,vec3(.86,.91,.96)*(.84+.25*patch),amount);
 col*=tint;
 col+=surface_light(wp)*(.26+.47*COLOR.rgb);
 col=weather_haze(col,wp,CAMERA_MATRIX[3].xyz);
 ALBEDO=OUTPUT_IS_SRGB?col:pow(max(col,vec3(.001)),vec3(2.2));
}
