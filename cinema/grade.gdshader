shader_type canvas_item;
render_mode unshaded;
uniform float grain;
uniform float warmth;
uniform bool bloom;
uniform float frame_seed;
float hash(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
vec3 light_bleed(sampler2D film, vec2 p){
	vec3 c=texture(film,p).rgb;
	return c*smoothstep(.73,.97,max(c.r,max(c.g,c.b)));
}
void fragment(){
	vec3 c=texture(TEXTURE,UV).rgb;
	vec2 q=(UV-.5)*vec2(1.,1.27);
	if(bloom){
		vec2 d=TEXTURE_PIXEL_SIZE*2.;
		vec3 a=light_bleed(TEXTURE,UV+d)+light_bleed(TEXTURE,UV-d);
		vec3 b=light_bleed(TEXTURE,UV+d*vec2(-1.,1.))+light_bleed(TEXTURE,UV+d*vec2(1.,-1.));
		vec3 e=light_bleed(TEXTURE,UV+vec2(d.x*4.,0.))+light_bleed(TEXTURE,UV-vec2(d.x*4.,0.));
		c+=(a+b+e*.5)*vec3(.039,.026,.018);
	}
	float lum=dot(c,vec3(.2126,.7152,.0722));
	vec3 shadows=vec3(.003,.015,.035)*(1.-smoothstep(.06,.54,lum));
	c=mix(vec3(lum),c,1.045)+shadows;
	c+=vec3(.04,.009,-.03)*warmth*smoothstep(.22,.87,lum);
	c=vec3(.014,.015,.021)+c*(1.05-.079*c);
	c*=1.-.32*smoothstep(.084,.49,dot(q,q));
	c+=(hash(floor(FRAGCOORD.xy)+vec2(frame_seed*15.,frame_seed))-.5)*grain;
	COLOR=vec4(clamp(c,vec3(0.),vec3(1.)),1.);
}
