shader_type spatial;
render_mode unshaded, cull_disabled;
// All parts share one opaque batch. Local light strips, edge occlusion and
// reflection lines stay anchored to the building when the camera orbits.
varying vec3 pos;
varying vec3 normal_local;
varying vec3 eye;
void vertex(){
 pos=VERTEX;
 normal_local=NORMAL;
 eye=(CAMERA_MATRIX[3].xyz-WORLD_MATRIX[3].xyz)*mat3(WORLD_MATRIX);
}
float fall(float a){return 1./(1.+a*a);}
void fragment(){
 vec3 v=normalize(eye-pos);
 vec3 n=normalize(normal_local);
 if(dot(n,v)<0.) n=-n;
 float strip=fall((abs(pos.x)-3.32)*.58);
 float panels=.5+.5*cos((pos.z+3.)*1.571);
 float height=clamp(pos.y*.44,0.,1.);
 float edge=smoothstep(5.25,7.91,abs(pos.x));
 float bench=fall((pos.y-2.3)*1.3)*edge;
 vec3 c=COLOR.rgb;
 float l=.77+.16*height+.14*strip+.09*panels+.14*n.y;
 l+=.12*dot(n,normalize(vec3(-pos.x,4.,-9.-pos.z)));
 vec3 shade=vec3(.89,.98,1.08)*l+bench*vec3(.45,.34,.2);
 vec3 r=reflect(-v,n);
 float gloss=pow(clamp(abs(dot(r,normalize(vec3(.42,1.,.21)))),0.,1.),18.);
 vec3 col=c*shade+.23*gloss*smoothstep(.09,.7,c.b)*vec3(.77,.92,1.);
 if(pos.y<.035){
  float apron=1.-smoothstep(4.7,6.9,abs(pos.x));
  float ao=.29+.71*apron;
  ao*=.58+.42*smoothstep(-21.,-18.8,pos.z);
  vec2 p=pos.xz*vec2(9.,13.);
  vec3 b=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
  b+=dot(b,b.yzx+33.33);
  float grit=fract((b.x+b.y)*b.z);
  float track=fall((abs(pos.x)-.89)*6.);
  float sheen=fall((abs(pos.x+pos.y*.22)-3.32)*1.8);
  col*=ao*(.97+grit*.055-.15*track*(.48+grit));
  col+=vec3(.12,.14,.16)*sheen*(.35+.65*panels)*(1.-abs(v.y));
 }
 if(pos.y>6.95 && c.r>.95) col=vec3(1.04,1.16,1.23);
 ALBEDO=OUTPUT_IS_SRGB?col:pow(max(col,vec3(.0001)),vec3(2.2));
}
