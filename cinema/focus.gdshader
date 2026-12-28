shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D backbuffer_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D z_buffer : hint_depth_texture, repeat_disable, filter_nearest;
uniform float focus_m;
uniform float aperture;
void vertex(){
	POSITION=vec4(VERTEX.xy,1.,1.);
}
void fragment(){
	// GL compatibility reconstructs view space from [-1,1] NDC.
	float depth=texture(z_buffer,SCREEN_UV).r;
	vec4 p=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,2.*depth-1.,1.);
	float distance_m=max(.01,-p.z/p.w);
	float blur=min(1.,abs(1.-focus_m/distance_m)*aperture);
	vec2 step_uv=vec2(VIEWPORT_SIZE.y/VIEWPORT_SIZE.x,1.)*.0039*blur;
	vec3 c=texture(backbuffer_tex,SCREEN_UV).rgb;
	if(blur>.13){
		vec2 v=vec2(1.,0.);
		for(int i=0;i<10;i++){
			c+=texture(backbuffer_tex,SCREEN_UV+step_uv*v*sqrt((float(i)+1.)*.1)).rgb;
			v=mat2(vec2(-.73737,.67549),vec2(-.67549,-.73737))*v;
		}
		c/=11.;
	}
	ALBEDO=c;
}
