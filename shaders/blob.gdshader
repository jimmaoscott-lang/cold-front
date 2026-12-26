shader_type spatial;
render_mode unshaded, depth_draw_never, blend_mix;
uniform vec4 col : source_color = vec4(0.0,0.0,0.0,0.6);
void fragment(){ float r=length(UV*2.0-1.0); ALBEDO=col.rgb; ALPHA=col.a*pow(max(1.0-r,0.0),1.3); }
