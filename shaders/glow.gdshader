shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec4 col : source_color;
void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); }
void fragment(){ float r=length(UV*2.0-1.0); ALBEDO=col.rgb*pow(max(1.0-r,0.0),3.5)*0.9+vec3(1.0)*exp(-r*r*260.0); }
