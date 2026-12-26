shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D tex : source_color, filter_linear, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float bright = 0.0;
varying vec3 d;
void vertex(){ d=VERTEX; }
void fragment(){
	vec3 v=normalize(d); vec2 u=vec2(atan(v.x,-v.z)/6.2831853,0.5-asin(v.y)/3.14159265);
	// clouds slide slowly backward under the plane
	float below=smoothstep(0.0,-0.35,v.y); vec2 g=v.xz/max(-v.y,0.08); float n=texture(noise,g*0.10+vec2(0.0,-TIME*0.012)).g;
	vec3 c=textureLod(tex,u,0.0).rgb; float l=dot(c,vec3(0.3,0.55,0.15)); c=mix(vec3(l),c,0.62)*(0.22+l*1.35)*1.25; c*=mix(1.0,0.62+0.7*n,below*0.8);
	vec3 dc=textureLod(tex,u,0.0).rgb; dc=dc*dc*1.05+dc*0.14; dc*=mix(1.0,0.93+0.14*n,below*0.6);
	ALBEDO=mix(c,dc,bright);
}
