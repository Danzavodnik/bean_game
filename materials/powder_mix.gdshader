shader_type spatial;
render_mode cull_disabled;
// Pulvret i den stora skålen: två halvor som vrids till en virvel och blandas till en färg.

uniform vec3 color_a : source_color = vec3(1.0, 0.0, 0.0);
uniform vec3 color_b : source_color = vec3(0.0, 0.0, 1.0);
uniform vec3 color_mix : source_color = vec3(1.0);
// Hur stor del av varje halva som är fylld.
uniform float fill_a = 1.0;
uniform float fill_b = 1.0;
uniform float twist = 0.0;
uniform float angle = 0.0;
uniform float blend = 0.0;
uniform float glow = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) - angle + twist * (1.1 - r);
	float side = smoothstep(-0.12, 0.12, cos(a));
	if (r > mix(fill_a, fill_b, side)) {
		discard;
	}
	float grain = fract(sin(dot(floor(p * 55.0), vec2(12.9898, 78.233))) * 43758.5453);
	vec3 color = mix(mix(color_a, color_b, side), color_mix, blend);
	ALBEDO = color * (0.88 + 0.2 * grain);
	EMISSION = color * glow;
	ROUGHNESS = 0.95;
}
