shader_type canvas_item;
render_mode unshaded,blend_disabled;
uniform sampler2D scene : hint_screen_texture,repeat_disable,filter_linear;
uniform float strength=1.;
float tone(vec3 c){return dot(c,vec3(.26,.61,.13));}
void fragment(){
	vec2 p=SCREEN_UV;
	vec2 dx=vec2(SCREEN_PIXEL_SIZE.x,0.)*1.04;
	vec2 dy=vec2(0.,SCREEN_PIXEL_SIZE.y)*1.04;
	vec3 c=textureLod(scene,p,0.).rgb;
	float v=tone(c);
	float a=tone(textureLod(scene,p+dx,0.).rgb);
	float b=tone(textureLod(scene,p-dx,0.).rgb);
	float d=tone(textureLod(scene,p+dy,0.).rgb);
	float e=tone(textureLod(scene,p-dy,0.).rgb);
	// Print only on the shaded side of a distinct edge.
	float stroke=smoothstep(.085,.285,max(max(a,b),max(d,e))-v);
	float contour=smoothstep(.155,.49,length(vec2(a-b,d-e)));
	vec3 paper=vec3(1.,.966,.853);
	vec3 blue=vec3(.039,.043,.103);
	vec3 dye=(c-.42)*1.082+.42;
	dye=mix(dye,dye*paper,smoothstep(.48,.96,v));
	dye+=vec3(.012,.015,.047)*(1.-smoothstep(.05,.63,v));
	dye=mix(dye,blue,(.52*stroke+.16*contour)*strength);
	vec2 q=(UV-.5)*vec2(1.14,1.);
	float corners=smoothstep(.29,.77,length(q));
	float dots=sin(FRAGCOORD.x*1.42+FRAGCOORD.y*.71)*sin(FRAGCOORD.y*1.42-FRAGCOORD.x*.71);
	dye-=strength*corners*(.105*dye+vec3(.033*smoothstep(.40,.77,dots)));
	COLOR=vec4(clamp(dye,0.,1.),1.);
}
