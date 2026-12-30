shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform sampler2D landscape;
uniform vec3 tint=vec3(1.);
uniform float smoke=0.;
uniform vec3 film=vec3(1.);
uniform bool inside=false;
void fragment(){
	vec3 ray=(CAMERA_MATRIX*vec4(reflect(-VIEW,normalize(NORMAL)),0.0)).xyz;
	vec3 sky=texture(landscape,vec2(0.5+atan(ray.x,-ray.z)*0.159155,clamp(0.5-asin(clamp(ray.y,-1.0,1.0))*0.31831,0.02,0.69))).rgb;
	float f=pow(1.0-clamp(abs(dot(normalize(NORMAL),VIEW)),0.0,1.0),2.0);
	vec3 c=mix(vec3(0.029,0.059,0.081),sky,0.36+0.46*f);
	c*=tint*film;
	ALBEDO=OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ALPHA=inside?.045:min(.98,.61+.32*f+smoke);
}
