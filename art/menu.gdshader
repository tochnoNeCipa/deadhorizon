shader_type canvas_item;
void fragment(){
	vec2 uv=UV;
	float cut=uv.x+.075*uv.y;
	float panel=1.-smoothstep(.474,.476,cut);
	float dots=step(.72,sin(FRAGCOORD.x*1.21)*sin(FRAGCOORD.y*1.21));
	float vignette=smoothstep(.27,.7,length(uv-.5));
	vec3 navy=mix(vec3(.09,.096,.203),vec3(.034,.038,.096),uv.y);
	navy+=.046*dots*smoothstep(.22,.49,cut);
	float slash=step(.481,cut)*step(cut,.486)+step(.49,cut)*step(cut,.491);
	vec3 col=mix(navy,mix(vec3(1.,.32,.23),vec3(1.,.76,.28),uv.y),slash);
	COLOR=vec4(col,max(slash,mix(.06+.60*vignette,.97,panel)));
}
