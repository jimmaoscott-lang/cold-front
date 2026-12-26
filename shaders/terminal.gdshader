shader_type spatial;
render_mode unshaded, cull_disabled;
#include "fog.gdshaderinc"
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	float k=COLOR.r; vec3 c; vec4 n=texture(noise,wp.xy*0.03+wp.z*0.02); vec2 u=UV;
	if(k<0.12){ // lit hangar wall under the canopy
		vec2 g=fract(u*vec2(6.0,3.0)); float fr=step(0.06,g.x)*step(0.08,g.y); float bay=hash(vec2(floor(u.x),3.0));
		c=vec3(1.0,0.72,0.40)*(0.25+0.85*bay)*fr*(0.55+0.5*u.y); c+=vec3(0.05);
	} else if(k<0.37){ c=vec3(0.10,0.115,0.14)*(0.7+0.5*n.g); }
	else if(k<0.62){ float l=exp(-pow((fract(u.x*2.0)-0.5)*5.0,2.0))*exp(-pow((u.y-0.6)*3.0,2.0)); c=vec3(0.42,0.31,0.19)*(0.35+l*1.6)*(0.7+0.5*n.g); }
	else { vec2 g=fract(u*vec2(5.0,3.0)); vec2 id=floor(u*vec2(5.0,3.0)); float w=step(0.25,g.x)*step(g.x,0.75)*step(0.2,g.y)*step(g.y,0.8); c=vec3(0.17,0.17,0.165)*(0.7+0.5*n.g); c=mix(c,hash(id+7.0)>0.62?vec3(0.95,0.66,0.34):vec3(0.03,0.035,0.045),w); }
	c=mix(c*mix(vec3(1.0),sky_mul,0.5),vec3(0.42,0.38,0.31)*(0.7+0.5*n.g)*(0.55+0.5*sky_mul),day*0.8);
	ALBEDO=with_fog(c,wp,CAMERA_POSITION_WORLD);
}
