shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : filter_linear_mipmap_anisotropic;
void fragment(){ vec3 c=texture(tex,UV).rgb; c=c*c*1.8*1.1; c=mix(vec3(dot(c,vec3(0.35,0.5,0.15))),c,0.6); ALBEDO=c/(1.0+c*0.35); }
