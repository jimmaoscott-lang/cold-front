shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform float bar=0.0;
void fragment(){ if(bar>0.5){ ALBEDO=vec3(1.0,0.86,0.55); ALPHA=1.0; } else { vec4 t=texture(tex,(vec2(2.0,3.0)+UV)/4.0); ALBEDO=vec3(1.0,0.92,0.72); ALPHA=t.a; } }
