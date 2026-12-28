shader_type spatial;
render_mode cull_disabled;

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float wet;
uniform float rain_rate;
uniform int detail = 1;
varying vec2 xz;
varying float bed_depth;

void vertex(){
	xz=VERTEX.xz;
	bed_depth=COLOR.a*2.-1.;
}

void fragment(){
	float fade=1.-smoothstep(19.,64.,length(VERTEX));
	float depth=max(bed_depth,0.);
	float bank=1.-smoothstep(.03,.55,depth);
	float offset=xz.x-(146.+13.*sin(xz.y*.021)+7.*sin(xz.y*.043));
	float drift=TIME*(1.06+.37*wet);
	vec2 flow=vec2(offset,xz.y-drift);
	float eddy=texture(noise_tex,flow*vec2(.047,.026)).r;
	vec2 swirls=vec2(offset+eddy*.59,flow.y-eddy*.34);
	float riffle=texture(noise_tex,swirls*vec2(.22,.41)).r;
	float ripple=texture(noise_tex,swirls.yx*vec2(.33,.17)+vec2(TIME*.064,.03)).r;
	float foam=smoothstep(.49,.72,eddy*.36+riffle*.43+ripple*.21);
	float tideline=1.-smoothstep(.018,.113,depth+(.5-riffle)*.12);
	float froth=foam*(.08+.58*bank)+tideline*(.19+.29*riffle);
	vec3 bottom=mix(vec3(.046,.117,.126),vec3(.224,.258,.176),bank);
	bottom=mix(bottom,vec3(.173,.157,.113),wet*(.23+bank*.24));
	ALBEDO=mix(bottom*(.81+eddy*.36),vec3(.71,.78,.73),froth*fade);

	// Two advected scales for current, a third faster one for rain impacts.
	vec2 slope=vec2(eddy-.5,riffle-.5)*vec2(.13,.18)+vec2(ripple-.5,eddy-.5)*.09;
	if(detail>0){
		vec2 grain=texture(noise_tex,swirls*.9+TIME*.025).rr;
		grain.y=texture(noise_tex,swirls.yx*1.1-TIME*.034).r;
		slope+=(grain-.5)*.09*fade;
		if(rain_rate>.01){
			vec2 rain=xz*2.05;
			vec2 drops=vec2(texture(noise_tex,rain+TIME*.7).r,texture(noise_tex,rain.yx-TIME*.81).r);
			slope+=(drops-.5)*fade*rain_rate*.15;
		}
	}
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(slope.x,0.,slope.y));
	ROUGHNESS=.105+.12*rain_rate+.07*bank+.27*froth;
	SPECULAR=.33;
	if(detail==0){
		// Economy mode has no sky radiance cubemap.
		float fresnel=1.-clamp(dot(NORMAL,VIEW),0.,1.);
		EMISSION=vec3(.057,.096,.135)*pow(fresnel,2.4);
	}
}
