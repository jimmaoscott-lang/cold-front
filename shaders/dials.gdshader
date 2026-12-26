shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float roll=0.0; uniform float pitch=0.0; uniform vec3 outside=vec3(0.3);
void fragment(){
	vec2 u=UV; vec2 cell=floor(u*4.0);
	if(cell.x==1.0&&cell.y==3.0){ vec2 c=(cell+0.5)/4.0; vec2 p=u-c; p=mat2(vec2(cos(roll),sin(roll)),vec2(-sin(roll),cos(roll)))*p; p.y+=pitch; p=p/max(1.0,length(p)/0.121); u=c+p; }
	vec3 t=texture(tex,u).rgb; vec2 q=fract(UV*4.0)-0.5;
	float gl=smoothstep(0.10,0.0,abs(q.x*0.6+q.y+0.27))*0.05; 
	ALBEDO=t*vec3(1.0,0.96,0.86)*0.95+gl*outside+vec3(0.012,0.006,0.004)*smoothstep(0.3,0.5,length(q));
}
