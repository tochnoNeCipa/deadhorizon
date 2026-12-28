shader_type spatial;
render_mode unshaded;
uniform float clock_s;
uniform float level;
uniform float pulse;
float beam(vec2 p, float trail) {
	float x=p.x;
	float sweep=10.3*(x-trail)-3.1*clock_s;
	float carrier=sin(sweep)+.38*sin(2.4*sweep+clock_s)+.18*cos(15.0*x-1.4*clock_s);
	float trace=(.012+level*.101)*carrier;
	trace+=pulse*.214*sin(29.0*(x-trail)-26.0*clock_s)*exp(-9.0*x*x);
	return abs(p.y-trace);
}
float stripe(float p,float scale) {
	return 1.0-smoothstep(.009,.028,abs(fract(p*scale+.5)-.5));
}
void fragment(){
	vec2 p=UV-.5;
	float curve=1.0+.14*dot(p,p);
	p*=curve;
	vec2 edge=abs(p)-vec2(.461,.442);
	float mask=1.0-smoothstep(.051,.064,length(max(edge,vec2(0.))));
	float grid=max(stripe(p.x,12.),stripe(p.y,8.));
	float ticks=max(stripe(p.x,60.)*(1.0-step(.015,abs(p.y))),stripe(p.y,40.)*(1.0-step(.012,abs(p.x))));
	float scan=.94+.06*cos(UV.y*785.);
	float bright=.58+.42*fract(clock_s*1.8-p.x);
	float d=beam(p,0.);
	float echo=beam(vec2(p.x,p.y+.048),.023);
	vec3 c=vec3(.016,.106,.103)+(.16*grid+.18*ticks)*vec3(.18,.61,.57);
	c+=bright*vec3(.12,.64,.72)*(.35*exp(-87.*echo)+.31*exp(-29.*d));
	c+=vec3(.56,1.,.75)*bright*(1.-smoothstep(.003,.012,d));
	c+=.038*exp(-abs(p.y+.32-.14*p.x)*28.);
	ALBEDO=vec3(.012,.018,.022)+c*mask*scan;
}
