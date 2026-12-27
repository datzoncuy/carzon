shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D landscape;
uniform float polish=0.7;
uniform bool advanced=false;
varying vec3 local;
void vertex() {local=VERTEX;}
void fragment(){
	vec3 n=normalize(NORMAL);
	if(dot(n,VIEW)<0.0)n=-n;
	vec3 w=(CAMERA_MATRIX*vec4(n,0.0)).xyz;
	vec3 r=(CAMERA_MATRIX*vec4(reflect(-VIEW,n),0.0)).xyz;
	float grazing=1.0-clamp(dot(n,VIEW),0.0,1.0);
	vec3 l=normalize(vec3(-0.42,0.63,-0.78));
	float spec=max(dot(l,r),0.0);
	vec2 tile=vec2(0.5+atan(r.x,-r.z)*0.159155,clamp(0.50-asin(clamp(r.y,-1.0,1.0))*0.31831,0.01,0.69));
	vec3 env=texture(landscape,tile).rgb;
	env=mix(vec3(0.095,0.106,0.131),env,smoothstep(-0.08,0.12,r.y));
	float sun=max(0.0,dot(w,l));
	float occlusion=smoothstep(0.08,0.85,local.y);
	float rim=pow(grazing,3.0);
	vec3 base=COLOR.rgb;
	float lambert=0.24+0.31*occlusion+0.38*sun+0.18*w.y;
	vec3 col=base*max(0.12,lambert);
	float band=smoothstep(-0.15,0.02,r.y)*(1.0-smoothstep(0.02,0.30,r.y));
	float belt=1.0-smoothstep(.005,.065,abs(r.y-.08));
	col+=base*band*.22+vec3(.10,.12,.13)*belt*polish;
	col*=.94+.06*smoothstep(.2,.52,local.y);
	col+=vec3(.092,.102,.118)*smoothstep(.88,.98,w.y)*polish;
	float rough=mix(.39,.14,polish);
	col+=env*pow(spec,8.0/(rough*rough))*.39;
	col+=env*(0.14+0.48*rim)*polish;
	col+=vec3(1.0,0.92,0.74)*pow(spec,84.0)*0.48;
	if(advanced){
		vec3 fill=normalize(vec3(0.71,0.43,0.52));
		float coat=pow(max(dot(r,fill),0.0),110.0);
		col+=vec3(0.75,0.87,1.0)*(coat*0.57+pow(spec,350.0));
		col+=base*pow(max(0.0,1.0-abs(w.y)),6.0)*0.095;
		float glint=pow(max(0.0,dot(r,normalize(vec3(-0.14,0.22,0.94)))),46.0);
		col+=glint*vec3(.32,.28,.21);
	}
	ALBEDO=OUTPUT_IS_SRGB ? col : pow(max(col,vec3(0.0)),vec3(2.2));
}
