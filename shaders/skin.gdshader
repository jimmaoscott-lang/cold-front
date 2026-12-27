shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
#include "sunlit.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0);
uniform int kind = 0;            // 0 cloth and skin, 1 hair cards, 2 hat or skirt cloth
uniform float glow = 0.0;        // light through skin and hair edges
varying vec3 wp; varying float hgt;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; hgt=wp.y-MODEL_MATRIX[3].y; }
void fragment(){
	vec3 a; if(kind==2){ vec2 q=UV*90.0; a=tint*(0.86+0.10*sin(q.x*6.0)*sin(q.y*6.0)+0.12*hash(floor(q*2.0))); }
	else { vec4 t=texture(tex,UV); if(kind==1&&t.a<0.42) discard; a=t.rgb*tint; }
	vec3 n=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz); vec3 cam=CAMERA_POSITION_WORLD; vec3 V=normalize(cam-wp); float clr=clear_air(wp,cam);
	float ao=mix(0.42,1.0,smoothstep(-0.05,0.75,hgt)); float rim=pow(1.0-max(dot(n,V),0.0),3.2);
	vec3 c=a*sky_light(n)*ao*1.12; c+=sun_col.rgb*day*rim*(0.10+0.55*pow(max(dot(-V,sun_dir),0.0),1.5))*(0.35+a)*ao; c+=fog_col.rgb*0.22*(1.0-day)*rim;
	c+=a*sun_col.rgb*day*0.34*ao*clamp(0.55-0.45*dot(n,sun_dir)+0.25*max(-n.y,0.0),0.0,1.0);   // sunlight bounced back from the ground and walls
	ALBEDO=a*clr; EMISSION=with_fog(c,wp,cam); ROUGHNESS=1.0;
}
void light(){ float d=dot(NORMAL,LIGHT); float w=clamp((d+0.18)/1.18,0.0,1.0); vec3 k=mix(vec3(w),vec3(clamp((d+0.42)/1.42,0.0,1.0),w,w*w),0.35); DIFFUSE_LIGHT+=k*ATTENUATION*LIGHT_COLOR/PI; }
