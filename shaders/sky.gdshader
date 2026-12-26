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
	ALBEDO=c;
}
