shader_type spatial;
render_mode unshaded, cull_disabled;
#include "fog.gdshaderinc"
uniform sampler2D facade : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform sampler2D stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D brick : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 light_dir = vec3(0.0,-0.06,-1.0);
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	float kind=COLOR.r, rnd=floor(COLOR.g*63.0+0.5)/63.0, ruin=COLOR.b;
	vec3 n=wn; if(!FRONT_FACING) n=-n;
	vec2 side = abs(n.x)>abs(n.z) ? wp.zy : wp.xy;
	vec4 ns = texture(noise, side*0.021 + rnd*7.0);
	vec4 nf = texture(noise, side*0.17);
	vec3 alb; vec3 emi=vec3(0.0);
	if(kind<0.12){
		vec4 t=texture(facade, UV); alb=t.rgb;
		alb*=mix(vec3(0.85,0.86,0.92),vec3(1.08,0.98,0.86),fract(rnd*7.3))*(0.62+0.5*fract(rnd*3.7));
		vec2 cell=floor(UV*vec2(4.0,5.0)); float h=hash(cell+vec2(rnd*91.0,floor(rnd*37.0)));
		if(ruin>0.5){
			if(t.a>0.5 && h<0.8) discard;
			alb*=0.55+0.5*ns.g; alb=mix(alb,vec3(0.02),smoothstep(0.35,0.9,ns.b)*0.75);
		} else if(h>1.0-lit && t.a>0.5){
			vec2 w=fract(UV*vec2(4.0,5.0));
			float cur=0.55+0.45*sin(w.x*60.0+h*40.0)*0.25+0.35*w.y;
			emi=mix(vec3(1.0,0.55,0.20),vec3(1.0,0.75,0.42),fract(h*33.0))*cur*(0.7+fract(h*77.0)*1.0)*t.a;
		}
	} else if(n.y>0.7&&(kind<0.37||kind>0.62)){ vec2 sl=fract(wp.xz/vec2(0.9,0.9)); float j=smoothstep(0.0,0.025,min(min(sl.x,sl.y),min(1.0-sl.x,1.0-sl.y))); alb=texture(stone,wp.xz*0.4+hash(floor(wp.xz/0.9))*3.0).rgb*(0.55+0.35*hash(floor(wp.xz/0.9)+3.0))*mix(0.45,1.0,j); }
	else if(kind<0.37){   // bare end walls: old plaster with brick showing where it fell off
		vec3 st=texture(stone,side*0.115+rnd*3.0).rgb*texture(stone,side*0.031+rnd).g*4.2; vec3 bk=texture(brick,side*vec2(0.5,0.52)).rgb*(0.55+0.6*ns.g);
		alb=st*mix(vec3(1.05,0.96,0.80),vec3(0.88,0.86,0.80),fract(rnd*5.1))*(0.62+0.35*fract(rnd*8.3)); alb*=0.62; alb*=1.0-0.30*smoothstep(0.45,0.75,texture(noise,vec2(side.x*0.21,side.y*0.012)+rnd).g);
		float fall=texture(noise,side*0.013+rnd*2.0).g*0.7+texture(noise,side*0.075+rnd).b*0.3+0.10*smoothstep(7.0,0.0,wp.y); float edge=smoothstep(0.575,0.595,fall); alb*=1.0-0.45*smoothstep(0.55,0.575,fall)*(1.0-edge); alb=mix(alb,bk*0.62,edge);
	}
	else if(kind<0.62){ alb=mix(vec3(0.115,0.085,0.075),vec3(0.085,0.09,0.10),fract(rnd*9.0))*(0.7+0.5*nf.g); alb*=0.85+0.15*step(0.18,fract(wp.y*2.2)); }
	else { alb=texture(brick,side*vec2(0.5,0.52)).rgb*(0.40+0.45*ns.g); }
	if(ruin>0.5){
		float top=9.0+13.0*texture(noise, vec2(side.x*0.013+rnd*3.0,rnd)).r+3.0*floor(4.0*texture(noise,vec2(side.x*0.05,rnd)).g)*0.5-5.0;
		if(wp.y>top) discard;
	}
	float up=n.y*0.5+0.5;
	float ao=mix(0.45,1.0,smoothstep(0.0,14.0,wp.y));
	vec3 amb=mix(vec3(0.16,0.17,0.19),vec3(0.62,0.74,0.95),up)*ao*1.35;
	amb*=sky_mul; float b=beam(wp,CAMERA_POSITION_WORLD,light_dir)*(0.35+0.65*max(dot(n,-light_dir),0.0));
	vec3 col=alb*(amb+vec3(1.0,0.93,0.8)*b*1.6+vec3(0.8,0.9,1.0)*flash*0.35*max(-n.z*0.4+0.5,0.0))+emi*(1.0-day*0.75)+alb*sun_col.rgb*day*1.5*max(dot(n,sun_dir),0.0)*mix(0.55,1.0,smoothstep(0.0,9.0,wp.y));
	// roofs shine a little: everything is wet
	vec3 V=normalize(CAMERA_POSITION_WORLD-wp); float fr=pow(1.0-max(dot(V,n),0.0),4.0);
	col+=fog_col.rgb*fr*0.55*step(0.37,kind)*step(kind,0.62);
	ALBEDO=with_fog(col,wp,CAMERA_POSITION_WORLD);
}
