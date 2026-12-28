shader_type sky;
render_mode disable_fog;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
uniform vec3 solar;
uniform float hours;
uniform int layers=1;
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
	return crags(x,13.)*.115+crags(x,29.)*.072+crags(x,87.)*.023+crags(x,230.)*.008+crags(x,430.)*.005;
}
float mass_at(vec2 uv){
	return clouds(uv)*.64+clouds(uv*2.62)*.247+clouds(uv*5.2)*.113;
}
void sky(){
	vec3 d=EYEDIR;
	float h=max(0.,d.y);
	float az=atan(d.x,-d.z+.000001)/6.283185+.5;
	float dist=distance(d,solar);
	float glow=exp(-3.4*dist);
	vec3 top=mix(vec3(.026,.042,.096),mix(vec3(.102,.318,.52),vec3(.202,.214,.356),dusk),day);
	vec3 rim=mix(vec3(.165,.211,.334),mix(vec3(.86,.882,.864),vec3(1.,.635,.39),dusk),day);
	rim=mix(rim,vec3(.53,.62,.696)*(.37+.63*day),storm*.87);
	top=mix(top,vec3(.13,.184,.238)*(.48+.52*day),storm);
	vec3 skycol=mix(rim,top,1.-exp(-h*3.41));
	vec3 sunlight=mix(vec3(1.,.892,.704),vec3(1.,.567,.26),dusk);
	float disk=1.-smoothstep(.013,.015,dist);
	float direct=day*(1.-storm*.93);
	skycol+=sunlight*direct*(.395*glow+.52*exp(-16.*dist)+.54*exp(-56.*dist));
	vec2 uv=d.xz*.066/max(h+.081,.068)+vec2(hours*.00068,hours*.000153);
	float mass=mass_at(uv)+storm*.153;
	float silver=0.;
	if(layers>0 && !AT_CUBEMAP_PASS){
		vec2 warp=vec2(clouds(uv*4.1),clouds(uv*4.5+.34))-.5;
		mass+=(clouds(uv*9.4+warp*.043)-.5)*.052;
		// Compare optical thickness toward the bright side of the cloud.
		float sunward=mass_at(uv+solar.xz*.016+warp*.003)+storm*.153;
		silver=clamp((mass-sunward)*2.1,-.26,.39);
		if(layers==2){
			float silk=clouds(d.xz*vec2(.072,.211)/(h+.21)-hours*.00029);
			skycol=mix(skycol,sunlight,smoothstep(.52,.77,silk)*direct*.136);
		}
	}
	float cover=smoothstep(.471,.597,mass)*smoothstep(.031,.21,h);
	vec3 cloudlight=mix(vec3(.97,.962,.91),vec3(1.,.724,.46),dusk);
	vec3 shadow=mix(vec3(.45,.562,.651),vec3(.369,.293,.395),dusk);
	float thickness=smoothstep(.50,.736,mass);
	vec3 cloud=mix(cloudlight,shadow,thickness);
	cloud+=sunlight*(silver*.34+glow*(1.-thickness)*.54);
	cloud=mix(cloud,vec3(.26,.323,.389)*(.62+.79*(1.-thickness)+silver*.32),storm*.83);
	cloud=mix(vec3(.077,.111,.197)*(.71+.53*(1.-thickness)),cloud,day);
	skycol=mix(skycol,cloud,cover);
	skycol+=vec3(1.,.934,.8)*disk*direct*(1.-cover*.96)*1.6;
	// The northern lights and stars sit behind both cloud and terrain layers.
	if(day<.999 && h>.08 && storm<.99 && !AT_CUBEMAP_PASS){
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
	float summit=.029+ridge(az)*1.19;
	vec3 stone=mix(vec3(.072,.102,.169),mix(vec3(.252,.344,.405),vec3(.341,.232,.254),dusk),day);
	if(h<summit){
		float seam=clouds(vec2(az*8.,h*1.9));
		float face=crags(az+h*.033+seam*.0018,149.);
		float ridge_light=crags(az+h*.056,47.)*.71+face*.29;
		float cap=h-summit+.055*(.23+ridge_light)+.022*(seam-.5);
		float snow=smoothstep(.165,.217,h)*smoothstep(.0,.007,cap);
		vec3 cliff=stone*(.66+.62*ridge_light+.25*seam);
		cliff=mix(cliff,cloudlight,snow*day*(.26+.57*face));
		skycol=mix(cliff,rim,.31+.21*(1.-smoothstep(.04,.17,h)));
	}
	float middle=.009+ridge(az+2.57)*.79;
	if(h<middle){
		float folds=crags(az+h*.062,84.)*.63+crags(az-h*.056,134.)*.37;
		skycol=mix(stone,rim,.127+.116*folds+.083*(1.-smoothstep(.012,.094,h)));
	}
	float foothill=ridge(az+6.1)*.50;
	float pines=crags(az,1250.)*.014+crags(az,2013.)*.006;
	if(h<foothill+pines){
		skycol=mix(stone*vec3(.55,.69,.61),rim,.15+.11*crags(az,193.));
	}
	float flash=lightning*storm*smoothstep(.08,.44,h)*(.25+.75*cover);
	float lower_haze=1.-smoothstep(.015,.328,h);
	skycol=mix(skycol,rim,lower_haze*(.11+.69*storm));
	if(AT_CUBEMAP_PASS){
		vec3 ground=vec3(.123,.113,.094)*(.27+.73*day);
		skycol=mix(ground,skycol,smoothstep(-.13,.055,d.y));
	}
	COLOR=skycol+vec3(.33,.41,.54)*flash;
}
