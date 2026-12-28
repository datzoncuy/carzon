shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float mist_amount=0.;
uniform float accent=0.;
varying float axial;

void vertex(){axial=UV.y;}
void fragment(){
	// Suppress the near-camera shaft. The pool on the road is shaded separately.
	float d=length(VERTEX);
	float fade=smoothstep(1.8,7.,d);
	float end=1.-smoothstep(.73,1.,axial);
	float rim=smoothstep(.0,.75,abs(dot(normalize(NORMAL),VIEW)));
	ALBEDO=OUTPUT_IS_SRGB?vec3(1.,.88,.57):vec3(1.,.76,.30);
	ALPHA=fade*rim*end*(.055+.13*(1.-axial))*(.72+.98*mist_amount+.32*accent);
}
