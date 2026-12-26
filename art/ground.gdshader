shader_type spatial;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec4 axes[16];
uniform vec4 chain[16];
uniform int count_axes;
uniform float wet;
varying vec3 location;
void vertex(){location=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

float band(float d,float half_width,float aa){
	return (1.-smoothstep(half_width-aa,half_width+aa,abs(d)))*min(1.,half_width/aa);
}
void fragment(){
	vec2 p=location.xz;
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
	float soil=clamp(raw+.13*(grain-.5),0.,1.);
	vec3 field=mix(vec3(.126,.221,.125),vec3(.68,.57,.31),smoothstep(.235,.735,soil));
	vec3 dirt=mix(vec3(.32,.198,.154),vec3(.769,.513,.327),smoothstep(.25,.75,soil));
	float arid=smoothstep(-16.,75.,p.y+55.*(sand-.5));
	field=mix(field,dirt,arid);
	// Deposit layers follow actual elevation. The low riverbank picks up damp silt.
	float shelf=sin(location.y*3.3+wide*4.+n*1.2);
	vec3 rock=mix(vec3(.32,.31,.285),vec3(.62,.43,.29),arid);
	rock*=.75+.17*shelf+.33*n+.085*r;
	float high=smoothstep(10.,22.,location.y+9.*(sand-.5));
	field=mix(field,rock,high*.85);
	field=mix(field,dirt*.53,1.-smoothstep(-.48,-.08,location.y));
	// Use a continuous district boundary across the 64 m streaming grid.
	float city=1.-smoothstep(-8.,8.,max(abs(p.x)-96.,abs(p.y+160.)-64.)+12.*(wide-.5));
	float pixel=clamp(length(fwidth(p))*.44,.008,.78);
	if(city>.0){
		vec2 tile=abs(mod(p+vec2(1.8),3.6)-1.8);
		float joint=band(min(tile.x,tile.y),.016,pixel);
		vec3 slab=mix(vec3(.31,.34,.35),vec3(.52,.515,.46),soil);
		slab*=1.-.37*joint;
		field=mix(field,slab,city);
	}
	field*=.9+.21*sand+.115*(r-.37)+.14*(grain-.5);
	float aa=clamp(fwidth(dist)*.64,.008,.75);
	float lane=smoothstep(-.4,.5,crossing);
	float curb=dist+(n-.5)*.17+(grain-.5)*.09;
	float edge=1.-smoothstep(3.1-aa,3.16+aa,curb);
	vec3 gravel=mix(vec3(.21,.195,.17),dirt*.82,grain*.8+.18*n);
	field=mix(field,gravel,1.-smoothstep(3.24,4.45,curb+.83*(wide-.5)));
	vec3 road=mix(vec3(.082,.085,.095),vec3(.326,.33,.34),.35*soil+.4*grain+.25*r);
	float tracks=1.-smoothstep(.1,.42,abs(abs(dist-1.52)-.77));
	road*=1.-tracks*.17*lane;
	road*=.86+.22*wide+.12*smoothstep(.45,.55,n);
	road=mix(road,gravel,.44*smoothstep(2.84,3.2,curb));
	float dash=1.-smoothstep(1.42,1.58,abs(mod(along+4.,8.)-4.));
	float centre=band(dist,.082,aa)*dash*lane;
	float rim=band(dist-2.84,.071,aa);
	float wear=smoothstep(.26,.57,grain*.42+n*.33+r*.25);
	float crossing_bars=band(crossing-.06,.88,pixel)*band(mod(dist,.67)-.335,.18,pixel);
	crossing_bars*=city*(1.-smoothstep(2.41,2.69,dist));
	centre*=mix(1.,smoothstep(1.,1.5,crossing),city);
	road=mix(road,vec3(.97,.68,.25),centre*(.38+.56*wear));
	road=mix(road,vec3(.87,.85,.73),max(rim,crossing_bars)*(.31+.53*wear));
	float water=smoothstep(.55,.655,raw)*wet;
	road=mix(road*(1.-wet*.29),vec3(.125,.172,.212),water*.72);
	ALBEDO=mix(field*(1.-.125*wet),road,edge);
	// A low-frequency sky reflection at grazing angles leaves lamp shading continuous.
	float grazing=1.-clamp(dot(NORMAL,VIEW),0.,1.);
	EMISSION=edge*water*grazing*grazing*vec3(.062,.093,.134);
	ROUGHNESS=mix(.95,.29,edge*(water*.76+wet*.24));
	SPECULAR=.18+water*edge*.28;
}
