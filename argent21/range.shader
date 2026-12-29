shader_type spatial;
render_mode cull_disabled, unshaded;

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
uniform sampler2D stone;
varying vec3 ground;
void vertex(){
	ground=VERTEX;
}
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
void fragment(){
	float fine=texture(stone,UV*1.9).g;
	float broad=texture(stone,UV*0.31).r;
	float crag=fine*0.62+broad*0.38+0.09*sin(ground.z*.37+ground.y*.42+fine*8.0);
	float snow=smoothstep(32.0,43.0,ground.y+13.0*(crag-0.45)+sin(ground.x*0.13)*2.2);
	vec3 base=mix(vec3(0.074,0.168,0.118),vec3(0.26,0.287,0.226),smoothstep(1.0,24.0,ground.y+12.0*crag));
	vec3 surface=mix(base*(0.16+1.86*crag),vec3(0.76,0.825,0.875)+0.21*crag,snow);
	surface*=0.78+0.32*COLOR.r;
	float depth=smoothstep(68.0,420.0,distance(ground,CAMERA_MATRIX[3].xyz));
	vec3 col=mix(surface,vec3(0.653,0.77,0.815),0.028+depth*0.20);
	col=mix(col,vec3(.85,.90,.94),snowfall*.73);
	col*=tint;
	col=weather_haze(col,ground,CAMERA_MATRIX[3].xyz);
	ALBEDO=OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2));
}
