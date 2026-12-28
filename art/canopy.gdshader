shader_type spatial;
render_mode cull_disabled;

uniform sampler2D spray : repeat_disable, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float weather;
varying vec3 crown_normal;
varying vec3 local;
varying float height;
varying float warmth;

void vertex(){
	// Tree meshes are normalized to one metre. Turn wind into local space
	// so the entire grove sways the same way despite random plant rotations.
	vec3 origin=MODEL_MATRIX[3].xyz;
	vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	height=length(MODEL_MATRIX[1].xyz);
	local=VERTEX*height;
	float t=max(0.,VERTEX.y);
	float wave=sin(dot(origin.xz,vec2(.16,-.073))+TIME*1.4);
	float flutter=sin(dot(wp,vec3(.76,.59,.39))+TIME*2.6);
	float sway=(wave-.38*weather)*t*t*.012;
	sway+=flutter*min(.24,length(VERTEX.xz))*.022*smoothstep(.09,.45,t);
	vec3 drift=vec3(1.,-.07,.29)*sway*(.59+weather);
	VERTEX+=transpose(mat3(MODEL_MATRIX))*drift/height;
	crown_normal=normalize(mat3(MODELVIEW_MATRIX)*NORMAL);
	warmth=sin(dot(origin.xz,vec2(1.2,3.4)));
}

void fragment(){
	// A scissored branch silhouette casts the same shadow as the visible
	// foliage. Preserve average coverage as separate needles merge in the mip chain.
	float leaf=texture(spray,UV).r;
	float depth=-VERTEX.z;
	if(COLOR.a<.75){
		float clip=mix(.36,.20,smoothstep(5.,48.,depth));
		if(leaf<clip) discard;
		NORMAL=normalize(crown_normal);
		vec3 tint=COLOR.rgb*vec3(1.+warmth*.073,1.,1.-warmth*.083);
		float tip=smoothstep(.17,1.,UV.y);
		ALBEDO=tint*(.83+.15*leaf+.12*tip)*(1.-weather*.17);
		SPECULAR=.10+.16*weather;
		ROUGHNESS=.85-.31*weather;
	}else{
		vec2 uv=vec2(local.x+local.z*.79,local.y*.18);
		float bark=texture(grain,uv*1.8).r;
		float ridge=texture(grain,uv*6.3).r;
		float moss=1.-smoothstep(.05,.56,local.y+.23*bark);
		vec3 wood=COLOR.rgb*(.55+bark*.44+ridge*.47);
		ALBEDO=mix(wood,vec3(.145,.169,.084),moss*.61)*(1.-.24*weather);
		ROUGHNESS=.9-.24*weather;
		SPECULAR=.14;
	}
}
