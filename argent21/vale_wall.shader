shader_type spatial;
render_mode unshaded,cull_disabled;

// Material class in COLOR.a keeps walls, masonry, shingles and planks in a single batch.
uniform sampler2D stone;
uniform sampler2D boards;
uniform sampler2D slate;
uniform vec3 tint=vec3(1.);
uniform float snowfall=0.;
uniform float world_fog=0.;
uniform vec3 world_mist=vec3(.55,.65,.74);
varying float haze;
varying float detail;
void vertex(){
	float d=distance(VERTEX,CAMERA_MATRIX[3].xyz);
	haze=smoothstep(11.,151.,d);
	detail=1.-smoothstep(27.,92.,d);
}
void fragment(){
	vec3 tone=COLOR.rgb;
	vec2 st=UV;
	float mortar;
	if(COLOR.a<.3){
		vec2 row=st*vec2(1.53,3.3);
		float joint=fract(floor(row.y)*.439);
		vec2 block=vec2(row.x+joint,row.y);
		vec2 edge=abs(fract(block)-.5);
		mortar=smoothstep(.435,.492,max(edge.x,edge.y));
		float relief=texture(stone,st*.29).r;
		float variation=fract(dot(floor(block),vec2(.31,.17)));
		tone*=.59+.66*relief+(.21*variation+.24*mortar)*detail;
	}else if(COLOR.a<.55){
		float knot=texture(boards,st*vec2(.18,.37)).r;
		tone*=.87+.59*knot-.35*detail*smoothstep(.79,.99,fract(st.y*4.));
	}else if(COLOR.a<.8){
		float shingle=texture(slate,st*.33).r;
		tone*=.67+shingle*.73-.20*detail*smoothstep(.84,.97,fract(3.68*st.y));
		tone=mix(tone,vec3(.92,.93,.96),snowfall*smoothstep(.19,.67,shingle+.18));
	}else{
		tone*=.82+.40*texture(stone,st*.67).r;
	}
	tone=mix(tone*tint,world_mist,haze*world_fog*.76);
	ALBEDO=OUTPUT_IS_SRGB ? tone : pow(tone,vec3(2.2));
}
