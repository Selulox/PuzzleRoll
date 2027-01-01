shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
uniform vec4 outline_color : source_color = vec4(1.0);
uniform float width : hint_range(0.0, 0.2) = 0.045;
void vertex() { VERTEX += NORMAL * width; }
void fragment() { ALBEDO = outline_color.rgb; }
