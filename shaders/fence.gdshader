shader_type spatial;
render_mode unshaded, cull_disabled;
#include "fog.gdshaderinc"
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ vec2 p=vec2(wp.x,wp.y)*9.0; vec2 q=abs(fract(vec2(p.x+p.y,p.x-p.y)*0.5)-0.5); float w=fwidth(p.x)*0.7; float a=1.0-smoothstep(0.03,0.05+w,min(q.x,q.y)); ALPHA=a*0.75/(1.0+w*3.0); ALBEDO=with_fog(vec3(0.16,0.15,0.14)+sun_col.rgb*day*0.10,wp,CAMERA_POSITION_WORLD); }
