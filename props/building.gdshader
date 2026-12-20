shader_type spatial;
// Dark tower walls with a grid of windows, some of them lit.
// The pattern uses world position, so towers of any size get evenly sized windows.

uniform vec3 wall_color : source_color = vec3(0.06, 0.06, 0.08);
uniform vec3 window_color : source_color = vec3(0.4, 0.8, 1.0);
uniform vec3 accent_color : source_color = vec3(1.0, 0.2, 0.6);
uniform float window_size = 3.0;
uniform float lit_amount = 0.35;
uniform float glow = 2.0;

varying vec3 world_position;
varying vec3 world_normal;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	ALBEDO = wall_color;
	ROUGHNESS = 0.4;
	METALLIC = 0.3;

	// Roofs and floors have no windows.
	if (abs(world_normal.y) < 0.5) {
		float across = abs(world_normal.x) > 0.5 ? world_position.z : world_position.x;
		vec2 cell = floor(vec2(across, world_position.y) / window_size);
		vec2 inside = fract(vec2(across, world_position.y) / window_size);
		bool is_window = inside.x > 0.15 && inside.x < 0.85 && inside.y > 0.25 && inside.y < 0.8;
		float chance = hash(cell + floor(world_position.xz / 50.0));
		if (is_window && chance < lit_amount) {
			vec3 color = chance < lit_amount * 0.15 ? accent_color : window_color;
			EMISSION = color * glow * (0.5 + chance);
		}
	}
}
