shader_type spatial;
render_mode unshaded, fog_disabled;
uniform float daylight = 1.0;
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
	vec3 dir=normalize(vec3(-.65,.85,-.55));
	float edge=pow(1.-max(dot(VIEW,n),.0),3.);
	float warm=max(dot(dir,n),0.);
	vec3 sky=mix(vec3(.58,.69,.84),vec3(.84,.93,1.04),daylight);
	vec3 bounce=vec3(.33,.372,.419)+sky*(.12+.32*max(n.y,0.))+vec3(.75,.59,.41)*warm;
	bounce+=vec3(.23,.1,.04)*max(-n.y,0.);
	float glint=pow(max(dot(reflect(-dir,n),VIEW),0.),18.);
	vec3 col=paint*bounce+(.085*edge+.29*glint)*vec3(.86,.95,1.);
	vec2 uv=local_pos.xy+local_pos.z*vec2(.69,.92);
	float grain=texture(grain_map,uv*11.).r-.5;
	float brushed=texture(grain_map,uv*vec2(15.,.82)).r-.5;
	col*=1.+grain*.21+brushed*.16;
	col+=vec3(.07,.068,.055)*smoothstep(.12,.38,grain)*smoothstep(.09,.64,edge);
	col*=mix(vec3(.5,.58,.71),vec3(1.),daylight);
	col+=vec3(.44,.245,.06)*flare*max(-n.z+.42,0.);
	if(paint.g>.88 && paint.b>.61 && paint.r<.5) col=paint;
	ALBEDO=col;
}
