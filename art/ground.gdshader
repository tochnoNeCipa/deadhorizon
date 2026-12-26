shader_type spatial;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec4 axes[16];
uniform vec4 chain[16];
uniform int count_axes;
uniform float wet;
uniform float urban;
varying vec2 location;
void vertex(){location=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}

float band(float d,float half_width,float aa){
	return (1.-smoothstep(half_width-aa,half_width+aa,abs(d)))*min(1.,half_width/aa);
}
void fragment(){
	vec2 p=location;
	float sq=81.;
	float along=0.;
	float crossing=10.;
	for(int i=0;i<count_axes;i++){
		vec4 axis=axes[i];
		vec4 info=chain[i];
		vec2 rel=p-axis.xy;
		float t=clamp(dot(rel,axis.zw),0.,info.x);
		vec2 gap=rel-axis.zw*t;
		float d=dot(gap,gap);
		if(d<sq){
			sq=d;
			along=t+info.y;
			crossing=min(info.z>0.?t-info.z:10.,info.w>0.?info.x-t-info.w:10.);
		}
	}
	float dist=sqrt(sq);
	float wide=texture(noise_tex,p*.019).r;
	float n=texture(noise_tex,p*.087).r;
	float r=texture(noise_tex,p*.36).r;
	float sand=texture(noise_tex,p*.006).r;
	float grain=texture(noise_tex,p*1.36).r;
	float raw=wide*.62+n*.29+r*.09;
	float patch=clamp(raw+.13*(grain-.5),0.,1.);
	vec3 field=mix(vec3(.126,.221,.125),vec3(.68,.57,.31),smoothstep(.235,.735,patch));
	vec3 dirt=mix(vec3(.32,.198,.154),vec3(.769,.513,.327),smoothstep(.25,.75,patch));
	field=mix(field,dirt,smoothstep(-16.,75.,p.y+55.*(sand-.5)));
	field=mix(field,mix(vec3(.35,.385,.38),vec3(.53,.515,.44),patch),urban);
	field*=.9+.21*sand+.115*(r-.37)+.14*(grain-.5);
	float aa=clamp(fwidth(dist)*.64,.008,.75);
	float lane=smoothstep(-.4,.5,crossing);
	float curb=dist+(n-.5)*.17+(grain-.5)*.09;
	float edge=1.-smoothstep(3.1-aa,3.16+aa,curb);
	vec3 gravel=mix(vec3(.21,.195,.17),dirt*.82,grain*.8+.18*n);
	field=mix(field,gravel,1.-smoothstep(3.24,4.45,curb+.83*(wide-.5)));
	vec3 road=mix(vec3(.082,.085,.095),vec3(.326,.33,.34),.35*patch+.4*grain+.25*r);
	float tracks=1.-smoothstep(.1,.42,abs(abs(dist-1.52)-.77));
	road*=1.-tracks*.17*lane;
	road*=.86+.22*wide+.12*smoothstep(.45,.55,n);
	road=mix(road,gravel,.44*smoothstep(2.84,3.2,curb));
	float dash=1.-smoothstep(1.42,1.58,abs(mod(along+4.,8.)-4.));
	float centre=band(dist,.082,aa)*dash*lane;
	float rim=band(dist-2.84,.071,aa);
	float wear=smoothstep(.22,.52,grain*.42+n*.33+r*.25);
	road=mix(road,vec3(.97,.68,.25),centre*(.38+.56*wear));
	road=mix(road,vec3(.87,.85,.73),rim*(.35+.49*wear));
	float water=smoothstep(.565,.65,raw)*wet;
	road=mix(road*(1.-wet*.29),vec3(.19,.25,.30),water*.58);
	ALBEDO=mix(field,road,edge);
	ROUGHNESS=mix(.95,.32,edge*(water*.76+wet*.24));
	SPECULAR=.18+water*edge*.28;
}


