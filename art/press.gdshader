shader_type canvas_item;
render_mode unshaded,blend_disabled;
uniform sampler2D scene : hint_screen_texture,repeat_disable,filter_linear;
uniform float strength=1.;
uniform bool ink=false;
uniform bool halation=false;
uniform float daylight=1.;
uniform float dusk;
uniform float storm;
uniform float speed;

float tone(vec3 c){return dot(c,vec3(.24,.66,.10));}
vec3 grade(vec3 c,float corners){
	float v=tone(c);
	float shade=1.-smoothstep(.05,.55,v);
	float sunlit=smoothstep(.47,.96,v);
	vec3 low=mix(vec3(.004,.015,.028),vec3(.012,.019,.024),daylight);
	vec3 high=mix(vec3(.017,.007,-.009),vec3(.052,.011,-.04),dusk);
	float warmth=daylight*(1.-storm);
	// Soft toe keeps silhouettes out of crushed black. Limit shifts on
	// saturated prompts, tracer lights and the radio's mint pilot lamps.
	float chroma=max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b));
	float amount=1.-.74*smoothstep(.23,.69,chroma);
	vec3 film=c+(.062+.063*daylight)*(smoothstep(vec3(0.),vec3(1.),c)-c);
	film=mix(vec3(tone(film)),film,.95-.14*storm);
	film+=low*shade+high*sunlit*warmth;
	film+=vec3(-.018,.005,.018)*storm*(1.-shade);
	return mix(c,film,amount)*(1.-corners*.099);
}
vec3 highlight(vec2 uv){
	vec3 c=textureLod(scene,uv,0.).rgb;
	return c*smoothstep(.75,.99,tone(c));
}
void fragment(){
	vec2 p=SCREEN_UV;
	vec2 q=(p-.5)*vec2(1.14,1.);
	float corners=smoothstep(.29,.77,length(q));
	vec3 c=textureLod(scene,p,0.).rgb;
	// Speed streaks at the sides of the frame only. Centre, tailgate and
	// road ahead remain sharp, and the HUD is drawn afterwards.
	float weight=speed*smoothstep(.21,.52,abs(q.x));
	if(weight>.005){
		vec2 step_uv=(p-vec2(.5,.435))*(.008*weight);
		vec3 acc=c*2.;
		for(int i=1;i<=3;i++){
			acc+=textureLod(scene,p+step_uv*float(i),0.).rgb;
			acc+=textureLod(scene,p-step_uv*float(i),0.).rgb;
		}
		c=mix(c,acc*.125,sqrt(weight));
	}
	if(halation){
		vec2 a=SCREEN_PIXEL_SIZE*vec2(2.65,1.45);
		vec2 b=SCREEN_PIXEL_SIZE*vec2(-1.45,2.65);
		vec3 glow=highlight(p+a)+highlight(p-a)+highlight(p+b)+highlight(p-b);
		glow+=.55*(highlight(p+2.1*a)+highlight(p-2.1*a)+highlight(p+2.1*b)+highlight(p-2.1*b));
		c+=glow*vec3(.024,.021,.017)*(1.-c);
	}
	vec3 dye=grade(c,corners);
	if(ink){
		vec2 dx=vec2(SCREEN_PIXEL_SIZE.x,0.)*1.04;
		vec2 dy=vec2(0.,SCREEN_PIXEL_SIZE.y)*1.04;
		float a=tone(textureLod(scene,p+dx,0.).rgb);
		float b=tone(textureLod(scene,p-dx,0.).rgb);
		float d=tone(textureLod(scene,p+dy,0.).rgb);
		float e=tone(textureLod(scene,p-dy,0.).rgb);
		float stroke=smoothstep(.085,.285,max(max(a,b),max(d,e))-tone(c));
		float contour=smoothstep(.155,.49,length(vec2(a-b,d-e)));
		dye=mix(dye,vec3(.039,.043,.103),(.52*stroke+.16*contour)*strength);
		float dots=sin(FRAGCOORD.x*1.42+FRAGCOORD.y*.71)*sin(FRAGCOORD.y*1.42-FRAGCOORD.x*.71);
		dye-=strength*corners*.033*smoothstep(.40,.77,dots);
	}
	COLOR=vec4(clamp(dye,0.,1.),1.);
}
