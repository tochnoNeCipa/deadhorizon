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
	float i=mod(floor(x*f),f);
	return mix(fract(sin(i*42.37)*393.17),fract(sin(mod(i+1.,f)*42.37)*393.17),fract(x*f));
}
float ridge(float x){
	return crags(x,13.)*.115+crags(x,29.)*.072+crags(x,87.)*.023+crags(x,230.)*.008;
}
void sky(){
	vec3 d=EYEDIR;
	float h=max(0.,d.y);
	float az=atan(d.x,-d.z+.000001)/6.283185+.5;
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
	// The northern lights and stars sit behind both cloud and terrain layers.
	if(day<.999 && h>.08 && storm<.99){
		float clear=(1.-day)*(1.-storm)*(1.-cover)*smoothstep(.08,.26,h);
		vec2 star_pos=(d.xy+d.z*vec2(.224,.697))*315.;
		vec2 cell=floor(star_pos);
		float star=smoothstep(.997,.9998,fract(sin(dot(cell,vec2(12.9898,78.233)))*437.5));
		star*=1.-smoothstep(.04,.46,length(fract(star_pos)-.5));
		vec3 lunar=normalize(vec3(.26,.42,-1.));
		float moon=distance(d,lunar);
		float disc=1.-smoothstep(.021,.024,moon);
		float maria=clouds((d.xy-lunar.xy)*9.4);
		float halo=exp(-10.*moon);
		skycol+=vec3(.68,.85,1.)*clear*(star*.9+disc*(.58+.49*maria)+.24*halo);
		float north=smoothstep(.25,.8,-d.z);
		if(north>.001){
			float arc=d.x+.075*sin(d.x*7.+hours*.12);
			float foot=.37+.07*sin(arc*8.+hours*.045)+.04*cos(arc*17.-hours*.087);
			float veil=h-foot;
			float sheet=smoothstep(-.044,.012,veil)*(1.-smoothstep(.015,.31,veil));
			vec2 folds=vec2(arc*.49+veil*.056+hours*.0015,h*.045);
			float beam=clouds(folds)*.77+clouds(folds*3.1)*.23;
			vec3 silk=mix(vec3(.035,.54,.39),vec3(.29,.075,.35),smoothstep(.02,.25,veil));
			skycol+=silk*north*clear*sheet*smoothstep(.27,.73,beam)*.65;
		}
	}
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
