shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never;
uniform float second;
uniform float power;
varying vec3 dust;
float hash(vec2 p) {
	vec3 p3=fract(vec3(p.xyx)*.1031);
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p) {
	vec2 f=fract(p), i=floor(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),
			   mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),f.x),f.y);
}
void vertex() {
	dust=VERTEX;
	VERTEX.y+=(.22+.14*sin(second*3.+VERTEX.x*.56+VERTEX.z*.6))*UV.y;
}
void fragment() {
	float r=length(dust.xz);
	vec2 v=dust.xz/max(r,.01);
	float a=second*.45;
	v=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*v;
	vec2 uv=v*(r*.7+1.95*sin(r*.93-second*6.));
	float d=noise(uv)*.56+noise(2.33*uv)*.28+noise(5.2*uv)*.16;
	ALBEDO=mix(vec3(.49,.33,.2),vec3(.99,.85,.63),d);
	ALPHA=power*max(0.,d-.12)*smoothstep(1.,3.2,r)*(1.-smoothstep(5.,11.6,r))*.47;
}
