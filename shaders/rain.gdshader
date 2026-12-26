shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
#include "fog.gdshaderinc"
uniform vec3 vel = vec3(0.0,0.0,-56.0);
varying float al; varying vec2 q;
void vertex(){
	vec3 cam=INV_VIEW_MATRIX[3].xyz; vec3 b=MODEL_MATRIX[3].xyz+vec3(0.0,-9.0*TIME,0.0); vec3 box=vec3(26.0,16.0,44.0);
	vec3 c=cam+mod(b-cam,box)-vec3(13.0,8.0,45.0); vec3 rel=vec3(0.0,-9.0,0.0)-vel; vec3 ax=normalize(rel);
	vec3 side=normalize(cross(ax,c-cam)); q=VERTEX.xy*2.0; float L=length(rel)*0.012+0.02;
	vec3 p=c+ax*q.y*L+side*q.x*0.012; POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.0);
	float d=distance(c,cam); al=smoothstep(3.0,8.0,d)*smoothstep(44.0,18.0,d);
}
void fragment(){ ALBEDO=vec3(0.42,0.44,0.46)*al*(1.0-abs(q.x))*(1.0-abs(q.y))*0.55; }
