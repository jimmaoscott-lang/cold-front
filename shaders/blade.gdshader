shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled, skip_vertex_transform;
#include "sunlit.gdshaderinc"
varying vec3 wp; varying float r;
void vertex(){ vec4 p=MODEL_MATRIX*vec4(VERTEX,1.0); float h=UV.y; p.xz+=vec2(sin(TIME*1.7+p.x*0.7+p.z*0.4),cos(TIME*1.3+p.x*0.3))*0.045*h*h; wp=p.xyz; r=INSTANCE_CUSTOM.x; VERTEX=(VIEW_MATRIX*p).xyz; NORMAL=(VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz; }
void fragment(){ vec3 a=mix(vec3(0.135,0.155,0.055),vec3(0.31,0.27,0.13),r)*mix(0.35,1.15,UV.y); vec3 cam=CAMERA_POSITION_WORLD; float bk=pow(max(dot(normalize(wp-cam),sun_dir),0.0),2.0); vec3 c=a*sky_light(vec3(0.0,1.0,0.0))+a*sun_col.rgb*day*bk*1.6*UV.y; ALBEDO=a*clear_air(wp,cam); EMISSION=with_fog(c,wp,cam); ROUGHNESS=1.0; }
void light(){ DIFFUSE_LIGHT+=0.75*ATTENUATION*LIGHT_COLOR/PI; }
