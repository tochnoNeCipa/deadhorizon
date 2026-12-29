shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Canvas, flesh, eyes and hardware share a surface. The fourth vertex channel
// specifies the finish. Vertex RGB contains local colour and baked occlusion.
uniform sampler2D canvas : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D weave : filter_linear_mipmap;
uniform sampler2D complexion : source_color, filter_linear_mipmap;
uniform sampler2D pores : filter_linear_mipmap;
uniform sampler2D iris : source_color, filter_linear_mipmap;
uniform sampler2D trim : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform vec3 dye : source_color = vec3(.75,.34,.13);
uniform vec3 tint : source_color = vec3(1.);
uniform vec3 trousers : source_color = vec3(.29,.32,.30);
uniform float wetness;
uniform bool infected;
uniform bool detail = true;
uniform bool mirror_scar;
uniform float iris_shift;

void fragment() {
	float tag = COLOR.a;
	vec3 paint = COLOR.rgb;
	vec3 relief = vec3(.5,.5,1.);
	float rough = .77;
	float metal = 0.;
	float spec = .35;
	float rain = wetness * (.48+.52*max(0.,dot(NORMAL,VIEW_MATRIX[1].xyz)));
	if (tag > .94) {
		vec3 cloth = texture(canvas,UV).rgb;
		if (detail) {
			relief = texture(weave,UV).rgb;
			rough = relief.b;
		}
		// Restrict the dye to oxidised orange yarn. Keep the reflective tape,
		// blood, piping and service badges in their original colours.
		float fabric = smoothstep(.04,.24,cloth.r-cloth.b) * smoothstep(.20,.49,cloth.r);
		float tone = dot(cloth,vec3(.54,.34,.12));
		vec3 base = mix(cloth,dye*(tone/.51),fabric);
		bool leg = UV.y>.421 && UV.x<.496;
		bool cargo = UV.y>.794 && UV.x>.498;
		if (leg || cargo) {
			float intact = 1.-smoothstep(.021,.14,cloth.r-cloth.g);
			base = mix(cloth,cloth*trousers*3.19,.89*intact);
		}
		paint *= base;
		rough -= rain*.31;
		paint *= 1.-.10*rain;
	} else if (tag>.46 && tag<.54) {
		vec2 st = UV;
		if (mirror_scar && UV.y<.635 && UV.x<.89) st.x = .896-UV.x;
		paint *= texture(complexion,st).rgb * tint;
		rough = .61;
		if (detail) {
			relief = texture(pores,st).rgb;
			if (st.x!=UV.x) relief.r=1.-relief.r;
			rough = relief.b;
		}
		rough -= .19*rain;
		spec = .32;
	} else if (tag>.21 && tag<.29) {
		vec2 st = vec2(mod(UV.x,.5)+iris_shift,UV.y+(infected ? 0. : .5));
		paint *= texture(iris,st).rgb;
		rough = .16;
		spec = .64;
	} else if (tag>.32 && tag<.41) {
		rough = .31;
	} else if (tag>.84) {
		rough = .16;
		spec = .56;
		EMISSION = paint*.19;
	} else {
		if (detail) {
			paint *= texture(trim,UV).rgb;
			relief = texture(grain,UV).rgb;
		} else {
			paint *= .81;
		}
		if (tag>.66) {
			metal = tag>.75 ? .69 : .29;
			rough = .41;
		} else if (tag>.057 && tag<.14) {
			rough = .59;
		}
		rough -= rain*.21;
	}
	ALBEDO = clamp(paint,vec3(0.),vec3(1.));
	NORMAL_MAP = vec3(relief.xy,1.);
	NORMAL_MAP_DEPTH = .80;
	METALLIC = metal;
	ROUGHNESS = clamp(rough,.16,.96);
	SPECULAR = spec;
}
