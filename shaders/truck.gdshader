shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
#include "sunlit.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float lamps = 0.0;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec3 a=texture(tex,UV).rgb; float k=COLOR.r;   // canvas 0, wood .05, rubber .1, tin .2, star .3, paint .4, red .6, lamp .7, glass .9
	vec3 n=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz); vec3 cam=CAMERA_POSITION_WORLD; vec3 V=normalize(cam-wp); vec3 R=reflect(-V,n);
	float fr=pow(1.0-max(dot(n,V),0.0),5.0); float sh=smoothstep(0.15,0.4,k); float gl=step(0.8,k); float lp=step(0.65,k)*step(k,0.75);
	vec3 c=a*sky_light(n)*1.15; vec3 rf=mix(vec3(0.14,0.13,0.11),mix(fog_col.rgb,vec3(0.30,0.42,0.62),smoothstep(0.1,0.8,R.y)),smoothstep(-0.12,0.10,R.y))*sky_mul;
	c+=rf*(sh*(0.035+0.42*fr)+gl*(0.16+0.7*fr)+lp*0.35); float s=max(dot(R,sun_dir),0.0); c+=sun_col.rgb*day*(sh*(0.22*pow(s,22.0))+(gl+lp)*2.2*pow(s,260.0));
	c+=vec3(1.0,0.88,0.62)*lp*lamps; float clr=clear_air(wp,cam); ALBEDO=a*clr; EMISSION=with_fog(c,wp,cam); ROUGHNESS=1.0;
}
void light(){ DIFFUSE_LIGHT+=max(dot(NORMAL,LIGHT),0.0)*ATTENUATION*LIGHT_COLOR/PI; }
