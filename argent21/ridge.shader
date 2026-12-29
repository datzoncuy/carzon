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
uniform sampler2D crag;
varying vec3 pos;
void vertex(){pos=VERTEX;}
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
void fragment(){
	vec2 p=vec2(UV.x,UV.y+pos.y*.033);
	float a=texture(crag,p*1.2).r;
	float b=texture(crag,p*vec2(.44,1.37)).g;
	float seams=texture(crag,p*vec2(2.3,.83)).r;
	float broken=1.4*(a-.5)+1.2*(b-.5)+.73*(seams-.5);
	float strata=.05*sin(pos.y*.76+3.*b+pos.x*.11);
	float light=.19+1.02*COLOR.r;
	float snow=smoothstep(64.,70.,pos.y+51.*broken+9.*COLOR.g+7.*sin(pos.x*.064)+strata*92.)*(.4+.6*smoothstep(.2,.91,COLOR.g+.41*broken));
	vec3 granite=vec3(.25,.27,.32)*(.87+broken+strata)+vec3(.11,.078,.047)*COLOR.r;
	vec3 ice=mix(vec3(.46,.59,.73),vec3(.98,.98,.96),smoothstep(.19,.84,COLOR.r));
	vec3 trees=vec3(.076,.16,.154)*(.71+.83*seams+.56*broken);
	granite=mix(trees,granite,smoothstep(18.,48.,pos.y+broken*32.));
	vec3 col=mix(granite*light,ice*(.91+.21*broken),snow);
	float haze=.27+.23*(1.-smoothstep(9.,82.,pos.y));
	col=mix(col,vec3(.64,.75,.83),haze);
	col=mix(col,vec3(.85,.90,.94),snowfall*.73);
	col*=tint;
	col=weather_haze(col,pos,CAMERA_MATRIX[3].xyz);
	ALBEDO=OUTPUT_IS_SRGB?col:pow(max(col,vec3(0.)),vec3(2.2));
}
