shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D landscape;
uniform float polish=0.7;
uniform bool advanced=false;
uniform vec3 tint=vec3(1.);
uniform vec3 sun=vec3(-.42,.63,-.78);
uniform float beacon=0.;
uniform float coat=0.;
uniform vec3 face_pigment;
uniform vec3 edge_pigment;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	vec3 n=normalize(NORMAL);
	if(dot(n,VIEW)<0.0)n=-n;
	vec3 w=(CAMERA_MATRIX*vec4(n,0.0)).xyz;
	vec3 r=(CAMERA_MATRIX*vec4(reflect(-VIEW,n),0.0)).xyz;
	float f=1.0-clamp(dot(n,VIEW),0.0,1.0);

	float sparkle=max(dot(sun,r),0.0);
	vec2 uv=vec2(0.5+atan(r.x,-r.z)*.159155,clamp(.50-asin(clamp(r.y,-1.0,1.0))*.31831,.01,.69));
	vec3 sky=texture(landscape,uv).rgb;
	float ground=smoothstep(-.17,.16,r.y);
	vec3 env=mix(vec3(.064,.068,.078),sky*vec3(.91,1.01,1.16),ground);
	float ao=smoothstep(.10,.91,local.y);
	float edge=pow(f,3.3);
	float key=max(0.0,dot(w,sun));
	vec3 base=COLOR.rgb;
	// UV.x flags pigment-bearing panels so cabin trim remains dark.
	if(UV.x>.5 && coat>2.5){
		if(coat>9.5){
			float angle=smoothstep(.11,.81,f+.12*(1.-key));
			if(advanced)angle=mix(angle,smoothstep(.27,.96,f),.22);
			base=mix(face_pigment,edge_pigment,angle)*UV.y;
		}else if(coat>8.5){
			base=mix(base,vec3(.84,.42,.17),.55);
		}else if(coat>7.5){
			base=mix(base*base,base,edge+.22);
		}else if(coat>6.5){
			base=mix(base,vec3(.72,.81,.92),.35+edge*.34);
		}else if(coat>5.5){
			vec2 weave=(local.xy+vec2(local.z,-local.z))*125.;
			base=base*.33+vec3(.045,.055,.067)*step(.5,fract(floor(weave.x)*.5+floor(weave.y)*.5));
		}else if(coat>4.5){
			base=mix(base,vec3(.98,.83,.74),.22+.51*f);
		}else if(coat>3.5){
			base=mix(base,vec3(.29,.3,.31),.45);
		}else{
			base=base*.72+vec3(.18,.17,.15)*f;
		}
	}
	float light=.27+.25*ao+.46*key+.14*w.y;
	vec3 col=base*max(.1,light);
	col*=.84+.24*ground;
	float horizon=1.0-smoothstep(.0,.048,abs(r.y-.03));
	col+=vec3(.14,.15,.18)*horizon*polish;
	col+=base*.16*exp(-abs(r.y+.22)*6.0);
	col+=env*(.26+.62*edge)*polish;
	col+=vec3(1.0,.88,.67)*pow(sparkle,74.0)*.41;
	if(advanced){
		vec3 fill=normalize(vec3(.65,.54,.37));
		col+=vec3(.73,.84,1.0)*pow(max(dot(r,fill),0.0),72.0)*.52;
		col+=vec3(1.,.94,.79)*pow(sparkle,390.)*.95;
		float line=abs(r.y-.31-.08*r.x);
		col+=vec3(.46,.54,.63)*exp(-line*34.)*ground*.29;
		col+=base*pow(max(0.0,1.0-abs(w.y)),6.0)*.095;
		if(UV.x>.5 && (coat==1.0 || coat>9.5)){
			vec2 flakes=floor((local.xy+local.z*vec2(.86,-.54))*190.);
			float flake=fract(52.982*fract(dot(flakes,vec2(.0671,.00584))));
			col+=step(.913,flake)*key*vec3(.047,.049,.052);
		}
	}
	col*=mix(tint,vec3(1.),.17);
	col+=beacon*(vec3(.33,.247,.11)*(.25+.75*max(0.,w.y))+vec3(.52,.39,.19)*edge);
	ALBEDO=OUTPUT_IS_SRGB ? col : pow(max(col,vec3(0.0)),vec3(2.2));
}
