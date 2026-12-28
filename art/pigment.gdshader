shader_type spatial;
uniform sampler2D grain_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D micro : repeat_enable,filter_linear_mipmap;
uniform float evening;
uniform float rain;
uniform bool detail;
uniform vec3 bounce;
uniform float grime=0.;
varying vec3 local_point;
varying vec3 face_axis;
varying vec3 local_view_x;
varying vec3 local_view_z;
void vertex(){
	local_point=VERTEX;
	face_axis=NORMAL;
	local_view_x=normalize(MODELVIEW_MATRIX[0].xyz);
	local_view_z=normalize(MODELVIEW_MATRIX[2].xyz);
}
void fragment(){
	// Alpha is a material ID on opaque vertices, so detailed meshes still batch.
	float tag=COLOR.a;
	bool mineral=tag<.09;
	bool wood=tag>=.09 && tag<.15;
	bool textile=tag>=.15 && tag<.21;
	bool skin=tag>=.21 && tag<.35;
	bool rock=tag>=.35 && tag<.45;
	bool glass=tag>=.45 && tag<.76;
	bool metal=tag>=.76 && tag<.86;
	bool enamel=tag>=.86 && tag<.96;
	vec3 c=COLOR.rgb;
	vec3 axis=normalize(face_axis);
	float up=dot(NORMAL,VIEW_MATRIX[1].xyz);
	float exposure=smoothstep(-.26,.83,up);
	float wet=rain*(.29+.68*exposure);
	float near_detail=1.-smoothstep(13.,44.,-VERTEX.z);
	float dirt=0.;
	float grit=0.;
	float streak=0.;
	float cavity=0.;
	float mud=0.;
	vec2 st=local_point.xy+local_point.z*vec2(.76,-.51);
	vec2 grain_uv=st;
	if(wood) grain_uv=vec2(local_point.x+local_point.z*.71,local_point.y+local_point.x*.11)*vec2(.185,3.5);
	if(rock) grain_uv=st*4.8;
	if(textile || skin) grain_uv=st*3.8;
	if(detail){
		dirt=texture(grain_map,grain_uv*.27).r-.5;
		grit=texture(grain_map,grain_uv*3.8).r-.5;
		streak=texture(grain_map,vec2(local_point.x+local_point.z*.84,local_point.y*.075)*1.53).r-.5;
		vec2 waves=texture(micro,grain_uv*2.6).rg*2.-1.;
		vec3 bitangent=cross(local_view_z,local_view_x);
		vec3 relief=waves.x*(local_view_x+.76*local_view_z)+waves.y*(bitangent-.51*local_view_z);
		float amount=(mineral || rock)?.51:(wood?.30:(metal?.07:.124));
		if(glass || enamel) amount=.034;
		if(grime>.0){
			// Mud flung from either axle dries along the rocker panels.
			float spray=1.-smoothstep(.14,.77,abs(abs(local_point.z)-1.315));
			float line=.37+grime*(.46+.52*spray)+.96*dirt+.36*grit;
			mud=grime*(1.-smoothstep(line-.16,line+.11,local_point.y));
			mud*=smoothstep(.29,.72,abs(local_point.x)+.38*abs(local_point.z));
			amount+=.34*mud;
		}
		NORMAL=normalize(NORMAL+relief*amount*near_detail);
	}
	float edge=1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.);
	float sheen=edge*edge;
	float rough=.83+grit*.23-wet*.44;
	float spec=.23+wet*.22;
	float metallic=0.;
	vec3 emission=vec3(0.);
	if(glass){
		c*=.48;
		rough=.12+rain*.10;
		spec=.66;
		if(tag<.62){
			float lit=step(.53,fract(floor(local_point.y/3.)*.37+floor(local_point.x/2.)*.63+floor(local_point.z/2.)*.19));
			float blind=smoothstep(.4,.62,fract(local_point.y*6.6));
			emission=vec3(.96,.58,.265)*lit*evening*(.56+.09*blind*near_detail);
		}
		c*=1.-rain*streak*.77;
	}else if(metal || enamel){
		metallic=metal?.71:.16;
		rough=(metal?.36:.267)+dirt*.26-wet*.116;
		spec=.53;
		float oxidation=smoothstep(.205,.415,dirt+.26*streak+.175*grit);
		c=mix(c,vec3(.315,.179,.10),oxidation*.58);
		rough+=.33*oxidation;
		metallic*=1.-oxidation;
	}else if(mineral || wood){
		float foot=1.-smoothstep(.04,.81,local_point.y+.48*dirt+.15*streak);
		float runoff=smoothstep(.07,.37,streak+dirt*.43);
		cavity=.26*foot+.12*runoff;
		c=mix(c,vec3(.23,.221,.162),foot*.39);
		c*=1.+dirt*.42+grit*.32-runoff*.17;
		rough+=.06;
	}else if(textile){
		// Fade out the weave before the threads become sub-pixel.
		vec2 thread=st*2300.;
		float fade=1.-smoothstep(.57,2.8,length(fwidth(thread)));
		c*=1.+.084*sin(thread.x)*cos(thread.y)*fade;
		c*=1.-.21*wet;
		rough=.93-.21*wet;
		spec=.14;
		emission=c*sheen*.089*(1.-.66*evening);
	}else if(skin){
		float lesion=tag<.28?smoothstep(.062,.29,dirt+.53*grit):0.;
		c=mix(c,vec3(.343,.154,.107),lesion*.89);
		rough=.65-.21*wet-.09*lesion;
		spec=.26;
	}else if(rock){
		float seam=sin(local_point.y*65.+dirt*2.);
		c*=1.+.084*seam+.33*dirt+.19*grit;
		cavity=.19*smoothstep(.72,1.,seam);
	}
	if(!detail && (glass || metal || enamel)){
		float sky=clamp(dot(reflect(-VIEW,NORMAL),VIEW_MATRIX[1].xyz)*.86+.48,0.,1.);
		emission+=mix(vec3(.08,.075,.06),vec3(.48,.59,.66),sky)*(.18+.35*sheen)*(1.-.8*evening);
	}
	c=mix(c,vec3(.32,.235,.15)*(.93+.49*grit-.31*rain),mud);
	c=mix(vec3(dot(c,vec3(.26,.64,.1))),c,.89);
	ALBEDO=c*(.93+.076*exposure+.31*dirt+.26*grit-.12*wet);
	EMISSION=emission+c*bounce*(1.-exposure)*(1.-cavity);
	METALLIC=metallic*(1.-mud);
	ROUGHNESS=clamp(mix(rough,.85-.32*rain,mud),.122,.98);
	SPECULAR=spec;
	AO=1.-cavity;
}
