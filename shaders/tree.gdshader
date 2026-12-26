shader_type spatial;
render_mode unshaded, cull_disabled;
#include "fog.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap;
varying vec3 wp; varying vec2 u;
void vertex(){
	vec3 c=MODEL_MATRIX[3].xyz; vec3 cam=INV_VIEW_MATRIX[3].xyz; vec3 f=cam-c; f.y=0.0; f=normalize(f); vec3 s=vec3(f.z,0.0,-f.x);
	float h=11.0+INSTANCE_CUSTOM.x*7.0; wp=c+s*VERTEX.x*h+vec3(0.0,(VERTEX.y+0.5)*h,0.0);
	u=vec2((VERTEX.x+0.5+floor(INSTANCE_CUSTOM.y*4.0))*0.25,0.5-VERTEX.y); POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(wp,1.0);
}
void fragment(){ vec4 t=texture(tex,u); if(t.a<0.32) discard; ALBEDO=with_fog(mix(vec3(0.045,0.048,0.045)*sky_mul,vec3(0.075,0.095,0.04)+sun_col.rgb*0.05,day)+vec3(0.10,0.11,0.12)*flash,wp,CAMERA_POSITION_WORLD); }
