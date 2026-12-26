shader_type spatial;
uniform sampler2D grain_map : repeat_enable,filter_linear_mipmap;
uniform float evening;
uniform float rain;
uniform bool detail;
varying vec3 local_point;
varying vec3 face_axis;
void vertex(){
	local_point=VERTEX;
	face_axis=NORMAL;
}
void fragment(){
	// Vertex alpha marks opaque materials: window, windscreen, metal, enamel, matte.
	float tag=COLOR.a;
	vec3 c=COLOR.rgb;
	c=mix(vec3(dot(c,vec3(.26,.64,.1))),c,.81);
	float edge=1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.);
	float sky=clamp((INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).y*.86+.48,0.,1.);
	vec3 reflected=mix(vec3(.095,.091,.075),vec3(.49,.61,.69),smoothstep(.32,.68,sky))*(1.-.76*evening);
	float exposure=smoothstep(-.28,.77,face_axis.y);
	float dirt=0.;
	float grit=0.;
	if(detail){
		vec2 st=local_point.xy+local_point.z*vec2(.76,-.51);
		dirt=texture(grain_map,st*.37).r-.5;
		grit=texture(grain_map,st*3.8).r-.5;
	}
	float wet=rain*(.4+.54*exposure);
	ROUGHNESS=clamp(.83+grit*.23-wet*.46,.22,.97);
	SPECULAR=.22+wet*.22;
	EMISSION=reflected*wet*edge*edge*.18;
	if(tag<.76){
		c*=.62;
		EMISSION=reflected*(.34+.53*edge*edge);
		ROUGHNESS=.17+rain*.1;
		SPECULAR=.64;
		if(tag<.62){
			float lit=step(.42,fract(floor(local_point.y/3.)*.37+floor(local_point.x/2.)*.63+floor(local_point.z/2.)*.19));
			EMISSION+=vec3(.95,.53,.22)*lit*evening*.8;
		}
	}else if(tag<.96){
		bool metal=tag<.86;
		METALLIC=metal?.62:.13;
		ROUGHNESS=clamp((metal?.37:.29)+dirt*.27-wet*.12,.14,.55);
		SPECULAR=.58;
		EMISSION+=reflected*((metal?.28:.036)+edge*edge*.23);
	}
	ALBEDO=c*(.91+.1*exposure+.33*dirt+.28*grit-.12*wet);
}
