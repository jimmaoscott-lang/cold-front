shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform float ph=0.0;
void fragment(){ vec2 q=UV*2.0-1.0; float r=length(q); float a=atan(q.y,q.x); float b=pow(abs(sin(a*1.5+TIME*7.0+ph)),10.0); float tip=smoothstep(0.90,0.93,r)*(1.0-smoothstep(0.97,1.0,r));
	ALBEDO=mix(vec3(0.10,0.12,0.15),vec3(0.55,0.42,0.12),tip); ALPHA=(0.10+0.16*b+0.12*tip)*(1.0-smoothstep(0.97,1.0,r))*smoothstep(0.08,0.2,r); }
