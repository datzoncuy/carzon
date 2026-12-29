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
uniform sampler2D ripples;
uniform sampler2D viewmap;
uniform float detail = 1.0;
uniform bool rich = false;
uniform bool city = false;
uniform vec3 tint=vec3(1.);
uniform float hour=1.;
uniform vec3 lantern=vec3(0.);
varying vec3 point;

void vertex() {
	point = VERTEX;
	VERTEX.y += 0.07*sin(VERTEX.x*0.54+TIME) + 0.04*sin(VERTEX.z*0.8-TIME*1.4);
}

void fragment() {
	vec2 p = point.xz * 0.028;
	float a=texture(ripples,p+vec2(TIME*0.011,TIME*0.023)).r - 0.5;
	float b=texture(ripples,p.yx*1.72-vec2(TIME*0.014,TIME*0.038)).r - 0.5;
	if (rich) {
		a += 0.37*(texture(ripples,p*4.3+TIME*0.042).r-0.5);
		b += 0.42*(texture(ripples,p.yx*5.2-TIME*0.021).r-0.5);
	}
	vec3 ray=normalize(point-CAMERA_MATRIX[3].xyz);
	vec3 n=normalize(vec3(a*0.19,1.0,b*0.25));
	vec3 r=reflect(ray,n);
	float v=atan(r.x,-r.z)*0.15915494+0.5;
	vec3 sky=texture(viewmap,vec2(v,clamp(0.5-asin(clamp(r.y,-1.0,1.0))*0.31831,0.04,0.63))).rgb;
	float fresnel=pow(clamp(1.0+ray.y,0.0,1.0),4.0);
	float glint=pow(max(0.0,dot(r,normalize(vec3(-0.25,0.34,-1.0)))),210.0);
	vec3 col=mix(vec3(0.012,0.30,0.34),vec3(0.046,0.214,0.29),fresnel);
	col=mix(col,sky,0.18+fresnel*0.65*detail)+a*0.06+b*0.05+glint*vec3(1.0,0.88,0.59);
	col+=smoothstep(0.40,0.67,a+b)*0.32*detail;
	float t=atan(-point.z,point.x);
	float shore=114.0+14.0*cos(2.0*t)+6.0*sin(3.0*t)-3.0*sin(6.0*t);
	float surf=length(point.xz)-shore-8.0-(14.0+7.0*sin(2.0*t+1.2)+2.2*sin(4.0*t-1.6))*0.322;
	if(city){
		// Port Velora's actual shore is not the small Lake Argent ring.
		float tt=mod(t+6.283185307,6.283185307);
		float harbour_radius=422.0+53.0*cos(2.0*t)+34.0*sin(4.0*t)-23.0*cos(6.0*t)+11.0*sin(9.0*t)+32.0*exp(-((tt-1.58)*11.0)*((tt-1.58)*11.0));
		float outer=14.0+66.0*smoothstep(.48,.70,tt)*(1.0-smoothstep(5.11,5.30,tt));
		float inner=-124.0-15.0*sin(tt*.5)*sin(tt*.5);
		float lateral=length(point.xz)-harbour_radius;
		// Distance from nearest edge; no shoreline beneath the bridge.
		surf=min(abs(lateral-inner),abs(lateral-outer));
		if(tt>=2.94&&tt<4.17)surf=1000.0;
		// The bridge beach runs across the quay, perpendicular to the circuit.
		if(tt>4.02 && tt<4.18){
			vec2 normal=vec2(cos(4.1724746),-sin(4.1724746));
			float across=abs(dot(point.xz,normal)-344.1);
			float w=dot(point.xz,normal.yx*vec2(1.,-1.));
			float edge=13.5+1.41*sin((across-10.)*.348);
			if(across>10. && across<72.5 && w<0.){
				surf=abs(w+edge);
				float wash=abs(w+edge+1.+1.03*sin(TIME*1.43+across*.45)+a);
				col+=vec3(.77,.81,.87)*(1.-smoothstep(.08,1.5,wash));
			}
		}
	}
	float shallow=1.0-smoothstep(1.0,34.0,max(0.0,surf));
	col=mix(col,vec3(.13,.54,.49)+.23*a,.48*shallow);
	if(rich){
		float chop=texture(ripples,vec2(p.x*3.2+TIME*.025,p.y*12.2-TIME*.068)).r;
		col+=smoothstep(.55,.91,chop)*.092;
		float foam=abs(surf-3.6+sin(p.x*8.3+TIME*1.26)*.67+1.8*a+chop);
		col+=vec3(.33,.43,.39)*(1.-smoothstep(.04,.58,foam))*chop;
		float sparkle=pow(max(0.0,dot(r,normalize(vec3(.67,.39,-.61)))),110.0);
		col+=vec3(.89,.78,.52)*sparkle*.68;
		col+=.18*smoothstep(.45,.64,a+b)*shallow;
	}
	col=mix(col,vec3(0.73,0.92,0.9),(1.0-smoothstep(0.25,2.4,abs(surf+a*2.0+sin(TIME+3.0*b)*0.5)))*0.66);
	col=mix(col,vec3(0.51,0.66,0.71),smoothstep(95.0,360.0,distance(point,CAMERA_MATRIX[3].xyz)));
	float foam_edge=abs(length(point.xz-lantern.xz)-10.7+1.8*a+1.6*b);
	if(!city)col+=vec3(.47,.64,.62)*(1.-smoothstep(.18,1.44,foam_edge))*smoothstep(-.35,.4,a+b);
	col*=tint;
	vec3 practical=surface_light(point);
	col+=practical*(.10+.26*smoothstep(.10,.65,a+b));
	
	if(hour>1.5&&!city){
		vec2 view=normalize(point.xz-CAMERA_MATRIX[3].xz);
		vec2 to_light=lantern.xz-point.xz;
		float along=dot(to_light,view);
		float trail=abs(dot(to_light,vec2(view.y,-view.x))+a*3.);
		float streak=(1.-smoothstep(.1,2.6,trail))*smoothstep(-3.,3.,along)*(1.-smoothstep(1.,46.,along));
		col+=vec3(1.,.64,.26)*streak*smoothstep(.06,.46,b+a*.56);
	}
	col=weather_haze(col,point,CAMERA_MATRIX[3].xyz);
	ALBEDO=OUTPUT_IS_SRGB ? col : pow(max(col,vec3(0.0)),vec3(2.2));
}
