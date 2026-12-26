shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
varying float al; varying vec2 q;
void vertex(){ vec3 cam=INV_VIEW_MATRIX[3].xyz; vec3 b=MODEL_MATRIX[3].xyz; float s=INSTANCE_CUSTOM.x; b+=vec3(sin(TIME*0.7+s*20.0)*0.6-TIME*0.5,-TIME*(0.9+s*0.6),cos(TIME*0.6+s*30.0)*0.5); vec3 bx=vec3(26.0,14.0,26.0); vec3 c=cam+mod(b-cam,bx)-bx*0.5; vec4 vp=VIEW_MATRIX*vec4(c,1.0); q=VERTEX.xy*2.0; vp.xy+=q*(0.018+0.022*s); POSITION=PROJECTION_MATRIX*vp; al=smoothstep(0.6,2.0,-vp.z)*smoothstep(14.0,8.0,-vp.z); }
void fragment(){ ALBEDO=vec3(0.62,0.66,0.74); ALPHA=al*smoothstep(1.0,0.3,length(q))*0.85; }
