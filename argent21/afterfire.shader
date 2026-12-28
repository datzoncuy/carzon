shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
void fragment(){
 float t=UV.y;
 float feather=1.-smoothstep(.05,.98,abs(2.*UV.x-1.));
 float wave=.76+.24*sin(27.*t-62.*TIME+UV.x*9.);
 vec3 fire=mix(vec3(.14,.36,1.),vec3(1.,.26,.027),smoothstep(0.,.26,t));
 fire+=vec3(1.,.88,.43)*feather*(1.-smoothstep(.14,.68,t));
 ALBEDO=fire;
 ALPHA=COLOR.a*wave*feather*(1.-smoothstep(.24,1.,t));
}
