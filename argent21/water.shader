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
uniform sampler2D strand;
uniform vec3 landfall;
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
	float surf;
	if(city){
		float tt=mod(t+6.283185307,6.283185307);
		float station=tt*(896./6.283185307);
		// Decode before interpolation. Eight-bit filtering of a carried low
		// byte otherwise makes false foam spikes along a steep retaining wall.
		float x0=(floor(station)+.5)/1024.;
		vec4 start=texture(strand,vec2(x0,.25));
		vec4 end=texture(strand,vec2(x0+1./1024.,.25));
		vec2 edge_radius=mix(start.rb*1020.+start.ga*(255./64.),
			end.rb*1020.+end.ga*(255./64.),fract(station));
		float radius=length(point.xz);
		surf=min(abs(radius-edge_radius.x),abs(radius-edge_radius.y));
		if(station>420. && station<595.) surf=1000.;
		// A quay may be extended by a tower plinth on either side of this station.
		if(radius<edge_radius.x+24. && radius>edge_radius.x-80.){
			float pier=floor(station/31.);
			for(int j=0;j<2;j++){
				vec4 loc=texture(strand,vec2((256.5+pier+float(j))/1024.,.75));
				vec2 center=loc.rb*1020.+loc.ga*(255./64.)-512.;
				float size=length(center);
				if(size>100.){
					vec2 a_dir=center/size;
					vec2 delta=point.xz-center;
					vec2 local=vec2(dot(delta,a_dir),dot(delta,vec2(a_dir.y,-a_dir.x)));
					surf=min(surf,length(max(abs(local)-vec2(20.,18.),vec2(0.))));
				}
			}
		}
		if(tt>2.55 && tt<3.36){
			vec2 axis=vec2(-.98078528,-.19509032);
			float u=dot(point.xz,axis)-448.911;
			float w=dot(point.xz,vec2(axis.y,-axis.x));
			vec2 edge=vec2(u-clamp(u,-139.85,81.),w);
			surf=min(surf,length(edge));
		}
		if(tt>3.74 && tt<4.61){
			vec2 axis=landfall.xy;
			float u=dot(point.xz,axis)-landfall.z;
			float w=dot(point.xz,vec2(axis.y,-axis.x));
			float width=texture(strand,vec2(clamp(u+128.5,.5,255.5)/1024.,.75)).r*24.;
			float lip=length(vec2(u-clamp(u,-136.35,81.),w+width));
			surf=min(surf,lip);
		}
		// Fade detail before the bridge channel meets open water.
		surf=min(surf,48.);
	}else{
		float shore=114.0+14.0*cos(2.0*t)+6.0*sin(3.0*t)-3.0*sin(6.0*t);
		surf=length(point.xz)-shore-8.0-(14.0+7.0*sin(2.0*t+1.2)+2.2*sin(4.0*t-1.6))*0.322;
	}
	float shallow=1.0-smoothstep(1.0,34.0,max(0.0,surf));
	col=mix(col,vec3(.13,.54,.49)+.23*a,.48*shallow);
	if(rich){
		float chop=texture(ripples,vec2(p.x*3.2+TIME*.025,p.y*12.2-TIME*.068)).r;
		col+=smoothstep(.55,.91,chop)*.092;
		float foam=abs(surf-3.6+sin(p.x*8.3+TIME*1.26)*.67+1.8*a+chop);
		col+=vec3(.33,.43,.39)*(1.-smoothstep(.04,.58,foam))*chop*(city?.24:1.);
		float sparkle=pow(max(0.0,dot(r,normalize(vec3(.67,.39,-.61)))),110.0);
		col+=vec3(.89,.78,.52)*sparkle*.68;
		col+=.18*smoothstep(.45,.64,a+b)*shallow;
	}
	if(city){
		float swash=abs(surf-.54-.27*sin(TIME*1.53+p.x*5.2+p.y*8.)+a*.81+b*.45);
		float lace=(1.-smoothstep(.05,.71,swash))*(.41+.48*smoothstep(-.29,.36,a+b));
		col=mix(col,vec3(.89,.98,.95),lace);
	}else{
		col=mix(col,vec3(0.73,0.92,0.9),(1.0-smoothstep(0.25,2.4,abs(surf+a*2.0+sin(TIME+3.0*b)*0.5)))*0.66);
	}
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
