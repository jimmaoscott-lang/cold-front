shader_type spatial;
render_mode unshaded;
#include "sunlit.gdshaderinc"
uniform sampler2D grass : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 light_dir = vec3(0.0,-0.06,-1.0);
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
float bx(vec2 p, vec2 c, vec2 h, float aa){ vec2 d=abs(p-c)-h; return 1.0-smoothstep(-aa,aa,max(d.x,d.y)); }
void fragment(){
	vec2 p=wp.xz; vec3 cam=CAMERA_POSITION_WORLD; float dist=length(wp-cam); float aa=0.03+dist*0.0022;
	vec4 a=texture(noise,p*0.0041), b=texture(noise,p*0.031), c=texture(noise,p*0.23);
	vec3 alb; float wet;
	if(p.y>300.0){ // city streets
		alb=vec3(0.085,0.085,0.09)*(0.6+0.7*b.g)*(0.8+0.4*c.g); wet=smoothstep(0.38,0.62,b.b); alb*=mix(1.0,dot(texture(stone,p*0.33).rgb,vec3(0.333))/0.16,smoothstep(120.0,20.0,dist)*0.9);
	} else { // cemetery and airfield grass
		alb=mix(vec3(0.050,0.058,0.034),vec3(0.115,0.105,0.066),b.g)*(0.65+0.7*c.g); alb=mix(alb,vec3(0.07,0.058,0.045),smoothstep(0.55,0.8,a.g+b.b*0.3)); alb=mix(alb,turf(p,grass,dirt,noise)*mix(0.45,1.0,day),smoothstep(260.0,60.0,dist)); wet=0.12*smoothstep(0.55,0.7,b.b);
		float tx=bx(p,vec2(0.0,-960.0),vec2(23.0,960.0),aa); // runway
		tx=max(tx,bx(p,vec2(130.0,-650.0),vec2(130.0,14.0),aa)); tx=max(tx,bx(p,vec2(560.0,-760.0),vec2(330.0,420.0),1.0));
		tx=max(tx,bx(p,vec2(130.0,-1100.0),vec2(130.0,14.0),aa));
		if(tx>0.0){
			vec3 r=vec3(0.135,0.135,0.137)*(0.62+0.55*b.g)*(0.82+0.36*c.b);
			vec2 sl=abs(fract(p/vec2(7.66,7.6)+vec2(0.5,0.0))-0.5); float j=(1.0-smoothstep(0.0,0.012+aa*0.12,min(sl.x,sl.y)))/(1.0+aa*4.0); r*=1.0-0.5*j;
			float rub=exp(-pow((abs(p.x)-4.2)/2.6,2.0))*smoothstep(-60.0,-170.0,p.y)*smoothstep(-720.0,-330.0,p.y); r*=1.0-0.62*rub*(0.6+0.6*c.r);
			float m=0.0;
			float q=mod(abs(p.x),3.6); if(p.y<-8.0&&p.y>-48.0&&abs(p.x)<20.0&&abs(p.x)>1.6) m=smoothstep(0.7-aa,0.7+aa,q)*(1.0-smoothstep(2.7-aa,2.7+aa,q));
			m=max(m,bx(vec2(p.x,mod(p.y,60.0)),vec2(0.0,30.0),vec2(0.45,15.0),aa)*step(p.y,-85.0));
			m=max(m,(1.0-smoothstep(0.45,0.45+aa,abs(abs(p.x)-21.6)))*step(p.y,-2.0));
			// runway number 27 (heading 270, landing west)
			vec2 d=vec2(p.x,p.y+68.0); float w=0.75;
			float two=max(max(bx(d,vec2(-3.4,-6.5),vec2(2.4,w),aa),bx(d,vec2(-3.4,0.0),vec2(2.4,w),aa)),max(bx(d,vec2(-3.4,6.5),vec2(2.4,w),aa),max(bx(d,vec2(-1.7,-3.2),vec2(w,3.4),aa),bx(d,vec2(-5.1,3.2),vec2(w,3.4),aa))));
			float sev=max(bx(d,vec2(3.4,-6.5),vec2(2.4,w),aa),bx(d,vec2(5.1,0.0),vec2(w,7.2),aa));
			m=max(m,max(two,sev)); m*=0.55+0.6*smoothstep(0.25,0.6,c.g*0.6+b.g*0.5); m*=1.0-0.6*rub;
			r=mix(r,vec3(0.56,0.55,0.52),clamp(m,0.0,1.0)*step(abs(p.x),23.0));
			alb=mix(alb,r,tx); wet=mix(wet,0.45+0.5*smoothstep(0.35,0.6,b.b*0.7+a.g*0.3),tx);
		}
	}
	vec3 V=normalize(cam-wp); float fr=0.03+0.97*pow(1.0-max(V.y,0.0),5.0);
	vec3 nrm=normalize(vec3((c.g-0.5)*0.10*(1.0-wet),1.0,(c.b-0.5)*0.10*(1.0-wet)));
	vec3 col=alb*vec3(0.62,0.74,0.95)*0.72*sky_mul*mix(1.0,0.62,wet);
	col+=alb*vec3(1.0,0.93,0.8)*beam(wp,cam,light_dir)*2.6;
	col+=alb*sun_col.rgb*day*1.7*max(sun_dir.y,0.0)*(0.75+0.5*a.g); wet*=1.0-0.75*day;
	vec3 R=reflect(-V,nrm);
	col=mix(col,fog_tint(normalize(vec3(R.x,abs(R.y)+0.05,R.z)),cam)*1.05,clamp(fr*(0.2+0.8*smoothstep(0.35,1.0,wet)),0.0,0.85));
	col+=alb*vec3(0.8,0.9,1.0)*flash*0.5;
	ALBEDO=with_fog(col,wp,cam);
}
