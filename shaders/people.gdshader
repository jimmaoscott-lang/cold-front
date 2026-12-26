shader_type spatial;
render_mode unshaded, cull_disabled;
#include "fog.gdshaderinc"
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec3 n=normalize(wn); vec3 V=normalize(CAMERA_POSITION_WORLD-wp); vec3 a=COLOR.rgb;
	float up=n.y*0.5+0.5; float ao=mix(0.55,1.0,smoothstep(0.0,1.0,wp.y));
	vec3 c=a*mix(vec3(0.30,0.27,0.25),vec3(0.75,0.85,1.0),up)*sky_mul*ao;
	c+=a*sun_col.rgb*day*1.5*max(dot(n,sun_dir),0.0);
	c+=(sun_col.rgb*day*0.55*max(dot(n,sun_dir)+0.5,0.0)+fog_col.rgb*0.30*(1.0-day))*pow(1.0-max(dot(n,V),0.0),3.0);
	ALBEDO=with_fog(c,wp,CAMERA_POSITION_WORLD);
}
