shader_type spatial;
render_mode unshaded, cull_disabled;
// Bare-metal C-54. Reflections come from the painted sky, so it is cheap on a Chromebook.
global uniform vec4 fog_col : source_color;
global uniform float fog_dens;
uniform sampler2D sky : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform sampler2D star : source_color, filter_linear_mipmap;
uniform vec3 moon = vec3(0.52,0.42,-0.744);
uniform float ground = 0.0;
uniform vec4 key : source_color = vec4(0.63,0.68,0.75,1.0);
uniform float door = 0.0;
uniform float expo = 1.0;
varying vec3 op; varying vec3 wn; varying vec3 wp; varying vec3 on;
void vertex(){ op=VERTEX; on=NORMAL; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
vec3 sk(vec3 d,float l){ vec2 u=vec2(atan(d.x,-d.z)/6.2831853,0.5-asin(clamp(d.y,-1.0,1.0))/3.14159265); vec3 c=textureLod(sky,u,l).rgb; c*=expo; float m=dot(c,vec3(0.3,0.55,0.15)); return mix(vec3(m),c,0.6)*(0.22+m*1.35)*1.2; }
void fragment(){
	vec3 V=normalize(CAMERA_POSITION_WORLD-wp); vec3 n=normalize(wn); if(dot(n,V)<0.0) n=-n;
	if(door>0.5 && op.x<0.0 && op.z>2.9 && op.z<5.5 && op.y>-0.78 && op.y<1.02) discard;
	if(!FRONT_FACING && door>0.5){ float rib=smoothstep(0.42,0.5,abs(fract(op.z*1.6)-0.5)); ALBEDO=mix(vec3(0.34,0.25,0.13),vec3(0.15,0.11,0.06),rib)*(0.55+0.6*smoothstep(-1.2,1.2,op.y))*exp(-abs(op.z-4.2)*0.16); }
	else {
	bool fus=abs(op.x)<1.75 && abs(on.x)+abs(on.y)>0.3; vec3 col;
	vec2 pq = abs(op.x)>1.75 ? vec2(op.x,op.z) : vec2(op.z,atan(op.y,op.x)*1.6);
	vec2 cell=vec2(1.15,0.82); vec2 g=abs(fract(pq/cell)-0.5)*cell; float dd=length(CAMERA_POSITION_WORLD-wp); float w=0.012+dd*0.0006;
	float line=1.0-smoothstep(w*0.4,w,0.5*min(cell.x,cell.y)*0.0+min(cell.x*0.5-g.x,cell.y*0.5-g.y)); line/=1.0+dd*0.018;
	float pv=fract(sin(dot(floor(pq/cell),vec2(12.9,78.2)))*43758.5);
	vec4 ns=texture(noise,pq*0.09), nf=texture(noise,pq*vec2(0.25,0.9));
	n=normalize(n+(vec3(pv,fract(pv*7.0),fract(pv*13.0))-0.5)*0.035+(nf.rgb-0.5)*0.05);
	vec3 R=reflect(-V,n); float nm=max(dot(n,moon),0.0);
	vec3 metal=sk(R,3.2)*0.72+sk(R,6.0)*0.25; float sp=pow(max(dot(R,moon),0.0),60.0);
	col=metal*vec3(0.92,0.95,1.0)*(0.72+0.25*pv+0.25*ns.g)+key.rgb*key.rgb*nm*0.42+vec3(1.0,1.02,1.08)*sp*0.9+vec3(0.012,0.016,0.025);
	col*=1.0-0.55*line; col*=0.82+0.3*nf.g;
	// oil and exhaust streaks behind the engines
	float ex=max(exp(-pow((abs(op.x)-4.75)/0.42,2.0)),exp(-pow((abs(op.x)-9.6)/0.42,2.0)))*smoothstep(-4.0,1.5,op.z)*(1.0-smoothstep(1.5,5.0,op.z)); col*=1.0-0.55*ex*nf.b*1.4;
	// anti-glare panel on the nose
	if(op.z<-13.0 && op.z>-14.0 && on.y>0.6) col=vec3(0.022,0.026,0.024)+sk(R,6.0)*0.05;
	// insignia: fuselage sides and left wing top
	vec2 s=vec2(-1.0); if(abs(on.x)>0.5&&abs(op.x)<1.7) s=vec2((op.z-6.6)/3.0*(on.x>0.0?-1.0:1.0)+0.5,0.5-(op.y-0.35)/1.5);
	if(op.x<-9.0&&on.y>0.4) s=vec2((op.x+13.2)/5.2+0.5,(op.z+0.1)/2.6+0.5);
	if(s.x>0.0&&s.x<1.0&&s.y>0.0&&s.y<1.0){ vec4 t=texture(star,s); col=mix(col,t.rgb*(0.10+0.35*nm+dot(metal,vec3(0.33))*1.2),t.a*0.93); }
	// windshield
	if(op.z<-10.7&&op.z>-12.95&&op.y>0.98&&op.y<1.40&&abs(op.x)>0.05){ float e=abs(op.x)>0.6?fract((op.z+13.0)/0.78):0.5; if(e>0.09&&e<0.91) col=vec3(0.010,0.012,0.016)+sk(R,2.0)*0.45+vec3(0.022,0.010,0.006); }
	if(COLOR.r>0.9) col=vec3(0.012,0.014,0.018)+sk(R,1.5)*0.6+vec3(0.022,0.010,0.006);
	else if(COLOR.r>0.1) col=vec3(0.9,0.56,0.24)*0.55+sk(R,2.0)*0.2;
	if(COLOR.g>0.5) col=vec3(0.02)+metal*0.12;
	if(ground>0.5){ float d=length(wp-CAMERA_POSITION_WORLD); col=mix(col*0.9+vec3(0.05),fog_col.rgb,1.0-exp(-d*fog_dens)); }
	ALBEDO=col;
	}
}
