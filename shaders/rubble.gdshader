shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
#include "sunlit.gdshaderinc"
uniform sampler2D grass : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D stone : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
varying vec3 wp; varying vec3 lp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; lp=VERTEX; }
vec3 tri(sampler2D s, vec3 p, vec3 w){ return texture(s,p.zy).rgb*w.x+texture(s,p.xz).rgb*w.y+texture(s,p.xy).rgb*w.z; }
void fragment(){
	float k=COLOR.r, r=COLOR.g, ao=COLOR.b; vec3 n=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz); vec3 a; vec3 cam=CAMERA_POSITION_WORLD;
	vec3 w=pow(abs(n),vec3(4.0)); w/=w.x+w.y+w.z; float grit=dot(tri(stone,lp*1.9+r*9.0,w),vec3(0.333))/0.27; float fine=dot(tri(stone,lp*0.8+r*5.0,w),vec3(0.333))/0.27;
	if(k<0.1){
		vec3 t=turf(wp.xz,grass,dirt,noise); vec3 m=texture(dirt,wp.xz*0.55).rgb; m=mix(vec3(dot(m,vec3(0.4,0.5,0.1))),m,0.25)*vec3(0.74,0.58,0.45); m*=mix(vec3(1.0),vec3(1.12,0.86,0.72),texture(noise,wp.xz*0.11).g);
		a=mix(t,m,smoothstep(0.10,0.42,lp.y+0.25*(texture(noise,wp.xz*0.09).g-0.5)));
		vec3 q=texture(dirt_n,wp.xz*0.55).xyz*2.0-1.0; n=normalize(n+vec3(q.x,0.0,-q.y)*0.75);
	} else if(k<0.3){ a=mix(vec3(0.40,0.165,0.105),vec3(0.25,0.115,0.085),fract(r*7.7)); a=mix(a,vec3(0.36,0.26,0.19),step(0.86,fract(r*13.1))); a*=0.72+0.55*fract(r*3.3); a=mix(a*grit,vec3(0.36,0.33,0.29)*fine,0.55*smoothstep(0.80,1.10,fine)*step(0.35,fract(r*5.9))); a=mix(a,vec3(0.27,0.225,0.18),0.38*smoothstep(0.35,1.0,n.y)); }
	else if(k<0.5){ a=vec3(0.225,0.205,0.18)*mix(0.7,1.1,r)*grit*fine; }
	else if(k<0.7){ float g=0.75+0.35*sin((lp.x+lp.z)*36.0+fine*16.0+r*30.0); a=mix(vec3(0.155,0.105,0.068),vec3(0.24,0.205,0.165),r)*g*fine; }
	else { a=mix(vec3(0.17,0.075,0.040),vec3(0.10,0.085,0.075),clamp(fine-0.5,0.0,1.0))*grit; }
	float o=mix(0.16,1.0,pow(ao,0.85)); vec3 V=normalize(cam-wp); vec3 c=a*sky_light(n)*o*1.15; c+=a*sun_col.rgb*day*0.10*o;   // light bounced off sunny brick
	float clr=clear_air(wp,cam); NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz); ALBEDO=a*clr*mix(0.55,1.0,ao); EMISSION=with_fog(c,wp,cam); ROUGHNESS=1.0;
}
void light(){ DIFFUSE_LIGHT+=max(dot(NORMAL,LIGHT),0.0)*ATTENUATION*LIGHT_COLOR/PI; }
