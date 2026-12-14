shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 ring_color : source_color = vec3(1.0, 0.72, 0.25);
uniform float progress : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float target_r = mix(0.12, 0.96, progress);
	float thickness = mix(0.16, 0.035, progress);
	float ring = smoothstep(thickness, 0.0, abs(r - target_r));
	float fade = pow(1.0 - progress, 1.4);

	ALBEDO = ring_color * 2.4;
	ALPHA = ring * fade;
}
