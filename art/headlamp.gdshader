shader_type spatial;
render_mode blend_add, unshaded, cull_front, shadows_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float haze;
varying vec3 lens_point;
varying vec3 eye;

void vertex(){
	lens_point=VERTEX;
	// The housing has no scale, so inverse rotation is its transpose.
	eye=-(transpose(mat3(MODELVIEW_MATRIX))*MODELVIEW_MATRIX[3].xyz);
}

void fragment(){
	// Integrate only between the lamp and the first visible opaque surface.
	// The cone mesh bounds the effect to the pixels illuminated by the lens.
	float depth=texture(scene_depth,SCREEN_UV).r;
	vec4 hit=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,2.*depth-1.,1.);
	vec3 ray=lens_point-eye;
	float start=clamp(eye.z/max(.001,-ray.z),0.,1.);
	float stop=clamp(hit.z/(hit.w*min(-.001,VERTEX.z)),start,1.);
	vec3 span=ray*(stop-start);
	vec3 point=eye+ray*start;
	float scatter=0.;
	for (int i=0;i<6;i++){
		vec3 p=point+span*((float(i)+.5)/6.);
		float radius=.16-.229*p.z;
		float core=clamp(1.-dot(p.xy,p.xy)/max(.001,radius*radius),0.,1.);
		scatter+=core*core/(1.+p.z*p.z*.052);
	}
	ALBEDO=vec3(1.,.826,.56);
	ALPHA=clamp(haze*scatter*length(span)/6.,0.,.19);
}
