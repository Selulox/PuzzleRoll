shader_type spatial;
uniform vec4 base_color : source_color = vec4(1.0, 0.8, 0.4, 1.0);
uniform float energy = 1.3;
uniform float pulse_speed = 2.0;
void fragment() {
	float pulse = 0.85 + 0.15 * sin(TIME * pulse_speed);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = base_color.rgb;
	EMISSION = base_color.rgb * (energy * pulse + rim) * 0.6;
}
