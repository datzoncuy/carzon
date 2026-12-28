shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 tint=vec3(1.);
uniform vec3 mist=vec3(.65,.75,.84);
uniform float fog=0.;
uniform float wet=0.;
uniform sampler2D surface_tex;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	vec3 n=normalize((CAMERA_MATRIX*vec4(NORMAL,0.)).xyz);
	vec2 tex=abs(n.y)>.69?p.xz:vec2(p.x+p.z,p.y);
	float grit=texture(surface_tex,tex*.108).r;
	float depth=length(p-CAMERA_MATRIX[3].xyz);
	vec3 colour=COLOR.rgb*(.79+.38*grit)*tint;
	float occlusion=.71+.29*smoothstep(3.25,7.,p.y);
	colour*=occlusion*(.87+.13*abs(dot(n,normalize(vec3(.7,.5,-.4)))));
	colour+=wet*abs(n.y)*vec3(.05,.08,.11);
	float haze=mix(smoothstep(94.,430.,depth)*.74,smoothstep(4.,79.,depth),fog);
	colour=mix(colour,mist,haze);
	ALBEDO=OUTPUT_IS_SRGB?colour:pow(max(colour,vec3(.001)),vec3(2.2));
}
