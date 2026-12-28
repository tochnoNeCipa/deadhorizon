shader_type spatial;
render_mode unshaded, fog_disabled;
uniform float daylight = 1.0;
uniform vec3 sun_dir=vec3(-.4,.69,-.6);
uniform vec3 sun_tint=vec3(1.,.93,.79);
uniform float storm;
uniform bool detail;
uniform sampler2D micro : repeat_enable,filter_linear_mipmap;
uniform float flare = 0.0;
varying vec3 paint;
varying vec3 local_pos;
uniform sampler2D grain_map : repeat_enable,filter_linear_mipmap;
void vertex(){
	paint=COLOR.rgb;
	local_pos=VERTEX;
	// Godot 4.4 reversed depth. Keep the held item in front of near world surfaces.
	vec4 p=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
	p.z=mix(p.z,p.w,.91);
	POSITION=p;
}
void fragment(){
	vec3 n=normalize(NORMAL);
	vec3 dir=normalize(mat3(VIEW_MATRIX)*sun_dir);
	vec2 uv=local_pos.xy+local_pos.z*vec2(.69,.92);
	float grain=texture(grain_map,uv*11.).r-.5;
	float brushed=texture(grain_map,uv*vec2(15.,.82)).r-.5;
	float steel=1.-smoothstep(.015,.12,abs(paint.r-paint.b));
	if(detail){
		vec2 relief=texture(micro,uv*vec2(14.,1.4)).rg*2.-1.;
		n=normalize(n+mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3(relief*.162,0.));
	}
	float edge=pow(1.-clamp(dot(VIEW,n),0.,1.),3.);
	float warm=max(dot(dir,n),0.);
	vec3 sky=mix(vec3(.58,.69,.84),vec3(.84,.93,1.04),daylight);
	vec3 bounce=vec3(.33,.372,.419)+sky*(.12+.32*max(n.y,0.))+sun_tint*warm*.74*(1.-storm*.72);
	bounce+=vec3(.23,.1,.04)*max(-n.y,0.);
	float glint=pow(max(dot(reflect(-dir,n),VIEW),0.),23.+steel*46.)*(1.-storm*.69);
	vec3 col=paint*bounce+(.046+.053*steel)*edge*sky+(.12+.25*steel)*glint*sun_tint;
	col*=1.+grain*.21+brushed*.16;
	float wear=smoothstep(.15,.34,brushed+.36*grain)*smoothstep(.06,.54,edge);
	col+=wear*steel*vec3(.18,.167,.148);
	col+=storm*steel*sky*.075*edge;
	col+=vec3(.07,.068,.055)*smoothstep(.12,.38,grain)*smoothstep(.09,.64,edge);
	col*=mix(vec3(.5,.58,.71),vec3(1.),daylight);
	col+=vec3(.44,.245,.06)*flare*max(-n.z+.42,0.);
	if(paint.g>.88 && paint.b>.61 && paint.r<.5) col=paint;
	ALBEDO=col;
}
