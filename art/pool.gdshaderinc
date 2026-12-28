// The post pass uses the common part of this mask. Shallow ruts and low
// spots get extra water in the terrain pass, reflected by the sky cubemap.
float pool_mask(float wide,float n,float r,float grain,float trap,float saturation){
	float fill=wide*.54+n*.34+r*.12+.067*(grain-.5)+trap;
	return smoothstep(.61,.68,fill-(1.-saturation)*.34)*smoothstep(.16,.62,saturation);
}
