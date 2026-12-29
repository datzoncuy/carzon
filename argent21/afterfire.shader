shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
void fragment(){
 float t=UV.y;
 float wave=sin(20.*t-21.*TIME+UV.x*6.);
 float edge=abs(2.*UV.x-1.+.12*t*wave);
 float core=(1.-smoothstep(.02,.63,edge))*(1.-smoothstep(.23,.78,t));
 vec3 amber=mix(vec3(1.,.56,.024),vec3(1.,.13,.005),smoothstep(.2,.9,t+edge*.38));
 vec3 fire=mix(vec3(.10,.39,1.),amber,smoothstep(.025,.17,t));
 fire=mix(fire,vec3(1.,.99,.71),core);
 ALBEDO=fire;
 EMISSION=fire*.18;
 ALPHA=COLOR.a*(1.-smoothstep(.24,.97,edge))*(1.-smoothstep(.56+.04*wave,1.,t));
}
