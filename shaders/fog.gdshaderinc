// Shared fog, light and noise used by everything outside the cockpit.
global uniform vec4 fog_col : source_color;
global uniform float fog_dens;
global uniform float cloud;
global uniform float flash;
global uniform float day;       // 0 = fog and night, 1 = sunshine
global uniform float lit;       // share of windows with the lights on
global uniform vec3 sun_dir;
global uniform vec4 sun_col : source_color;
global uniform vec3 sky_mul;
float hash(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
// glow of the airfield seen through the fog
vec3 fog_tint(vec3 dir, vec3 cam){
	vec3 to_field = normalize(vec3(0.0, 6.0, -120.0) - cam);
	float g = pow(max(dot(dir, to_field), 0.0), 14.0) * smoothstep(1500.0, 250.0, cam.z) * (1.0-day);
	vec3 c = fog_col.rgb * mix(0.55, 1.12, smoothstep(-0.35, 0.25, dir.y));
	c += sun_col.rgb * day * 0.55 * pow(max(dot(dir, sun_dir), 0.0), 5.0);
	return c + vec3(0.17, 0.125, 0.07) * g + vec3(0.30,0.34,0.40) * flash * (0.25 + 0.5*g + cloud*0.5);
}
vec3 with_fog(vec3 col, vec3 wpos, vec3 cam){
	vec3 v = wpos - cam; float d = length(v);
	float up = smoothstep(48.0, 75.0, wpos.y);
	float f = 1.0 - exp(-pow(d * fog_dens * (1.0 + up*3.0), 1.25));
	return mix(col, fog_tint(v / d, cam), f);
}
// the plane's own landing lights
float beam(vec3 wpos, vec3 cam, vec3 fwd){
	vec3 v = wpos - cam; float d = length(v);
	return smoothstep(0.955, 0.995, dot(v / d, fwd)) * 1.0 / (1.0 + d * d / 9000.0);
}
