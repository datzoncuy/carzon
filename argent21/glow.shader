shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec3 hue;
uniform float level;
uniform float length_z;
varying vec2 footprint;
void vertex(){footprint=VERTEX.xz;}
void fragment(){
	// Two luminous rails, a weaker front and rear valance and a soft penumbra.
	// The rail mesh uses the same material. Keep ordinary depth testing active.
	vec2 p=abs(footprint);
	vec2 d=p-vec2(.89,length_z);
	float side=abs(d.x)+max(d.y+.80,0.)*.78;
	float end=abs(d.y)+max(d.x,0.);
	float edge=min(side,end);
	float wash=(1.-smoothstep(.0,1.07,edge))*.36+exp(-edge*5.)*.62;
	vec3 c=hue*(UV.x>.5 ? 1.5 : wash);
	ALBEDO=OUTPUT_IS_SRGB ? c : c*c;
	ALPHA=level;
}
