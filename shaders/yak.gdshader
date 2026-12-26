shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sky : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 sun = vec3(0.62,0.42,-0.66);
varying vec3 op; varying vec3 wn; varying vec3 wp; varying vec3 on;
void vertex(){ op=VERTEX; on=NORMAL; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
vec3 sk(vec3 d,float l){ vec2 u=vec2(atan(d.x,-d.z)/6.2831853,0.5-asin(clamp(d.y,-1.0,1.0))/3.14159265); return textureLod(sky,u,l).rgb; }
float star(vec2 p,float r){ float a=atan(p.x,p.y); float k=6.2831853/5.0; a=mod(a+k*0.5,k)-k*0.5; p=length(p)*vec2(cos(a),abs(sin(a))); vec2 A=vec2(r,0.0),B=r*0.40*vec2(cos(k*0.5),sin(k*0.5)); vec2 e=B-A,w=p-A; return e.x*w.y-e.y*w.x; }
void fragment(){
	vec3 V=normalize(CAMERA_POSITION_WORLD-wp); vec3 n=normalize(wn); if(dot(n,V)<0.0) n=-n; vec3 R=reflect(-V,n);
	vec4 ns=texture(noise,op.xz*0.11); float top=smoothstep(-0.35,0.05,on.y+0.12*(ns.g-0.5));
	vec3 a=mix(vec3(0.34,0.47,0.56),mix(vec3(0.17,0.20,0.17),vec3(0.27,0.29,0.28),smoothstep(0.46,0.54,texture(noise,op.xz*0.05+op.y*0.04).g)),top);
	vec2 g=abs(fract(op.xz*vec2(1.1,1.4))-0.5); a*=1.0-0.35*smoothstep(0.485,0.497,max(g.x,g.y)); a*=0.85+0.25*ns.b;
	a=mix(a,vec3(0.45,0.03,0.025),step(op.z,-4.21));
	vec2 s=vec2(9.0); float r=0.42;
	if(abs(on.y)>0.6&&abs(op.x)>2.0&&abs(op.z)<2.0){ s=vec2(abs(op.x)-3.5,-op.z-0.35); r=0.52; } else if(abs(on.x)>0.5&&op.z>1.0){ s=op.z<2.6?vec2(op.z-1.75,op.y-0.10):vec2(op.z-3.62,op.y-0.85); r=op.z<2.6?0.30:0.32; }
	if(length(s)<1.0){ float q=star(s,r); float w=star(s,r*1.22); a=mix(a,vec3(0.85),step(0.0,-w)*0.9); a=mix(a,vec3(0.62,0.035,0.03),step(0.0,-q)); }
	vec3 c=a*(mix(vec3(0.34,0.36,0.32),vec3(0.55,0.68,0.88),n.y*0.5+0.5)*0.85+vec3(1.25,1.12,0.92)*max(dot(n,sun),0.0));
	c+=sk(R,3.5)*(0.05+0.35*pow(1.0-max(dot(n,V),0.0),4.0))+vec3(1.0,0.95,0.85)*pow(max(dot(R,sun),0.0),70.0)*0.6;
	if(COLOR.r>0.9) c=vec3(0.03,0.04,0.05)+sk(R,1.0)*0.75; else if(COLOR.r>0.4) c=vec3(0.42,0.04,0.03)*(0.4+max(dot(n,sun),0.0));
	float d=length(wp-CAMERA_POSITION_WORLD); ALBEDO=mix(c,vec3(0.70,0.77,0.85),1.0-exp(-d/5200.0));
}
