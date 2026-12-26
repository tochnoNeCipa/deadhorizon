shader_type spatial;
render_mode cull_disabled;
uniform float weather;
varying vec3 fabric;
void vertex(){
	float x=VERTEX.x;
	float y=VERTEX.y;
	float phase=MODEL_MATRIX[3].x*.13+TIME*3.4+weather*.8-x*3.25;
	float wave=sin(phase+.41*y)+.24*sin(phase*2.3-.44*y);
	VERTEX.z+=x*.136*wave;
	VERTEX.y+=x*(.041*wave-.084+.058*weather);
	NORMAL=normalize(vec3(.42*x*cos(phase+.41*y)-.136*wave,-.056*x*cos(phase+.41*y),1.));
	fabric=COLOR.rgb*(.92+.08*wave);
}
void fragment(){
	ALBEDO=fabric;
	if(!FRONT_FACING) NORMAL=-NORMAL;
	ROUGHNESS=1.;
	EMISSION=fabric*.06;
}
