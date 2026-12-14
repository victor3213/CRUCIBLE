shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 stone_dark : source_color = vec3(0.014, 0.014, 0.022);
uniform vec3 glow_color : source_color = vec3(1.0, 0.34, 0.06);
uniform vec3 ring_color : source_color = vec3(0.86, 0.62, 0.26);
uniform float forge_intensity : hint_range(0.0, 2.5) = 0.45;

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
	vec2 centered = (UV - 0.5) * 2.0;
	float dist = length(centered);
	float angle = atan(centered.y, centered.x);

	// Obsidian foarte închis, luxos — contrast maxim pentru creuzetul 3D
	float n = noise(UV * 26.0) * 0.6 + noise(UV * 58.0) * 0.4;

	// Inele alchimice gravate ultra-fine (nu concurează cu tabla)
	float ring1 = smoothstep(0.0055, 0.0, abs(dist - 0.36));
	float ring2 = smoothstep(0.0040, 0.0, abs(dist - 0.56));
	float ticks = smoothstep(0.92, 0.99, abs(sin(angle * 12.0))) * smoothstep(0.025, 0.0, abs(dist - 0.46));

	// Halou de jar concentrat strâns sub creuzet (nu spală tot ecranul)
	float radial_glow = pow(smoothstep(0.56, 0.14, dist), 1.85);
	float breathe = 0.86 + 0.14 * sin(TIME * 1.6);

	float vignette = smoothstep(1.15, 0.18, dist);
	ALBEDO = stone_dark * (0.72 + 0.48 * n) * vignette;
	METALLIC = 0.24;
	ROUGHNESS = 0.84 - n * 0.16;

	vec3 halo = glow_color * radial_glow * (0.16 + forge_intensity * 0.24) * breathe;
	vec3 engravings = ring_color * (ring1 * 0.26 + ring2 * 0.14 + ticks * 0.20) * (0.55 + forge_intensity * 0.35);
	EMISSION = (halo + engravings) * vignette;
}
