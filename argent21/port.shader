shader_type spatial;
render_mode unshaded, cull_disabled;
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
	float coat=snowfall*smoothstep(.38,.86,abs(n.y))*smoothstep(.15,.56,ice);
	colour=mix(colour,vec3(.86,.91,.96)*tint*(.89+.22*ice),coat);
	colour+=wet*abs(n.y)*vec3(.05,.08,.11);
	float haze=mix(smoothstep(94.,430.,depth)*.74,smoothstep(4.,79.,depth),fog);
	colour=mix(colour,mist,haze);
	ALBEDO=OUTPUT_IS_SRGB?colour:pow(max(colour,vec3(.001)),vec3(2.2));
}
