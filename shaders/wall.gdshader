shader_type spatial;
uniform vec4 base_color : source_color = vec4(0.37, 0.72, 0.65, 1.0);
uniform vec4 warm_tint : source_color = vec4(1.0, 0.78, 0.55, 1.0);
uniform float top_warmth : hint_range(0.0, 1.0) = 0.35;
uniform float bottom_shade : hint_range(0.0, 1.0) = 0.55;
varying float height;
void vertex() { height = clamp(VERTEX.y / 0.7 + 0.5, 0.0, 1.0); }
void fragment() {
	vec3 c = base_color.rgb * mix(bottom_shade, 1.0, height);
	ALBEDO = mix(c, warm_tint.rgb, step(0.99, height) * top_warmth);
	ROUGHNESS = 0.9;
}
