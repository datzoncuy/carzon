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
 float extinction=smoothstep(5.,77.,d)*world_fog*world_fog;
 return mix(col,world_mist,extinction*.96);
}
uniform sampler2D base_tex;
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
varying vec3 wp;
void vertex(){
 wp=(WORLD_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.x+=.037*sin(TIME*1.4+wp.z*.69+wp.x*.27)*smoothstep(4.,8.,wp.y);
}
void fragment(){
 vec4 c=texture(base_tex,UV);
 vec3 col=c.rgb*COLOR.rgb*(.91+.19*sin(wp.x*2.17+wp.z)+.14*clamp(wp.y-5.,0.,2.));
 col=mix(col,vec3(.88,.93,.96),snowfall*smoothstep(.30,.8,c.g)*(1.-.45*UV.y));
 col*=tint;
 col+=surface_light(wp)*(.14+.33*c.rgb);
 col=weather_haze(col,wp,CAMERA_MATRIX[3].xyz);
 ALBEDO=OUTPUT_IS_SRGB?col:pow(max(col,vec3(.001)),vec3(2.2));
 ALPHA=c.a;
 ALPHA_SCISSOR=.36;
}
