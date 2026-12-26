shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
void vertex(){
 MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	float d = length(VERTEX);
	float fade = smoothstep(1.6, 3.6, d) * (1.0 - smoothstep(7.0, 10.0, d));
	ALBEDO = vec3(0.68,0.81,0.89);
	ALPHA = fade * 0.56 * sin(UV.y * 3.14159);
}
