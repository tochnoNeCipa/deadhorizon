shader_type sky;
render_mode disable_fog;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
uniform vec3 solar;
uniform float hours;
uniform float day;
uniform float storm;
uniform float lightning;
uniform float dusk;
float clouds(vec2 p){return textureLod(weather,p,0.).r;}
float crags(float x,float f){
	float i=floor(x*f);
	return mix(fract(sin(i*42.37)*393.17),fract(sin((i+1.)*42.37)*393.17),fract(x*f));
}
float ridge(float x){
	return crags(x,13.)*.115+crags(x,29.)*.072+crags(x,87.)*.023+crags(x,230.)*.008;
}
void sky(){
	vec3 d=EYEDIR;
	float h=max(0.,d.y);
	float az=atan(d.x,-d.z)/6.283185+.5;
	float dist=distance(d,solar);
	float glow=exp(-2.9*dist);
	vec3 top=mix(vec3(.032,.04,.132),mix(vec3(.105,.334,.54),vec3(.199,.143,.362),dusk),day);
	vec3 rim=mix(vec3(.197,.253,.444),mix(vec3(.99,.865,.65),vec3(.978,.56,.36),dusk),day);
	rim=mix(rim,vec3(.55,.64,.72)*(.42+.58*day),storm*.88);
	top=mix(top,vec3(.11,.175,.283)*(.5+.5*day),storm);
	vec3 skycol=mix(rim,top,1.-exp(-h*3.6));
	skycol+=vec3(.81,.37,.18)*glow*day*(1.-storm);
	float disk=1.-smoothstep(.037,.041,dist);
	skycol+=vec3(.68,.48,.29)*exp(-14.*dist)*day*(1.-storm);
	skycol=mix(skycol,vec3(1.,.978,.842),disk*day*(1.-storm));
	vec2 uv=d.xz*.079/max(h+.068,.05)+vec2(hours*.00065,.0);
	float mass=clouds(uv)*.70+clouds(uv*2.62)*.23+clouds(uv*5.2)*.07;
	mass+=storm*.082;
	float cover=smoothstep(.445,.594,mass)*smoothstep(.055,.22,h);
	vec3 cloudlight=mix(vec3(.98,.94,.8),vec3(1.,.652,.32),dusk);
	vec3 shadow=mix(vec3(.62,.746,.798),vec3(.521,.277,.428),dusk);
	vec3 cloud=mix(cloudlight,shadow,smoothstep(.49,.686,mass));
	cloud=mix(cloud,vec3(.196,.256,.345),storm*.84);
	cloud=mix(vec3(.128,.155,.277),cloud,day);
	skycol=mix(skycol,cloud,cover*(1.-disk*.66));
	float moon=distance(d,normalize(vec3(.26,.42,-1.)));
	vec2 cell=floor(d.xy*390.+d.z*136.);
	float stars=smoothstep(.998,.9998,fract(sin(dot(cell,vec2(12.9898,78.233)))*437.5));
	skycol+=vec3(.65,.85,1.)*(stars*.78+(1.-smoothstep(.021,.024,moon))+.18*exp(-10.*moon))*(1.-day)*(1.-storm)*smoothstep(.12,.29,h);
	float summit=.035+ridge(az)*1.25;
	vec3 stone=mix(vec3(.086,.11,.225),mix(vec3(.245,.402,.525),vec3(.375,.205,.339),dusk),day);
	if(h<summit){
		float snow=smoothstep(.172,.177,summit)*smoothstep(-.002,.003,h-summit+.012+crags(az+h*.17,145.)*.032);
		float face=smoothstep(.1,.82,crags(az+h*.06,58.));
		skycol=mix(mix(stone,rim,.33+.16*face),cloudlight,snow*day*.74);
	}
	if(h<.015+ridge(az+2.57)*.88) skycol=mix(stone,rim,.19);
	if(h<.006+ridge(az+6.1)*.57+.012*crags(az,1090.)) skycol=stone*.65;
	float flash=lightning*storm*smoothstep(.08,.44,h)*(.25+.75*cover);
	COLOR=mix(skycol,rim,storm*.33*(1.-smoothstep(.07,.35,h)))+vec3(.33,.41,.54)*flash;
}
