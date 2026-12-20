shader_type canvas_item;
// Makes the 3D view look printed: brighter flat colours, inked edges and halftone dots in the shadows.

uniform float exposure = 1.3;
uniform float colour_steps = 16.0;
uniform float dot_size = 4.0;
uniform float edge_strength = 2.5;

float brightness(vec3 colour) {
	return dot(colour, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec3 colour = texture(TEXTURE, UV).rgb * exposure;

	// Ink lines where the brightness changes sharply.
	vec2 pixel = TEXTURE_PIXEL_SIZE;
	float right = brightness(texture(TEXTURE, UV + vec2(pixel.x, 0.0)).rgb * exposure);
	float below = brightness(texture(TEXTURE, UV + vec2(0.0, pixel.y)).rgb * exposure);
	float here = brightness(colour);
	float edge = smoothstep(0.15, 0.6, (abs(right - here) + abs(below - here)) * edge_strength);

	// Halftone dots fade in as the picture gets darker.
	vec2 cell = fract(FRAGCOORD.xy / dot_size) - 0.5;
	float dot_radius = 0.5 * (1.0 - smoothstep(0.0, 0.35, here));
	float in_dot = step(length(cell), dot_radius);

	colour = floor(colour * colour_steps + 0.5) / colour_steps;
	colour = mix(colour, colour * 0.6, in_dot);
	COLOR = vec4(colour * (1.0 - edge * 0.85), 1.0);
}
