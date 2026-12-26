shader_type spatial;
render_mode cull_disabled;
varying vec3 color;
void vertex(){
	vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float ripple=sin(wp.x*.65+wp.z*.44+TIME*2.1)+.37*sin(wp.z*2.35+TIME*3.2);
	VERTEX.x+=ripple*.27*VERTEX.y*VERTEX.y;
	color=COLOR.rgb;
	NORMAL=vec3(0.,1.,0.);
}
void fragment(){
	ALBEDO=color;
	if (!FRONT_FACING){NORMAL=-NORMAL;}
	ROUGHNESS=1.;
	SPECULAR=0.;
}


