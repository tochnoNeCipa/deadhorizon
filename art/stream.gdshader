shader_type spatial;
render_mode cull_disabled;
varying vec2 xz;
varying float channel_offset;

void vertex(){
	xz=VERTEX.xz;
	// Match relief.river at the mesh vertices, including bends.
	channel_offset=xz.x-(146.+13.*sin(xz.y*.021)+7.*sin(xz.y*.043));
}
void fragment(){
	float edge=abs(channel_offset);
	float close_view=1.-smoothstep(22.,68.,length(VERTEX));
	float current=xz.y-TIME*1.23;
	float bend=sin(current*.85+channel_offset*.7);
	float riffle=sin(xz.x*2.93+current*4.52+2.1*bend);
	float wave=cos(current*2.34-xz.x*.69+1.4*bend);
	float tiny=sin(current*12.7-.8*TIME+3.7*riffle)*close_view;
	float bank=smoothstep(6.,10.,edge+wave*.25);
	vec3 bottom=mix(vec3(.042,.158,.195),vec3(.19,.337,.278),bank);
	float foam=smoothstep(1.49,1.92,wave+riffle+tiny*.31);
	float streak=smoothstep(.74,1.,sin(edge*4.45+bend+wave*.27));
	ALBEDO=bottom*(.96+.07*wave)+vec3(.63,.72,.66)*foam*(.09+.67*bank)*close_view;
	ALBEDO+=vec3(.16,.19,.16)*streak*bank*close_view;
	vec3 ripple=vec3(.043*riffle+.015*tiny,0.,.077*wave+.029*tiny);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*ripple);
	float fresnel=1.-clamp(dot(NORMAL,VIEW),0.,1.);
	EMISSION=vec3(.107,.152,.186)*pow(fresnel,2.4)*(.88+.12*wave);
	ROUGHNESS=.24+.13*bank;
}
