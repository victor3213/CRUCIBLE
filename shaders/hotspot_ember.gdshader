shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 ember_color : source_color = vec3(1.0, 0.42, 0.08);
uniform vec3 core_color : source_color = vec3(1.0, 0.86, 0.42);
uniform float intensity : hint_range(0.0, 3.0) = 1.4;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float angle = atan(p.y, p.x);

	// Inel alchimic rotativ + pulsație de jar
	float ring_outer = smoothstep(0.08, 0.0, abs(r - 0.78));
	float ring_inner = smoothstep(0.05, 0.0, abs(r - 0.54));
	float runes = 0.55 + 0.45 * sin(angle * 8.0 + TIME * 2.6);
	float counter_runes = 0.55 + 0.45 * cos(angle * 4.0 - TIME * 1.9);

	float radial_glow = smoothstep(0.95, 0.12, r) * 0.48;
	float pulse = 0.82 + 0.18 * sin(TIME * 4.2);

	float energy = (ring_outer * runes + ring_inner * counter_runes * 0.85 + radial_glow) * pulse;
	vec3 col = mix(ember_color, core_color, clamp(ring_inner + (1.0 - r) * 0.5, 0.0, 1.0));

	ALBEDO = col * intensity * 1.6;
	ALPHA = clamp(energy * smoothstep(1.0, 0.84, r), 0.0, 1.0);
}
