shader_type spatial;
#include "res://art/pool.gdshaderinc"
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec4 axes[16];
uniform vec4 chain[16];
uniform int count_axes;
uniform float wet;
uniform float rain_rate;
uniform int detail = 1;
varying vec3 location;
void vertex(){location=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

float band(float d,float half_width,float aa){
	return (1.-smoothstep(half_width-aa,half_width+aa,abs(d)))*min(1.,half_width/aa);
}
// Two offset grids prevent the rain from marching in step. The wave has
// zero amplitude at its boundary, so the cells never reveal a square outline.
vec2 rain_ring(vec2 p,float seconds){
	vec2 cell=floor(p);
	vec3 seed=fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
	seed+=dot(seed,seed.yzx+33.33);
	seed=fract((seed.xxy+seed.yzz)*seed.zyx);
	float age=fract(seconds*(.95+.55*seed.y)+seed.z);
	vec2 d=fract(p)-.5-(seed.xy-.5)*.32;
	float radius=length(d);
	float phase=radius-.30*age;
	float envelope=smoothstep(0.,.12,age)*(1.-age)*(1.-smoothstep(.01,.055,abs(phase)));
	return d/max(.01,radius)*sin(phase*103.)*envelope;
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
	float fine=.5;
	if(detail>0){
		fine=texture(noise_tex,p*4.74+vec2(.08,.62)).r;
	}
	float basin=COLOR.a*2.-1.;
	vec3 world_normal=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float steep=1.-smoothstep(.978,.999,world_normal.y);
	vec3 field=mix(vec3(.126,.221,.125),vec3(.68,.57,.31),smoothstep(.235,.735,soil));
	vec3 dirt=mix(vec3(.32,.198,.154),vec3(.769,.513,.327),smoothstep(.25,.75,soil));
	float arid=smoothstep(-16.,75.,p.y+55.*(sand-.5));
	field=mix(field,dirt,arid);
	// Deposit layers follow actual elevation. The low riverbank picks up damp silt.
	float shelf=sin(location.y*3.3+wide*4.+n*1.2);
	vec3 rock=mix(vec3(.32,.31,.285),vec3(.62,.43,.29),arid);
	rock*=.75+.17*shelf+.33*n+.085*r;
	float high=smoothstep(10.,22.,location.y+9.*(sand-.5));
	field=mix(field,rock,max(high*.85,steep*.66));
	float silt=1.-smoothstep(-.48,-.08,location.y+(r-.5)*.12);
	field=mix(field,dirt*.53,silt);
	// Use a continuous district boundary across the 64 m streaming grid.
	float city=1.-smoothstep(-8.,8.,max(abs(p.x)-96.,abs(p.y+160.)-64.)+12.*(wide-.5));
	float pixel=clamp(length(fwidth(p))*.44,.008,.78);
	float seams=0.;
	if(city>.0){
		vec2 tile=abs(mod(p+vec2(1.8),3.6)-1.8);
		float joint=band(min(tile.x,tile.y),.016,pixel);
		vec3 slab=mix(vec3(.31,.34,.35),vec3(.52,.515,.46),soil);
		slab*=1.-.37*joint;
		seams=joint*city;
		field=mix(field,slab,city);
	}
	field*=.9+.21*sand+.115*(r-.37)+.14*(grain-.5);
	float aa=clamp(fwidth(dist)*.64,.008,.75);
	float lane=smoothstep(-.4,.5,crossing);
	float curb=dist+(n-.5)*.17+(grain-.5)*.09;
	float edge=1.-smoothstep(3.1-aa,3.16+aa,curb);
	vec3 gravel=mix(vec3(.21,.195,.17),dirt*.82,grain*.8+.18*n);
	float shoulder=1.-smoothstep(3.24,4.45,curb+.83*(wide-.5));
	float stones=smoothstep(.55,.77,grain*.67+fine*.33);
	gravel*=.76+.51*stones+.25*r;
	field=mix(field,gravel,shoulder);
	// Twin polished ruts follow the local road, with intermittent mud on the
	// outer wheels. Narrow tread bars disappear before they alias at speed.
	float rut=abs(dist-1.52)-.755+.11*(wide-.5)+.032*(n-.5);
	float tracks=(1.-smoothstep(.075,.34+aa,abs(rut)))*lane;
	float print_mask=band(rut,.104,aa)*lane*(1.-smoothstep(.014,.08,pixel));
	float chevron=abs(fract((along+abs(rut)*.64)*6.25)-.5);
	float tread=print_mask*(1.-smoothstep(.11,.23,chevron))*smoothstep(.42,.67,n);
	float mud=smoothstep(.38,.69,raw+.17*(grain-.5))*smoothstep(2.01,3.24,curb);
	vec3 road=mix(vec3(.087,.089,.094),vec3(.31,.311,.318),.31*soil+.41*grain+.28*r);
	road*=.89+.17*wide+.12*smoothstep(.46,.54,n);
	road=mix(road,gravel,mix(mud,.91,smoothstep(2.95,3.24,curb)));
	road*=1.-tracks*(.09+.21*mud)-tread*.24;
	// Fracture lines and patches break up the unpainted tar.
	float fractures=band(n-.52+.098*(r-.5)+.071*(grain-.5),.011,max(.004,fwidth(n)));
	fractures*=smoothstep(.50,.67,wide)*(1.-smoothstep(.025,.15,pixel));
	road*=1.-.39*fractures;
	float dash=1.-smoothstep(1.42,1.58,abs(mod(along+4.,8.)-4.));
	float centre=band(dist,.082,aa)*dash*lane;
	float rim=band(dist-2.84,.071,aa);
	float wear=smoothstep(.29,.59,grain*.39+n*.26+r*.18+fine*.17)*(1.-.85*fractures);
	float crossing_bars=band(crossing-.06,.88,pixel)*band(mod(dist,.67)-.335,.18,pixel);
	crossing_bars*=city*(1.-smoothstep(2.41,2.69,dist));
	centre*=mix(1.,smoothstep(1.,1.5,crossing),city);
	road=mix(road,vec3(.97,.68,.25),centre*(.38+.56*wear));
	road=mix(road,vec3(.87,.85,.73),max(rim,crossing_bars)*(.31+.53*wear));
	// Pools collect in low ground, wheel paths and the gravel apron. Suppress
	// standing water on grades while still letting rain darken the slope.
	float apron=shoulder*(1.-edge);
	float trap=.11*tracks*edge+.072*apron+.12*basin+.064*city;
	float water=pool_mask(wide,n,r,grain,trap,wet)*(1.-steep);
	float damp=max(silt,wet);
	vec3 base=mix(field,road,edge);
	base*=1.+(fine-.5)*.32;
	base*=1.-damp*mix(.27,.38,edge)-water*.15;
	ALBEDO=base;
	AO=clamp(1.-.13*max(basin,0.)-.18*seams-.14*fractures*edge-.09*tread,.65,1.);

	float polish=tracks*edge;
	float rough=mix(.94,.82,edge)-polish*.095+.12*(grain-.5);
	rough-=damp*(.34+.09*edge+.08*polish);
	ROUGHNESS=mix(clamp(rough,.22,.99),.098+.067*rain_rate,water);
	SPECULAR=mix(.18+.13*damp,.32,water);
	if(detail>0){
		// World-space height in metres. Solve for the X/Z gradient through
		// screen derivatives instead of requiring tangent buffers on every tile.
		float relief=.0037*grain+.0016*fine+.006*r+.003*stones*shoulder;
		// Keep fwidth-filtered paint and cracks out of the gradient. Taking
		// derivatives of derivatives is undefined on some GL drivers.
		float asphalt=1.-smoothstep(3.02,3.23,curb);
		float groove=(1.-smoothstep(.08,.32,abs(rut)))*lane;
		relief*=mix(1.,.47,asphalt);
		relief-=.007*groove*asphalt;
		vec2 dx=dFdx(p);
		vec2 dy=dFdy(p);
		float det=dx.x*dy.y-dx.y*dy.x;
		vec2 grad=dFdx(relief)*vec2(dy.y,-dy.x)+dFdy(relief)*vec2(-dx.y,dx.x);
		grad*=sign(det)/max(.0000001,abs(det));
		vec2 tilt=-grad*inversesqrt(1.+dot(grad,grad)*9.)*(1.-water);
		if(detail==2 && rain_rate>.01 && water>.01 && pixel<.025){
			vec2 ring=rain_ring(p*1.82,TIME)+rain_ring(p*2.31+17.8,TIME*.93);
			tilt+=ring*.097*water*rain_rate*(1.-smoothstep(.005,.025,pixel));
		}
		NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(tilt.x,0.,tilt.y));
	}else{
		float grazing=1.-clamp(dot(NORMAL,VIEW),0.,1.);
		EMISSION=water*grazing*grazing*vec3(.052,.083,.111);
	}
}
