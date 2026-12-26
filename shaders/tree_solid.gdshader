shader_type spatial;
render_mode unshaded;
#include "fog.gdshaderinc"
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ ALBEDO=with_fog(vec3(0.07,0.075,0.08)+vec3(0.1)*flash,wp,CAMERA_POSITION_WORLD); }
