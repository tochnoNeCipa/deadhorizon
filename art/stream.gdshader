shader_type spatial;
render_mode cull_disabled;
varying vec2 xz;
void vertex(){xz=VERTEX.xz;}
void fragment(){
	float a=sin(xz.x*4.+sin(xz.y*2.-TIME*1.3)+TIME*.6);
	float b=cos(xz.y*7.-TIME*3.+sin(xz.x*3.));
	ALBEDO=mix(vec3(.04,.19,.32),vec3(.09,.42,.43),.44+.16*a+.13*b);
	ALBEDO+=vec3(.53,.65,.54)*smoothstep(1.58,1.69,a+b);
	NORMAL=normalize(NORMAL+vec3(.045*a,.0,.071*b));
	EMISSION=vec3(.098,.138,.165)*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	ROUGHNESS=.19;
}


