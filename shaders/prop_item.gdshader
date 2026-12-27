shader_type spatial;
render_mode unshaded, cull_disabled;
#include "fog.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float hi = 0.0;     // highlight while the word is spoken
uniform float cell = 0.0;   // 0 coal, 1 flour, 2 medicine, 3 plain (parachute)
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec3 n=normalize(wn); vec3 V=normalize(CAMERA_POSITION_WORLD-wp); if(dot(n,V)<0.0) n=-n;
	vec3 a; if(cell>2.5) a=COLOR.r<0.4?vec3(0.86,0.85,0.80):vec3(0.30,0.17,0.07); else a=texture(tex,vec2((cell+clamp(UV.x,0.02,0.98))/3.0,UV.y)).rgb;
	if(COLOR.r>0.5&&COLOR.r<0.8) a=vec3(0.40,0.27,0.13);
	float d=dot(n,sun_dir);
	vec3 c=a*mix(vec3(0.34,0.30,0.27),vec3(0.70,0.80,0.98),n.y*0.5+0.5)*sky_mul*COLOR.g+a*sun_col.rgb*day*1.5*max(d,0.0)*mix(0.6,1.0,COLOR.g);
	if(cell>2.5) c+=a*sun_col.rgb*day*0.55*max(-d,0.0);   // light glowing through the cloth
	c+=(a*1.7+vec3(0.16,0.12,0.045))*hi*(0.75+0.25*sin(TIME*6.0));
	ALBEDO=with_fog(c,wp,CAMERA_POSITION_WORLD);
}
