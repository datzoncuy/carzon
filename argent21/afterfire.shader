shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
void fragment(){
 float t=UV.y;
 float feather=1.-smoothstep(.05,.98,abs(2.*UV.x-1.));
 float wave=.92+.08*sin(23.*t-24.*TIME+UV.x*7.);
 vec3 fire=mix(vec3(.14,.36,1.),vec3(1.55,.31,.023),smoothstep(0.,.26,t));
 fire+=vec3(1.,.88,.43)*feather*(1.-smoothstep(.22,.78,t));
 ALBEDO=fire;
 EMISSION=fire*.45;
 ALPHA=COLOR.a*wave*feather*(1.-smoothstep(.38,1.,t));
}
