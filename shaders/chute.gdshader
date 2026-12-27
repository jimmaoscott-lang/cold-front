shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
#include "sunlit.gdshaderinc"
uniform float seed = 0.0;
varying vec3 wp;
void vertex(){ if(COLOR.r<0.2){ vec2 q=UV*2.0-1.0; float e=max(abs(q.x),abs(q.y)); float b=1.0-abs(q.x*q.y); VERTEX.y+=0.012*e*e*b*sin(TIME*9.0+q.x*5.0+q.y*3.0+seed*7.0); } wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	float k=COLOR.r; vec3 a; float thin=0.0; vec3 cam=CAMERA_POSITION_WORLD; vec3 V=normalize(cam-wp);
	if(k<0.2){ vec2 q=abs(UV*2.0-1.0); float e=max(q.x,q.y); float ln=step(0.80,e)*step(e,0.835)+step(0.87,e)*step(e,0.885)+step(0.965,e)*0.4; vec3 lc=mix(vec3(0.16,0.24,0.48),vec3(0.50,0.13,0.12),step(0.5,fract(seed*0.37))); float wv=0.97+0.03*sin(UV.x*420.0)*sin(UV.y*420.0); a=mix(vec3(0.80,0.785,0.74)*wv,lc,clamp(ln,0.0,1.0)*0.85); thin=1.0; }
	else if(k<0.5) a=vec3(0.62,0.58,0.48);
	else if(k<0.85){ vec2 q=UV; a=mix(vec3(0.42,0.15,0.075),vec3(0.30,0.10,0.055),step(0.93,abs(q.y*2.0-1.0))); float bd=step(abs(q.y-0.5),0.21)*step(abs(q.x-0.5),0.36); a=mix(a,vec3(0.78,0.66,0.36),bd*(1.0-step(abs(q.y-0.5),0.17)*step(abs(q.x-0.5),0.34))); float lt=step(abs(q.y-0.5),0.085)*step(abs(q.x-0.5),0.28)*step(0.22,fract(q.x*12.0)); a=mix(a,vec3(0.86,0.80,0.66),lt); }
	else a=vec3(0.74,0.75,0.77);
	vec3 n=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz); float s=step(0.85,k)*pow(max(dot(reflect(-V,n),sun_dir),0.0),30.0);
	vec3 c=a*(sky_light(n)*1.1+0.30*(1.0-thin))+a*sun_col.rgb*day*thin*(0.55+0.55*pow(max(dot(-V,sun_dir),0.0),2.0))*(0.45+0.55*abs(dot(n,sun_dir)))+sun_col.rgb*day*s*2.0;
	ALBEDO=a*clear_air(wp,cam)*mix(1.0,0.6,thin); EMISSION=with_fog(c,wp,cam); ROUGHNESS=1.0;
}
void light(){ DIFFUSE_LIGHT+=max(dot(NORMAL,LIGHT),0.0)*ATTENUATION*LIGHT_COLOR/PI; }
