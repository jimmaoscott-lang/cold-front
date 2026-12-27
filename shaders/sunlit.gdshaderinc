// Real sun with real shadows. The sky part goes in EMISSION, the sun part is added in light().
#include "fog.gdshaderinc"
float clear_air(vec3 p, vec3 cam){ return with_fog(vec3(1.0),p,cam).g-with_fog(vec3(0.0),p,cam).g; }
vec3 sky_light(vec3 n){ float up=n.y*0.5+0.5; vec3 g=mix(vec3(0.30,0.27,0.24),vec3(0.62,0.74,0.96),smoothstep(0.0,1.0,up)); return g*sky_mul; }
vec3 turf(vec2 p, sampler2D grass, sampler2D dirt, sampler2D noise_t){
	vec3 g=texture(grass,p*0.42).rgb, d=texture(dirt,p*0.23).rgb; float m=texture(noise_t,p*0.021).g*0.65+texture(noise_t,p*0.13).b*0.35;
	g=mix(vec3(dot(g,vec3(0.35,0.5,0.15))),g,0.62)*vec3(0.86,0.72,0.56); d=mix(vec3(dot(d,vec3(0.35,0.5,0.15))),d,0.35)*vec3(0.95,0.80,0.62);
	return mix(d*0.62,g*1.0,smoothstep(0.36,0.58,m));
}
