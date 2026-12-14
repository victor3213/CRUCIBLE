shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 base_color : source_color = vec3(0.055, 0.055, 0.068);
uniform vec3 vein_color : source_color = vec3(1.0, 0.34, 0.06);
uniform float heat_level : hint_range(0.0, 2.5) = 0.20;
uniform float fever_level : hint_range(0.0, 1.0) = 0.0;
uniform float roughness_base : hint_range(0.0, 1.0) = 0.78;
uniform float metallic_base : hint_range(0.0, 1.0) = 0.16;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i + vec2(0.0, 0.0)), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.13;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV * 7.5;
	float grain = fbm(uv * 2.6);
	float cracks = abs(fbm(uv * 1.85 + vec2(TIME * 0.012, -TIME * 0.008)) - 0.5);
	// Vene fine, sculptate — discrete în repaus, incandescente la Combo/Fever
	float vein_fine = smoothstep(0.026, 0.004, cracks);
	float vein_halo = smoothstep(0.065, 0.015, cracks) * 0.25;

	float pulse = 0.78 + 0.22 * sin(TIME * (2.2 + fever_level * 3.0) + grain * 6.0);
	vec3 col = base_color * (0.80 + 0.38 * grain);

	ALBEDO = col;
	METALLIC = metallic_base + grain * 0.10;
	ROUGHNESS = clamp(roughness_base - grain * 0.16, 0.30, 0.94);

	float emissive_power = (0.14 + heat_level * 1.15 + fever_level * 0.85) * pulse;
	vec3 vcol = mix(vein_color, vec3(1.0, 0.72, 0.22), clamp(fever_level * 0.65 + vein_fine * 0.35, 0.0, 1.0));
	EMISSION = vcol * (vein_fine + vein_halo * clamp(heat_level + fever_level, 0.15, 1.5)) * emissive_power;
}
