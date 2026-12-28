shader_type spatial;
render_mode cull_disabled;
uniform float weather;
uniform float horizon=43.;
varying vec3 color;
varying vec3 blade_normal;

void vertex(){
	float distance_to_view=distance(MODEL_MATRIX[3].xyz,INV_VIEW_MATRIX[3].xyz);
	if(distance_to_view>=horizon){
		VERTEX=vec3(0.);
		color=vec3(0.);
		blade_normal=vec3(0.,1.,0.);
	}else{
		vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
		float gust=.5+.5*sin(wp.x*.16-wp.z*.073+TIME*1.4);
		float ripple=sin(wp.x*.65+wp.z*.44+TIME*2.1)+.37*sin(wp.z*2.35+TIME*3.2);
		float bend=.14*pow(max(0.,VERTEX.y),2.)*(.6+gust+weather);
		// Wind is coherent in world space, including rotated clumps and reeds.
		vec3 drift=vec3(ripple-.45*weather,-.1*abs(ripple),.24*cos(TIME*1.8+wp.x*.7));
		vec3 wind=transpose(mat3(MODEL_MATRIX))*drift/length(MODEL_MATRIX[1].xyz);
		vec3 curve=vec3(VERTEX.x*.47,1.,VERTEX.z*.47)+wind*bend;
		blade_normal=normalize(mat3(MODELVIEW_MATRIX)*curve);
		VERTEX+=wind*bend;
		float tuft=.92+.08*sin(wp.x*.33+wp.z*.26);
		color=COLOR.rgb*tuft*(1.-.16*weather+.055*gust);
		VERTEX*=1.-smoothstep(horizon*.62,horizon,distance_to_view);
	}
}
void fragment(){
	ALBEDO=color;
	NORMAL=normalize(blade_normal);
	ROUGHNESS=.93-weather*.29;
	SPECULAR=.05+.13*weather;
}
