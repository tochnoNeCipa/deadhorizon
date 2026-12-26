shader_type spatial;
render_mode cull_disabled;
uniform float weather;
varying vec3 color;
void vertex(){
	vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float gust=.5+.5*sin(wp.x*.16-wp.z*.073+TIME*1.4);
	float ripple=sin(wp.x*.65+wp.z*.44+TIME*2.1)+.37*sin(wp.z*2.35+TIME*3.2);
	float bend=.17*VERTEX.y*VERTEX.y*(.6+gust+weather);
	VERTEX.x+=bend*(ripple-.38*weather);
	VERTEX.z+=bend*.21*cos(TIME*1.8+wp.x*.7);
	color=COLOR.rgb*(1.-.13*weather+.055*gust);
	NORMAL=vec3(0.,1.,0.);
}
void fragment(){
	ALBEDO=color;
	// Both faces share an upward normal to keep thin blades softly backlit.
	NORMAL=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
	ROUGHNESS=.96-weather*.18;
	SPECULAR=.04;
}
