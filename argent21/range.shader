shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D stone;
varying vec3 ground;
void vertex(){
	ground=VERTEX;
}
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
void fragment(){
	float fine=texture(stone,UV*1.9).g;
	float broad=texture(stone,UV*0.31).r;
	float crag=fine*0.62+broad*0.38+0.09*sin(ground.z*.37+ground.y*.42+fine*8.0);
	float snow=smoothstep(32.0,43.0,ground.y+13.0*(crag-0.45)+sin(ground.x*0.13)*2.2);
	vec3 base=mix(vec3(0.074,0.168,0.118),vec3(0.26,0.287,0.226),smoothstep(1.0,24.0,ground.y+12.0*crag));
	vec3 surface=mix(base*(0.16+1.86*crag),vec3(0.76,0.825,0.875)+0.21*crag,snow);
	surface*=0.78+0.32*COLOR.r;
	float depth=smoothstep(68.0,420.0,distance(ground,CAMERA_MATRIX[3].xyz));
	vec3 col=mix(surface,vec3(0.653,0.77,0.815),0.028+depth*0.20);
	col=mix(col,vec3(.85,.90,.94),snowfall*.73);
	col*=tint;
	ALBEDO=OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2));
}
