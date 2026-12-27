shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
uniform sampler2D tar;
uniform sampler2D relief;
uniform sampler2D grit;
uniform bool lit=false;
uniform float grade=2.0;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 float x=abs(UV.x)*5.22;
 vec2 tile=UV*vec2(0.78,0.86);
 vec3 a=texture(tar,tile).rgb;
 float d=distance(p,CAMERA_MATRIX[3].xyz);
 float spread=clamp(0.009+d*d*0.000051,0.009,0.34);
 float lane=1.0-smoothstep(0.079-spread,0.079+spread,abs(x-4.70));
 float stripe=(1.0-smoothstep(0.054-spread,0.054+spread,abs(x-0.109)))*(1.0-smoothstep(35.0,130.0,d));
 float wear=texture(grit,UV*vec2(2.0,1.95)).g;
 float shoulder=smoothstep(4.83,5.23,x+(wear-0.4)*0.34);
 vec3 col=(a*vec3(.69,.76,.86)+vec3(.022,.028,.037));
 float grooves=abs(abs(x-2.34)-0.86);
 col*=0.88+0.14*smoothstep(0.0,0.49,grooves);
 if(grade>2.5){
  float patch=texture(tar,vec2(tile.y*.46,tile.x*.70)).r;
  col*=0.86+0.39*patch+0.18*(wear-0.3);
 }
 col=mix(col,vec3(.42,.35,.25)*(wear+.57),shoulder);
 col=mix(col,vec3(.99,.74,.29),stripe*(.75+.25*a.g));
 col=mix(col,vec3(.96,.96,.9),lane*(.79+.21*a.g));
 col=mix(col,vec3(.56,.67,.72),smoothstep(50.0,240.0,d)*.58);
 if(lit){
  NORMAL=(INV_CAMERA_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz;
  if(grade>2.5){
   vec2 slopes=texture(relief,tile).rg-.5;
   NORMAL=normalize((INV_CAMERA_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz+(INV_CAMERA_MATRIX*vec4(slopes.x,0.0,slopes.y,0.0)).xyz*(grade>3.5?.87:.58));
  }
  // Keep both lighting paths in the colour space requested by the viewport.
  vec3 pavement=OUTPUT_IS_SRGB ? col : pow(max(col,vec3(.0)),vec3(2.2));
  ALBEDO=pavement*.62;
  EMISSION=pavement*.50;
  ROUGHNESS=clamp(.76+.24*wear-.15*lane,0.54,.98);
  SPECULAR=0.23;
 }else{
  ALBEDO=vec3(0.0);
  EMISSION=OUTPUT_IS_SRGB?col:pow(col,vec3(2.2));
 }
}
