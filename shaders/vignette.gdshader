shader_type canvas_item;
uniform vec4 edge_color : source_color = vec4(0.08, 0.03, 0.1, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.55;
void fragment() {
	COLOR = vec4(edge_color.rgb, smoothstep(0.35, 0.75, distance(UV, vec2(0.5))) * strength);
}
