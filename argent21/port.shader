shader_type spatial;
render_mode unshaded, cull_disabled;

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
uniform vec3 tint=vec3(1.);
uniform vec3 mist=vec3(.65,.75,.84);
uniform float fog=0.;
uniform float wet=0.;
uniform float snowfall=0.;
uniform sampler2D surface_tex;
varying vec3 p;
varying vec3 wn;
void vertex(){p=(WORLD_MATRIX*vec4(VERTEX,1.)).xyz;wn=normalize((WORLD_MATRIX*vec4(NORMAL,0.)).xyz);}
void fragment(){
	vec3 n=normalize(wn);
	vec2 tex=abs(n.y)>.69?p.xz:vec2(p.x+p.z,p.y);
	float grit=texture(surface_tex,tex*.108).r;
	float depth=length(p-CAMERA_MATRIX[3].xyz);
	vec3 colour=COLOR.rgb*(.79+.38*grit)*tint;
	float occlusion=.71+.29*smoothstep(3.25,7.,p.y);
	colour*=occlusion*(.87+.13*abs(dot(n,normalize(vec3(.7,.5,-.4)))));
	float ice=texture(surface_tex,p.xz*.17).g*.65+texture(surface_tex,p.xz*.036).r*.35;
	float coat=snowfall*smoothstep(.44,.92,abs(n.y))*smoothstep(.30,.66,ice+.06*sin(p.x*.19+p.z*.31));
	colour=mix(colour,vec3(.86,.91,.96)*tint*(.89+.22*ice),coat);
	colour+=wet*abs(n.y)*vec3(.05,.08,.11);
	float haze=mix(smoothstep(94.,430.,depth)*.64,smoothstep(4.,79.,depth),fog*fog);
	vec3 emission=surface_light(p);
	colour+=emission*(.27+.50*COLOR.rgb)*(.68+.32*abs(n.y));
	colour=mix(colour,mist,haze);
	ALBEDO=OUTPUT_IS_SRGB?colour:pow(max(colour,vec3(.001)),vec3(2.2));
}
