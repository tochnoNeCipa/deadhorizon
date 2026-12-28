shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
#include "res://art/pool.gdshaderinc"

uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D z_buffer : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D heights : repeat_disable, filter_nearest;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
uniform vec3 solar;
uniform float hours;
uniform float haze;
uniform float wet;
uniform float mist;
uniform float daylight;
uniform bool torch;

void vertex(){
	POSITION=vec4(VERTEX.xy,1.,1.);
}

// GL Compatibility, reversed depth, perspective camera.
vec3 view_point(vec2 uv, mat4 inverse_p){
	float z=textureLod(z_buffer,uv,0.).r;
	vec4 p=inverse_p*vec4(uv*2.-1.,2.*z-1.,1.);
	return p.xyz/max(.00001,p.w);
}

float ground_y(vec2 p){
	vec2 q=p*.25+128.;
	vec2 uv=(floor(q)+.5)/257.;
	vec2 w=fract(q);
	vec2 corner=w.x>w.y?vec2(1.,0.):vec2(0.,1.);
	float a=textureLod(heights,uv,0.).r;
	float b=textureLod(heights,uv+vec2(1./257.),0.).r;
	float c=textureLod(heights,uv+corner/257.,0.).r;
	return a*(1.-max(w.x,w.y))+b*min(w.x,w.y)+abs(w.x-w.y)*c;
}

// A small view-space hemisphere. Reject depth jumps at silhouettes and the gun.
vec4 contact(vec3 p,vec3 normal,vec2 uv,vec2 scale_uv,mat4 inverse_p){
	vec2 v=vec2(.91,.41);
	float sum=0.;
	vec3 bounce=vec3(0.);
	for(int i=0;i<8;i++){
		vec2 offset=v*scale_uv*(.16+.12*float(i));
		vec3 delta=view_point(uv+offset,inverse_p)-p;
		float len=length(delta);
		float occlusion=max(0.,(dot(normal,delta)-.009)/max(.001,len)-.105);
		float weight=occlusion*(1.-smoothstep(.08,.75,len));
		sum+=weight;
		// A nearby lit wall can tint the occluded side of a prop. Weight by
		// incident radiance, using the same neighbours as contact shading.
		if(weight>.015){
			vec3 incident=textureLod(scene,uv+offset,0.).rgb;
			bounce+=incident*incident*weight;
		}
		v=mat2(vec2(-.73737,.67549),vec2(-.67549,-.73737))*v;
	}
	return vec4(bounce*.057,min(.31,sum*.142))*(1.-smoothstep(15.,37.,-p.z));
}

// Stop at the first depth crossing, then refine. Out-of-frame rays and
// disocclusions leave the sky radiance already present in the material.
vec4 trace(vec3 origin,vec3 ray,mat4 proj,mat4 inverse_p){
	float last=.055;
	for(int i=1;i<=16;i++){
		float t=.10+float(i)*(.078+.089*float(i));
		vec4 h=proj*vec4(origin+ray*t,1.);
		if(h.w<.15) break;
		vec2 uv=.5+.5*h.xy/h.w;
		if(any(greaterThan(abs(uv-.5),vec2(.495)))) break;
		float z=-view_point(uv,inverse_p).z;
		if(z<h.w){
			for(int j=0;j<4;j++){
				float mid=.5*(last+t);
				vec4 q=proj*vec4(origin+ray*mid,1.);
				vec2 hit=.5+.5*q.xy/q.w;
				float depth=-view_point(hit,inverse_p).z;
				if(depth<q.w){
					t=mid;
					z=depth;
					uv=hit;
				}else{
					last=mid;
				}
			}
			float confidence=1.-smoothstep(.14,.48,abs(origin.z+ray.z*t+z));
			confidence*=smoothstep(.16,.7,t)*(1.-smoothstep(15.,24.,t));
			confidence*=1.-smoothstep(.395,.495,max(abs(uv.x-.5),abs(uv.y-.5)));
			return vec4(textureLod(scene,uv,0.).rgb,confidence);
		}
		last=t;
	}
	return vec4(0.);
}

void fragment(){
	vec2 uv=SCREEN_UV;
	vec3 c=textureLod(scene,uv,0.).rgb;
	vec3 p=view_point(uv,INV_PROJECTION_MATRIX);
	vec3 eye=normalize(p);
	vec3 cross_n=cross(dFdx(p),dFdy(p));
	vec3 n=cross_n*inversesqrt(max(1.e-18,dot(cross_n,cross_n)));
	if(dot(n,p)>0.) n=-n;
	vec3 world=(INV_VIEW_MATRIX*vec4(p,1.)).xyz;
	vec3 up=VIEW_MATRIX[1].xyz;
	float dist=-p.z;
	if(dist>.24 && dist<37.){
		vec2 radius=vec2(PROJECTION_MATRIX[0][0],PROJECTION_MATRIX[1][1])*min(.053,.207/dist);
		vec4 indirect=contact(p,n,uv,radius,INV_PROJECTION_MATRIX)*smoothstep(.24,.52,dist);
		c=c*(1.-indirect.a)+indirect.rgb*(.16+.72*c);
	}
	if(dist>.45 && dist<49. && dot(n,up)>.975 && (wet>.16 || world.y<-.42)){
		float river=1.-smoothstep(.008,.027,abs(world.y+.48));
		float height_error=abs(world.y-ground_y(world.xz));
		if(river>.0 || height_error<.032){
			vec2 st=world.xz;
			float wide=textureLod(weather,st*.019,0.).r;
			float r=textureLod(weather,st*.36,1.).r;
			float m=textureLod(weather,st*.087,0.).r;
			float grain=textureLod(weather,st*1.36,2.).r;
			float pool=pool_mask(wide,m,r,grain,0.,wet);
			pool*=1.-smoothstep(.009,.032,height_error);
			float mask=max(pool,river)*smoothstep(.975,.999,dot(n,up));
			if(mask>.015){
				vec2 ripple=vec2(textureLod(weather,st*.32+vec2(0.,-hours*.19),1.).r,r)-.5;
				vec3 tilt=vec3(ripple.x,0.,ripple.y)*(.009*mist+.066*river);
				vec3 ray=reflect(eye,normalize(mix(up,n,1.-river)+mat3(VIEW_MATRIX)*tilt));
				vec4 hit=trace(p+n*.035,ray,PROJECTION_MATRIX,INV_PROJECTION_MATRIX);
				float grazing=1.-clamp(dot(-eye,n),0.,1.);
				float fresnel=.16+.57*grazing*grazing;
				c=mix(c,hit.rgb,mask*hit.a*fresnel*(1.-smoothstep(26.,49.,dist)));
			}
		}
	}
	// Integrate only visible sky along the projected light direction.
	vec3 light_dir=mat3(VIEW_MATRIX)*solar;
	float alignment=dot(eye,light_dir);
	if(light_dir.z<-.25 && alignment>.56 && dist>1. && haze>.002){
		vec4 h=PROJECTION_MATRIX*vec4(light_dir,0.);
		vec2 to_sun=.5+.5*h.xy/h.w-uv;
		float visible_sky=0.;
		float jitter=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))));
		for(int i=0;i<14;i++){
			vec2 at=uv+to_sun*((float(i)+jitter)/14.);
			float clear=1.-smoothstep(.0,.0009,textureLod(z_buffer,at,0.).r);
			clear*=1.-smoothstep(.465,.50,max(abs(at.x-.5),abs(at.y-.5)));
			visible_sky+=clear*(1.-float(i)*.047);
		}
		float scatter=visible_sky*.104*haze*smoothstep(.56,.995,alignment);
		scatter*=smoothstep(1.,13.,dist)*smoothstep(.25,.58,-light_dir.z);
		c+=vec3(1.,.79,.52)*scatter*(1.-c);
	}
	if(torch && dist>.45){
		float cone=smoothstep(.887,.995,-eye.z);
		float air=(.023-.007*daylight+.061*mist)*(1.-exp(-min(dist,32.)*.19));
		c+=vec3(1.,.91,.73)*cone*air*(1.-c);
	}
	ALBEDO=c;
}
