shader_type spatial;
uniform vec4 base_color : source_color = vec4(0.2, 0.18, 0.3, 1.0);
uniform vec4 lantern_color : source_color = vec4(0.55, 0.32, 0.2, 1.0);
uniform float drift_speed = 0.4;
uniform float drift_strength : hint_range(0.0, 1.0) = 0.45;
varying vec3 world;
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float t = TIME * drift_speed;
	float wave = sin(world.x * 0.7 + t) * sin(world.z * 0.6 - t * 0.8);
	ALBEDO = mix(base_color.rgb, lantern_color.rgb, smoothstep(0.0, 1.0, wave) * drift_strength);
	ROUGHNESS = 1.0;
}
