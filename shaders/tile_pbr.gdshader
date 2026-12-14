shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 albedo_color : source_color = vec3(0.75, 0.52, 0.24);
uniform vec3 emission_color : source_color = vec3(1.0, 0.65, 0.18);
uniform vec3 rim_color : source_color = vec3(1.0, 0.85, 0.55);
uniform float metallic_val : hint_range(0.0, 1.0) = 0.9;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.22;
uniform float emission_energy : hint_range(0.0, 6.0) = 0.35;
uniform float merge_flash : hint_range(0.0, 1.0) = 0.0;
uniform float hover_pulse : hint_range(0.0, 1.0) = 0.0;
uniform float is_cracked : hint_range(0.0, 1.0) = 0.0;
uniform float is_wildcard : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void fragment() {
	float micro = noise(UV * 28.0 + vec2(0.0, UV.x * 6.0));
	float brushed = noise(vec2(UV.x * 54.0, UV.y * 8.0));
	float detail = mix(micro, brushed, metallic_val);

	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.5);
	float sheen = 0.86 + 0.14 * sin(TIME * 2.8 + UV.x * 6.2831);

	vec3 base = albedo_color * (0.90 + 0.18 * detail);

	// Efect iridescent lichid pentru Mercur (Wildcard)
	if (is_wildcard > 0.5) {
		float wave = sin(UV.x * 10.0 + TIME * 3.0) * cos(UV.y * 10.0 - TIME * 2.4);
		vec3 irid = 0.55 + 0.45 * cos(TIME * 1.8 + vec3(0.0, 2.09, 4.18) + wave * 1.6);
		base = mix(vec3(0.86, 0.90, 0.96), irid, 0.45);
	}

	// Fisuri de rocă pentru Zgură (Slag)
	float crack_glow = 0.0;
	if (is_cracked > 0.5) {
		float c = abs(noise(UV * 9.0) - 0.5);
		crack_glow = smoothstep(0.06, 0.01, c);
	}

	ALBEDO = mix(base, vec3(1.0, 0.96, 0.88), merge_flash * 0.65);
	METALLIC = metallic_val;
	ROUGHNESS = clamp(roughness_val + (detail - 0.5) * 0.14, 0.04, 0.95);

	vec3 rim_glow = rim_color * fresnel * (0.50 + emission_energy * 0.35 + hover_pulse * 0.65);
	vec3 core_glow = emission_color * emission_energy * (0.75 + 0.25 * sheen);
	vec3 flash_glow = vec3(1.0, 0.88, 0.62) * merge_flash * 3.4;
	vec3 slag_ember = vec3(1.0, 0.24, 0.04) * crack_glow * 0.9;

	EMISSION = core_glow + rim_glow + flash_glow + slag_ember;
}
