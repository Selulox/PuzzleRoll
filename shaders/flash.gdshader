shader_type canvas_item;
uniform float center_strength : hint_range(0.0, 1.0) = 0.2;
void fragment() {
	COLOR.a *= mix(center_strength, 1.0, smoothstep(0.1, 0.7, distance(UV, vec2(0.5))));
}
