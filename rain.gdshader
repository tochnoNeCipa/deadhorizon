shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float strength;
uniform float daylight;
void vertex(){
	// Keep the long axis vertical even when the camera pitches or rolls.
	vec3 vertical=normalize(vec3(-.117,1.,-.043));
	vec3 side=normalize(cross(vertical,INV_VIEW_MATRIX[2].xyz));
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(side,0.),vec4(vertical,0.),vec4(cross(side,vertical),0.),MODEL_MATRIX[3]);
}
void fragment(){
	float d=length(VERTEX);
	float fade=smoothstep(1.42,3.35,d)*(1.-smoothstep(6.7,10.,d));
	ALBEDO=mix(vec3(.43,.55,.64),vec3(.73,.8,.84),daylight);
	ALPHA=fade*(.15+.30*strength)*sin(UV.y*3.14159)*(1.-smoothstep(.14,.52,abs(UV.x-.5)));
}
