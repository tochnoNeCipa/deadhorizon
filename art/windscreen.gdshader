shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform float moisture;
uniform float blade;
uniform float drive_time;

float droplets(vec2 uv, float seed){
	vec2 cell=floor(uv);
	vec2 off=fract(uv)-.5;
	float r=fract(sin(dot(cell,vec2(73.63,19.71))+seed)*14131.22);
	off-=vec2(r-.5,fract(r*11.)-.5)*.55;
	float fade=fract(drive_time*.43+r*29.);
	off.y-=.093*fade*fade;
	off.y*=.76;
	float radius=mix(.058,.168,r);
	float edge=length(off);
	float aa=max(.012,fwidth(edge));
	float body=1.-smoothstep(radius-aa,radius+aa,edge);
	return body*(.19+.72*smoothstep(-.08,.078,-off.y))*
		smoothstep(.0,.14,fade)*(1.-smoothstep(.82,1.,fade));
}
float wipe(vec2 p){
	float r=length(p);
	float angle=atan(-p.x,p.y);
	float fan=smoothstep(.18,.225,r)*(1.-smoothstep(.643,.696,r))*
		smoothstep(-1.52,-1.42,angle)*(1.-smoothstep(.54,.63,angle));
	float line=1.-smoothstep(.08,.61,abs(angle-blade));
	return fan*(.76+.24*line);
}
void fragment(){
	vec2 p=(UV-.5)*vec2(1.76,-.793);
	float clear=max(wipe(p+vec2(.54,.37)),wipe(p+vec2(-.21,.37)));
	float beads=droplets(p*38.,.3)+.41*droplets(p*59.,1.85);
	ALBEDO=vec3(.69,.81,.87);
	ALPHA=moisture*beads*.41*(1.-clear);
}
