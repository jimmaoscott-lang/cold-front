shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
// Pulsing ring that draws the eye to a spot on the map.
uniform float on = 0.0;
void fragment(){ float r=length(UV*2.0-1.0); float p=fract(TIME*0.9); float a=smoothstep(0.05,0.0,abs(r-0.42))+smoothstep(0.05,0.0,abs(r-(0.42+0.52*p)))*(1.0-p); ALBEDO=vec3(1.0,0.82,0.38)*a*on; }
