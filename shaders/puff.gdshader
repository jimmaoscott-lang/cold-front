shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
#include "fog.gdshaderinc"
uniform sampler2D tex : filter_linear_mipmap;
uniform float amount = 1.0;
varying float al; varying vec2 u; varying float shade;
void vertex(){
	vec3 cam=INV_VIEW_MATRIX[3].xyz; vec3 b=MODEL_MATRIX[3].xyz; vec3 box=vec3(150.0,80.0,300.0);
	vec3 r=mod(b-cam,box)-vec3(75.0,40.0,290.0); vec3 c=cam+r;
	float a=INSTANCE_CUSTOM.x*6.28; float s=INSTANCE_CUSTOM.y*34.0+22.0; vec2 q=VERTEX.xy; vec2 o=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*q*s;
	vec4 vp=VIEW_MATRIX*vec4(c,1.0); float d=-vp.z; vp.xy+=o*vec2(1.5,0.8); POSITION=PROJECTION_MATRIX*vp;
	al=smoothstep(6.0,38.0,d)*smoothstep(290.0,170.0,d)*0.62; shade=INSTANCE_CUSTOM.z*0.5+0.75+exp(-d*0.02)*0.5;
	float k=floor(INSTANCE_CUSTOM.w*4.0); u=(q+0.5+vec2(mod(k,2.0),floor(k*0.5)))*0.5;
}
void fragment(){ ALBEDO=(fog_col.rgb*shade*vec3(1.05,1.05,1.0)+vec3(0.5,0.55,0.6)*flash*0.8); ALPHA=texture(tex,u).a*al*amount; }
