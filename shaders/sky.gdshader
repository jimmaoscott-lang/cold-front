shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "fog.gdshaderinc"
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
varying vec3 d;
void vertex(){ d=VERTEX; POSITION=PROJECTION_MATRIX*vec4(mat3(VIEW_MATRIX)*VERTEX,1.0); { vec4 fz=PROJECTION_MATRIX*vec4(0.0,0.0,-8900.0,1.0); POSITION.z=fz.z/fz.w*POSITION.w; } }
void fragment(){
	vec3 v=normalize(d); vec3 c=fog_tint(v,CAMERA_POSITION_WORLD);
	vec2 u=v.xz/max(v.y,0.06)*0.09+CAMERA_POSITION_WORLD.xz*0.0004; float n=texture(noise,u).g*0.6+texture(noise,u*2.7).b*0.4;
	c*=1.0+(n-0.5)*0.55*smoothstep(0.02,0.28,v.y)*(1.0-cloud);
	if(day>0.0){
		float h=max(v.y,0.0); float mu=max(dot(v,sun_dir),0.0); vec3 s=mix(fog_col.rgb*1.05,vec3(0.16,0.30,0.55),smoothstep(0.0,0.55,h));
		s+=sun_col.rgb*(0.55*pow(mu,6.0)*(1.0-h)+1.6*pow(mu,420.0)+0.35*pow(mu,40.0));
		float w=smoothstep(0.52,0.78,texture(noise,u*vec2(0.55,1.1)).g*0.62+texture(noise,u*1.9).b*0.38)*smoothstep(0.03,0.2,v.y); s=mix(s,mix(vec3(0.80,0.80,0.84),sun_col.rgb*1.05,0.35+0.5*pow(mu,3.0)),w*0.75);
		c=mix(c,s,day);
	}
	ALBEDO=c;
}
