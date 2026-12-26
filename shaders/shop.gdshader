shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 col : source_color = vec4(1.0,0.7,0.36,1.0); uniform float on = 1.0; uniform vec2 panes = vec2(3.0,1.0);
void fragment(){ vec2 g=abs(fract(UV*panes)-0.5); float fr=step(max(g.x,g.y*0.98),0.465); float sh=0.0; for(int i=0;i<3;i++){ float y=0.30+float(i)*0.21; sh+=smoothstep(0.018,0.0,abs(UV.y-y))*0.8+step(abs(UV.y-y+0.045),0.032)*step(0.35,fract(UV.x*14.0+float(i)*0.3))*0.5; } vec3 c=col.rgb*(0.75+0.5*(1.0-UV.y))*(1.0-0.55*min(sh,1.0)); ALBEDO=mix(vec3(0.035,0.03,0.028),mix(vec3(0.02,0.025,0.035),c,on),fr); }
