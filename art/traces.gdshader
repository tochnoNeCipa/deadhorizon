shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;
uniform sampler2D noise_tex : repeat_enable,filter_linear_mipmap;
uniform float age;
varying vec2 mark;
varying vec2 xz;
void vertex(){
	float duration=INSTANCE_CUSTOM.z>.1?26.:16.;
	float fade=1.-smoothstep(duration*.4,duration,age-INSTANCE_CUSTOM.x);
	float dist=distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz);
	mark=vec2(INSTANCE_CUSTOM.y*fade*(1.-smoothstep(14.,29.,dist)),INSTANCE_CUSTOM.z);
	if(mark.x<.008) VERTEX=vec3(0.);
	xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 p=UV-.5;
	float noise=texture(noise_tex,xz*2.3).r;
	float edge=abs(p.x)+.088*(noise-.5);
	float mask=0.;
	if(mark.y<.1){
		float tread=abs(fract((p.y+edge*.43)*3.)-.5);
		mask=(1.-smoothstep(.34,.48,edge))*(.46+.54*smoothstep(.14,.21,tread));
		mask*=1.-.53*(1.-smoothstep(.015,.055,abs(edge-.18)));
	}else{
		float toe=length(vec2(p.x*1.07,(p.y+.191)*1.53));
		float heel=length(vec2(p.x*1.22,(p.y-.274)*1.86));
		mask=1.-smoothstep(.365,.445,min(heel,toe)+.072*(noise-.5));
		mask*=.46+.54*smoothstep(.21,.41,abs(fract(p.y*9.+abs(p.x)*.74)-.5));
	}
	ALBEDO=mark.y>.7?vec3(.124,.042,.027):vec3(.067,.055,.041);
	ALPHA=mask*mark.x*(.53+.47*noise);
}
