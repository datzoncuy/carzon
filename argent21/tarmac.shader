shader_type spatial;
render_mode cull_disabled, diffuse_lambert;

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
vec3 weather_haze(vec3 col,vec3 wp,float d) {
 if(world_fog==0.) return col;
 float extinction=smoothstep(11.,151.,d)*world_fog*world_fog*(1.-.30*smoothstep(11.,68.,wp.y));
 return mix(col,world_mist,extinction*.79);
}
uniform sampler2D tar;
uniform sampler2D relief;
uniform sampler2D grit;
uniform sampler2D occluders;
uniform bool lit=false;
uniform bool low_beams=false;
uniform bool city=false;
uniform bool vale=false;
uniform float wet=0.;
uniform float snowfall=0.;
uniform float grade=2.0;
uniform vec3 tint=vec3(1.);
uniform float hour=1.;
uniform vec4 car_a=vec4(0.);
uniform vec4 car_b=vec4(0.);
uniform vec3 focus_point=vec3(0.);
varying vec3 p;
// Localized, road-space photometric approximation. Two overlapping lobes.
float headlights(vec2 at,vec4 car){
	vec2 rel=at-car.xy;
	float depth=dot(rel,car.zw);
	if(depth<1.4||depth>29.) return 0.;
	float side=abs(dot(rel,vec2(-car.w,car.z)));
	float center=.62+.047*depth;
	float across=abs(side-center);
	float outer=1.29+.18*depth;
	if(across>=outer) return 0.; // smoothstep is exactly one outside the lobe
	float mask=(1.-smoothstep(.49+.061*depth,outer,across));
	return mask*smoothstep(1.4,3.4,depth)*(1.-smoothstep(8.,29.,depth))*(.62+.38*(1.-smoothstep(0.,1.5,across)));
}
float snow_hash(vec2 cell){return fract(sin(dot(cell,vec2(127.1,311.7)))*43758.5453);}
float snow_noise(vec2 coord){
 vec2 i=floor(coord),f=fract(coord);f=f*f*(3.-2.*f);
 return mix(mix(snow_hash(i),snow_hash(i+vec2(1,0)),f.x),mix(snow_hash(i+vec2(0,1)),snow_hash(i+vec2(1,1)),f.x),f.y);
}
void vertex(){p=VERTEX;}
void fragment(){
 float x=abs(UV.x)*5.22;
 vec2 tile=vec2(UV.x*.78+UV.y*.065,UV.y*.86);
 vec3 a=texture(tar,tile).rgb;
 float d=distance(p,CAMERA_MATRIX[3].xyz);
 float spread=clamp(0.009+d*d*0.000051,0.009,0.34);
 float lane=1.0-smoothstep(0.079-spread,0.079+spread,abs(x-4.70));
 float stripe=(1.0-smoothstep(0.054-spread,0.054+spread,abs(x-0.109)))*(1.0-smoothstep(35.0,130.0,d));
 float wear=texture(grit,UV*vec2(2.0,1.95)).g;
 float shoulder=smoothstep(4.83,5.23,x+(wear-0.4)*0.34);
 vec3 col=(a*vec3(.79,.80,.82)+vec3(.022,.028,.037));
 float grooves=abs(abs(x-2.34)-0.86);
 col*=0.83+0.17*smoothstep(0.0,0.49,grooves);
 if(grade>2.5){
  float patch=texture(tar,p.xz*.033).r;
  col*=0.86+0.39*patch+0.18*(wear-0.3);
 }
 col=mix(col,vec3(.42,.35,.25)*(wear+.57),shoulder);
 col=mix(col,vec3(.99,.74,.29),stripe*(.75+.25*a.g));
 col=mix(col,vec3(.96,.96,.9),lane*(.79+.21*a.g));
 // Broad leaf and gallery shade on the ribbon, also on GLES2 without shadow maps.
 float across=mix(-x,x,COLOR.r);
 float station=UV.y;
 // City coverage replaces both the canopy and gallery masks. Branch on
 // the map uniform before fetching the mask or evaluating either pattern.
 float shade=0.;
 if(city){
  float angle=atan(-p.z,p.x);
  float under=smoothstep(-1.99,-1.90,angle)*(1.-smoothstep(-1.46,-1.38,angle));
  shade=under*(.52+.12*sin(station*2.3));
 }else{
  float canopy=0.;
  if(grade>.5){
   vec2 tc=vec2(.251+.247*fract(station*.86+across*.049),clamp(.61+across*.071,.12,.98));
   canopy=texture(occluders,tc).a*smoothstep(-2.8,4.2,across+2.7*sin(station*.83));
  }
  if(vale){
   shade=canopy*(.12+.34*COLOR.g);
  }else{
   float under=smoothstep(32.52,32.93,station)*(1.-smoothstep(37.24,37.62,station));
   float ribs=1.-smoothstep(.045,.095+spread,abs(fract(station*2.245+across*.034)-.5));
   shade=max(canopy*.32,under*(.34+.29*ribs));
  }
 }
 shade+=.19*smoothstep(3.86,5.21,x);
 col*=mix(vec3(1.08,1.03,.95),vec3(.38,.49,.65),shade);
 col=mix(col,vec3(.56,.67,.72),smoothstep(50.0,240.0,d)*.58);
 col*=tint;
 if(snowfall>.001){
 // World-stable irregular accumulation, tire wear breaks rather than repeats a stripe.
 // Use two world-oriented source textures instead of unstable long sin hash bands;
 // the macro patch is independent of tangent/UV orientation along the road.
 vec2 world_tile=vec2(p.x*.73-p.z*.43,p.x*.43+p.z*.73);
 float drift=texture(grit,world_tile*.046+vec2(.14,.76)).g;
 float flakes=texture(tar,p.xz*.115+vec2(.31,.67)).r;
 float outline=texture(grit,p.zx*.32).r;
 float broad=.50*drift+.31*flakes+.19*outline;
 float patches=smoothstep(.33,.61,broad+.17*shoulder);
 float rut=(1.-smoothstep(.18,.58,grooves+.43*(drift-.5)))*smoothstep(.48,.72,flakes);
 float coverage=snowfall*clamp(patches*(.89-.22*rut)+shoulder*.24,0.,.93);
 col=mix(col,mix(vec3(.59,.66,.72),vec3(.89,.94,.98),smoothstep(.22,.68,coverage))*tint,coverage);
 }
 col=mix(col,col*.54+vec3(.23,.31,.4)*tint*smoothstep(2.,22.,d)*(.46+wear),wet);
 // Actual fixture-centered, ground-directed light field, not transverse stripes.
 vec3 illumination=surface_light(p);
 col+=illumination*(vec3(.27,.25,.21)+a*.62+lane*.26+stripe*.20);
 if(low_beams){
  float lit_area=(hour>1.5&&!city&&!vale)?1.-smoothstep(1.,6.4,distance(p,focus_point)):0.;
  float lights=max(headlights(p.xz,car_a),headlights(p.xz,car_b));
  vec3 snow=vec3(.84,.94,1.);
  col+=snow*lights*(a*.86+.18+lane*.37+stripe*.20)*(hour>2.5?1.:.46);
  col+=vec3(1.,.77,.39)*lit_area*(.37+.73*a);
  col+=.14*lane*vec3(.77,.89,1.)+.15*stripe*vec3(1.,.72,.3);
 }
 col=weather_haze(col,p,d);
 if(lit){
  NORMAL=(INV_CAMERA_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz;
  if(grade>2.5){
   vec2 slopes=texture(relief,tile).rg-.5;
   NORMAL=normalize((INV_CAMERA_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz+(INV_CAMERA_MATRIX*vec4(slopes.x,0.0,slopes.y,0.0)).xyz*(grade>3.5?.87:.58));
  }
  // Keep both lighting paths in the colour space requested by the viewport.
  vec3 pavement=OUTPUT_IS_SRGB ? col : pow(max(col,vec3(.0)),vec3(2.2));
  ALBEDO=pavement*.71;
  EMISSION=pavement*.435;
  ROUGHNESS=(1.-.71*wet)*clamp(.76+.24*wear-.15*lane,0.54,.98);
  SPECULAR=0.23;
 }else{
  ALBEDO=vec3(0.0);
  EMISSION=OUTPUT_IS_SRGB?col:pow(col,vec3(2.2));
 }
}
