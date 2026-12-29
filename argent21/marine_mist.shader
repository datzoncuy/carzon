shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

// Three depth-tested curved slices. The density field is anchored to the
// world rather than the screen or car. Height and wind shear differ by layer.
uniform sampler2D field;
uniform vec3 haze;
uniform float drift;
uniform float strength;
uniform float basin;
varying vec3 sample_at;
varying float layer;
varying float altitude;
void vertex(){
 layer=UV.x;
 altitude=UV.y;
 sample_at=(WORLD_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 wind=vec2(1.,.41);
 vec2 x=sample_at.xz-wind*(drift*(2.2+.65*layer)+17.*layer);
 float h=sample_at.y;
 float a=texture(field,x*.014+vec2(.0,h*.018)).r;
 float b=texture(field,x*.031+vec2(h*.044+.016*drift,-h*.026)).r;
 float clump=smoothstep(.32,.68,.72*a+.28*b);
 float z=altitude-.20*clump-.05*b;
 float body=smoothstep(.0,.19,altitude)*(1.-smoothstep(.23,.68+.085*basin,z));
 float veil=body*(.065+.93*clump)*(.49+layer*.075);
 vec3 c=haze*(.81+.34*b+.11*altitude);
 ALBEDO=OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
 ALPHA=veil*strength;
}
