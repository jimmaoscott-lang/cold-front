shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// The outside world as seen through a wet windshield, with wipers.
uniform sampler2D world : source_color, filter_linear, repeat_disable;
uniform float t = 0.0;
uniform float wet = 1.0;
uniform float detail = 1.0;
uniform float wipers = 1.0;
varying vec3 dir;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
void vertex(){ POSITION=vec4(VERTEX.xy*2.0,0.0,1.0); { vec4 fz=PROJECTION_MATRIX*vec4(0.0,0.0,-19.5,1.0); POSITION.z=fz.z/fz.w*POSITION.w; } vec4 v=INV_PROJECTION_MATRIX*vec4(VERTEX.xy*2.0,1.0,1.0); dir=mat3(INV_VIEW_MATRIX)*(v.xyz/v.w); }
const float W=2.7; const float A=0.92;
float since(vec2 g, vec2 piv, out float blade, float r0, float r1){
	vec2 d=g-piv; float r=length(d); float a=atan(d.x,d.y); float s=mod(t,1000.0)*W; float cur=A*sin(s);
	blade=0.0; if(r>r0*0.2&&r<r1) blade=1.0-smoothstep(0.0055,0.0085,abs(a-cur)*r); 
	if(abs(a)>=A||r<r0||r>r1) return 50.0; float ph=asin(a/A); float k=6.2831853;
	return min(mod(s-ph,k),mod(s-3.14159265+ph,k))/W;
}
vec3 drops(vec2 g, float sc, float age, float sd, float cover, vec2 flow){
	vec2 p=g*sc+flow*floor(1.0)*0.0; vec2 i=floor(p); vec3 o=vec3(0.0);
	float h=h1(i+sd); vec2 c=vec2(h1(i+sd+3.1),h1(i+sd+8.7))*0.56+0.22; float born=h1(i+sd+floor((t+h*3.0)/3.0)*1.7);
	float vis=step(1.0-cover,born)*step(h*0.75,age); vec2 q=(p-i-c)*vec2(1.0,0.86+0.3*h); float R=0.09+0.15*h*h; float r=length(q)/R;
	if(r<1.0) o=vec3(q/R,vis*(1.0-smoothstep(0.82,1.0,r))); return o;
}
void fragment(){
	// where this pixel's view ray meets the sloped windshield
	vec3 d=normalize(dir); vec3 P0=vec3(0.0,-0.27,-0.90); vec3 N=normalize(vec3(0.0,0.32,-0.62)); float k=dot(P0,N)/dot(d,N); vec2 g=vec2(0.0); 
	vec3 h=d*k; g=vec2(h.x,(h.y+0.27)*1.13);
	float b1,b2; float s=min(since(g,vec2(0.02,-0.03),b1,0.07,0.46),since(g,vec2(0.98,-0.03),b2,0.07,0.46)); float bl=max(b1,b2);
	float ok=step(0.0,k); vec2 n=vec2(0.0); float m=0.0;
	vec3 a=drops(g,34.0,s,1.0,0.62*wet,vec2(0.0)); n+=a.xy*a.z; m=max(m,a.z);
	if(detail>0.5){ a=drops(g+0.31,62.0,s*1.3,5.0,0.55*wet,vec2(0.0)); n+=a.xy*a.z*(1.0-m); m=max(m,a.z);
		a=drops(g+0.77,17.0,s*0.55,9.0,0.30*wet,vec2(0.0)); if(a.z>m){ n=a.xy*a.z; m=a.z; } }
	// thin smear right behind the blade
	float sm=exp(-s*9.0)*wet; vec2 uv=SCREEN_UV; uv+=vec2(sin(g.y*240.0),cos(g.x*200.0))*0.0016*sm;
	vec3 c=texture(world,uv).rgb;
	if(m>0.01&&ok>0.5){ vec2 u2=uv-n*vec2(0.075,0.12); vec3 l=texture(world,clamp(u2,0.0,1.0)).rgb; float rim=length(n); l=l*(1.12-0.55*rim*rim)+vec3(0.10,0.12,0.15)*smoothstep(0.75,0.2,length(n-vec2(-0.35,0.45)))*0.35; c=mix(c,l,m*0.93); }
	c=mix(c,vec3(0.012,0.013,0.015),bl*ok*wipers);
	vec2 v=SCREEN_UV-0.5; c*=1.0-dot(v,v)*0.75; c+=(h1(SCREEN_UV*vec2(917.0,523.0)+fract(t))-0.5)*0.012;
	c=mix(vec3(dot(c,vec3(0.3,0.55,0.15))),c,1.12); ALBEDO=max(c,vec3(0.0));
}
