shader_type spatial;
render_mode unshaded;
// Tabletop, maps and toy pieces in the briefing room. Lamp light was worked out ahead of time.
uniform sampler2D light : filter_linear;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform sampler2D map : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D ov1 : filter_linear; uniform sampler2D ov2 : filter_linear; uniform sampler2D idx : filter_nearest;
uniform int kind = 0;    // 0 wood, 1 Germany, 2 Berlin, 3 North Atlantic, 4 painted piece
uniform vec4 paint : source_color = vec4(0.5,0.03,0.02,1.0);
uniform sampler2D zones : filter_linear; uniform sampler2D routes : filter_linear;
uniform float us=0.0; uniform float uk=0.0; uniform float fr=0.0; uniform float su=0.0;   // zone highlights
uniform float air1=0.0; uniform float air2=0.0; uniform float air3=0.0; uniform float wide=0.0; uniform float one=0.0; uniform float all_=0.0;
uniform float block=0.0; uniform float air=0.0; uniform float west=0.0; uniform float fall=0.0; uniform float red=0.0; uniform float nato=0.0;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec2 lu=vec2((wp.x+1.8)/3.6,(wp.z+1.31)/2.62); vec3 L=texture(light,lu).rgb; L=L*L*1.8*1.12; L=mix(vec3(dot(L,vec3(0.35,0.5,0.15))),L,0.42);
	vec3 V=normalize(CAMERA_POSITION_WORLD-wp); vec3 a; float gloss=0.0; vec3 glow=vec3(0.0);
	if(kind==0){ vec4 q=texture(noise,wp.xz*vec2(0.22,2.6)); vec4 q2=texture(noise,wp.xz*vec2(0.9,9.0)); float p=abs(fract(wp.z*2.6)-0.5); a=mix(vec3(0.055,0.022,0.010),vec3(0.20,0.095,0.042),q.g*0.7+q2.b*0.4)*(1.0-0.6*smoothstep(0.492,0.499,p)); gloss=0.5+0.4*q.b; }
	else if(kind==4){ vec3 n=normalize(wn); a=paint.rgb; L*=0.35+0.85*max(dot(n,normalize(vec3(-0.25,0.9,0.15))),0.0); gloss=0.5; }
	else {
		a=texture(map,UV).rgb;
		if(kind==1){ vec3 o=texture(ov1,UV).rgb; vec3 p=texture(ov2,UV).rgb; // image channels: r=soviet g=west berlin b=progress / r=band g=blockade
			float pul=0.65+0.35*sin(TIME*4.0);
			a=mix(a,vec3(0.60,0.02,0.015),smoothstep(0.3,0.6,p.g)*step(0.7,p.g)*block); a=mix(a,vec3(0.55,0.05,0.03),smoothstep(0.2,0.4,p.g)*(1.0-step(0.7,p.g))*block*0.8);
			vec3 z=texture(zones,UV).rgb; float hi=clamp(z.r*us+z.g*uk+z.b*fr+o.r*su,0.0,1.0); float any=max(max(us,uk),max(fr,su));
			vec3 e=fwidth(z)+vec3(fwidth(o.r)); float edge=clamp((e.r*us+e.g*uk+e.b*fr+fwidth(o.r)*su)*1.2,0.0,1.0);
			a*=mix(1.0,0.34,any*(1.0-hi)); glow+=(a*0.55+vec3(0.10,0.085,0.05))*hi*(0.8+0.2*sin(TIME*5.0))+vec3(0.9,0.75,0.4)*edge*0.5;
			vec3 rt=smoothstep(vec3(0.35),vec3(0.65),texture(routes,UV).rgb)*smoothstep(vec3(o.b-0.02),vec3(o.b+0.02),vec3(air1,air2,air3)*1.1)*step(vec3(0.01),vec3(air1,air2,air3));
			float on=max(rt.r,max(rt.g,rt.b)); glow+=vec3(0.10,0.24,0.44)*on*wide; a=mix(a,vec3(0.16,0.36,0.62),on*0.62); glow+=vec3(0.05,0.16,0.34)*on*(0.6+0.4*sin(TIME*5.0-o.b*30.0));
			glow+=vec3(0.75,0.52,0.12)*o.g*west*pul; a=mix(a,vec3(0.50,0.03,0.02),o.g*fall); a=mix(a,a*vec3(1.25,0.55,0.5),o.r*red*pul); }
		if(kind==2){ vec3 z=texture(zones,UV).rgb; float hi=clamp(z.r*us+z.g*uk+z.b*fr,0.0,1.0); float any=max(us,max(uk,fr)); a*=mix(1.0,0.34,any*(1.0-hi)); glow+=(a*0.75+vec3(0.10,0.085,0.05))*hi; float w=texture(ov1,UV).r; glow+=a*w*west*(0.45+0.25*sin(TIME*4.0)); a=mix(a,vec3(0.50,0.05,0.035)*(0.6+dot(a,vec3(0.5))),w*fall); a*=1.0-0.35*(1.0-w)*west; }
		if(kind==3){ float i=floor(texture(idx,UV).g*255.0/20.0+0.5); float on=step(0.5,i)*step(i,nato); a=mix(a,vec3(0.10,0.30,0.62),on*0.82); glow+=vec3(0.75,0.55,0.18)*(step(3.5,i)*step(i,4.5)*one+on*all_*(0.55+0.45*sin(TIME*6.0))*0.55); glow+=vec3(0.06,0.16,0.36)*on*(0.45+1.6*exp(-max(nato-i,0.0)*0.8)); }
		gloss=0.05;
	}
	vec3 c=a*L+glow*(0.35+L*0.35); vec3 R=reflect(-V,vec3(0.0,1.0,0.0)); 
	c+=vec3(1.0,0.82,0.55)*gloss*pow(max(dot(R,normalize(vec3(0.0,1.75,-0.35)-wp)),0.0),24.0)*0.35;
	ALBEDO=c/(1.0+c*0.25);
}
