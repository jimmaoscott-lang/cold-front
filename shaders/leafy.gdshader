shader_type spatial;
render_mode unshaded, cull_disabled;
#include "fog.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap;
varying vec3 wp; varying vec2 u; varying vec2 l; varying float tone;
void vertex(){
	vec3 c=MODEL_MATRIX[3].xyz; vec3 cam=INV_VIEW_MATRIX[3].xyz; vec3 f=cam-c; f.y=0.0; f=normalize(f); vec3 s=vec3(f.z,0.0,-f.x); float h=8.0+INSTANCE_CUSTOM.x*5.0; float fl=INSTANCE_CUSTOM.z>0.5?-1.0:1.0;
	l=VERTEX.xy; float sw=(VERTEX.y+0.5); wp=c+s*(VERTEX.x*h+sin(TIME*0.9+c.x)*0.10*sw)+vec3(0.0,sw*h-0.05,0.0); tone=INSTANCE_CUSTOM.x;
	u=vec2((VERTEX.x*fl+0.5+floor(INSTANCE_CUSTOM.y*3.0))/3.0,0.5-VERTEX.y); POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(wp,1.0);
}
void fragment(){ vec4 t=texture(tex,u); if(t.a<0.40) discard; vec3 cam=CAMERA_POSITION_WORLD; vec3 V=normalize(wp-cam); vec3 a=t.rgb*mix(vec3(0.80,0.74,0.70),vec3(0.98,0.80,0.62),tone); vec3 sr=normalize(cross(V,vec3(0.0,1.0,0.0))); float side=dot(sun_dir,sr)*l.x*2.0+sun_dir.y*l.y*1.6; float bk=max(dot(V,sun_dir),0.0);
	vec3 c=a*vec3(0.75,0.85,1.0)*sky_mul*(0.65+0.5*(l.y+0.5))+a*sun_col.rgb*day*(1.7*clamp(0.55+side,0.0,1.0)*(1.0-0.55*bk)+0.7*pow(bk,6.0)); ALBEDO=with_fog(c,wp,cam); }
