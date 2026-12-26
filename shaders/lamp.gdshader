shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
#include "fog.gdshaderinc"
uniform float mirror = 0.0;
varying vec4 cd; varying float vis; varying vec2 q;
void vertex(){
	cd=COLOR; vec3 c=MODEL_MATRIX[3].xyz; float size=INSTANCE_CUSTOM.x; float seq=INSTANCE_CUSTOM.y;
	q=VERTEX.xy*2.0; if(mirror>0.5) c.y=-c.y;
	vec4 vp=VIEW_MATRIX*vec4(c,1.0); float d=length(vp.xyz);
	float halo=1.0+min(d*fog_dens*2.2,3.0);
	vis=exp(-pow(d*fog_dens*0.62,1.35));
	if(seq>0.0){ float ph=fract(TIME*1.7+seq); vis*=smoothstep(0.90,1.0,ph)*3.0; }
	vis*=mix(1.0,0.45,day);
	float s=max(size*halo, d*0.0065);
	vec2 off=q*s; if(mirror>0.5){ off=q*vec2(s*0.55,s*2.6+d*0.02); vis*=0.42; }
	vp.xy+=off; POSITION=PROJECTION_MATRIX*vp;
	if(mirror>0.5) POSITION.z=POSITION.w*0.9990-0.0+0.0;
	if(mirror>0.5) POSITION.z=(PROJECTION_MATRIX*vec4(0.0,0.0,-3.0,1.0)).z/3.0*POSITION.w;
}
void fragment(){
	float r=length(q); float core=mirror>0.5?0.0:exp(-r*r*60.0)*2.2; float h=pow(max(1.0-r,0.0),2.6);
	if(mirror>0.5) h=exp(-q.x*q.x*9.0)*pow(max(1.0-abs(q.y),0.0),1.5)*0.6;
	ALBEDO=(cd.rgb*h*0.85+mix(cd.rgb,vec3(1.0),0.7)*core)*vis; 
}
