shader_type spatial;
render_mode unshaded, cull_disabled;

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
vec3 weather_haze(vec3 col,vec3 wp,vec3 eye) {
 float d=length(wp-eye);
 float extinction=smoothstep(11.,151.,d)*world_fog*world_fog*(1.-.30*smoothstep(11.,68.,wp.y));
 return mix(col,world_mist,extinction*.79);
}
uniform vec3 sun=vec3(.53,.72,.42);
uniform vec3 tint=vec3(1.);
uniform vec3 mist=vec3(.65,.75,.84);
uniform float fog=0.;
uniform float wet=0.;
uniform float snowfall=0.;
uniform sampler2D surface_tex;
varying vec3 p;
varying vec3 wn;
void vertex(){p=(WORLD_MATRIX*vec4(VERTEX,1.)).xyz;wn=normalize((WORLD_MATRIX*vec4(NORMAL,0.)).xyz);}
void fragment(){
	vec3 n=normalize(wn);
	vec2 tex=abs(n.y)>.69?p.xz:vec2(p.x+p.z,p.y);
	float grit=texture(surface_tex,tex*.108).r;
	if(UV.x>1.05 && UV.x<1.15){
		// Fine sand grain and wind ripples instead of pavement joints.
		grit=.57+.28*(texture(surface_tex,p.xz*.94).g-.5);
		grit+=.022*sin(p.z*7.7+p.x*3.8+1.5*sin(p.x*1.3));
	}
	float depth=length(p-CAMERA_MATRIX[3].xyz);
	vec3 colour=COLOR.rgb*(.79+.38*grit)*tint;
	float occlusion=.71+.29*smoothstep(3.25,7.,p.y);
	colour*=occlusion*(.87+.13*abs(dot(n,normalize(vec3(.7,.5,-.4)))));
	// UV bands distinguish facade bays, pavement and industrial sheet.
	float nearDetail=1.-smoothstep(36.,96.,depth);
	float skyFacing=clamp(dot(n,sun)*.5+.5,.0,1.);
	colour*=mix(.86,1.13,skyFacing);
	if(UV.x>=2. && UV.x<3.01){
		vec2 grid=vec2((UV.x-2.)*4.,UV.y);
		vec2 cell=fract(grid);
		vec2 edge=min(cell,1.-cell);
		float seed=fract(sin(dot(floor(grid)+floor(p.xz*.03),vec2(31.7,4.3)))*475.5);
		float pane=smoothstep(.055,.07,edge.x)*smoothstep(.17,.20,edge.y);
		float lamps=step(.66,seed)*night_amount*.78;
		vec3 reflection=mix(vec3(.11,.19,.24),vec3(.49,.68,.75),.32*seed+.46*cell.y+.16*sin(p.y*.36));
		vec3 glass=reflection*tint+lamps*mix(vec3(.95,.49,.18),vec3(.43,.74,.89),smoothstep(.78,.99,seed));
		glass*=.68+.32*smoothstep(.06,.15,edge.x)*smoothstep(.16,.33,edge.y);
		glass*=1.-.51*(1.-smoothstep(.008,.022,abs(.5-cell.x)))*nearDetail;
		colour=mix(colour,glass,pane);
		colour+=vec3(.085)*(1.-smoothstep(.005,.039,abs(cell.y-.13)));
	}else if(UV.x>=4. && UV.x<5.01 && nearDetail>.0){
		vec2 scale=p.xz*vec2(.88,1.68);
		scale.x+=.5*mod(floor(scale.y),2.);
		vec2 seam=abs(fract(scale)-.5);
		float slump=fract(sin(dot(floor(scale),vec2(51.2,77.4)))*321.);
		colour*=1.+nearDetail*(.095*(slump-.5)-.21*smoothstep(.468,.497,max(seam.x,seam.y)));
	}else if(UV.x>=6. && nearDetail>.0){
		colour*=1.+nearDetail*(.085*sin(UV.x*489.)-.21*(1.-smoothstep(.01,.14,UV.y))-.08*grit);
	}
	if(snowfall>.001){
	float ice=texture(surface_tex,p.xz*.17).g*.65+texture(surface_tex,p.xz*.036).r*.35;
	float coat=snowfall*smoothstep(.44,.92,abs(n.y))*smoothstep(.30,.66,ice+.06*sin(p.x*.19+p.z*.31));
	colour=mix(colour,vec3(.86,.91,.96)*tint*(.89+.22*ice),coat);
	}
	colour+=wet*abs(n.y)*vec3(.05,.08,.11);
	float haze=mix(smoothstep(94.,430.,depth)*.64,smoothstep(10.,147.,depth)*(.87-.25*smoothstep(10.,64.,p.y)),fog*fog);
	vec3 emission=surface_light(p);
	colour+=emission*(.27+.50*COLOR.rgb)*(.68+.32*abs(n.y));
	// Pylon apron and vertical washer gradient use the same warm light as the fittings.
	if(p.y>27. && COLOR.r>COLOR.g*1.38){
		colour+=night_amount*vec3(.74,.27,.09)*smoothstep(27.,60.,p.y)*(.44+.56*COLOR.r);
	}
	colour=mix(colour,mist,haze);
	ALBEDO=OUTPUT_IS_SRGB?colour:pow(max(colour,vec3(.001)),vec3(2.2));
}
