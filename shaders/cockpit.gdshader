shader_type spatial;
render_mode unshaded, cull_disabled;
// Light was calculated ahead of time in Blender and stored in two pictures:
// lamp = the cockpit's own lamps, day = light coming in the windows.
uniform sampler2D lamp : filter_linear_mipmap_anisotropic;
uniform sampler2D day : filter_linear_mipmap_anisotropic;
uniform vec3 outside = vec3(0.3,0.36,0.45);
uniform float lamps = 1.0;
void fragment(){ vec3 a=texture(lamp,UV).rgb; vec3 b=texture(day,UV).rgb; a*=a; b*=b; float k=0.5+0.5*dot(NORMAL,normalize(vec3(-0.3,0.5,0.8)));
	vec3 c=a*lamps*0.85+(b*1.15+vec3(0.026,0.029,0.027)*(0.25+k))*outside; ALBEDO=c/(1.0+c*0.35); }
