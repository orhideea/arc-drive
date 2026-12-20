shader_type canvas_item;
// Makes the 3D view look printed: fewer colour steps, inked dark edges and a halftone dot pattern.

uniform float colour_steps = 5.0;
uniform float dot_size = 5.0;
uniform float edge_strength = 4.0;

float brightness(vec3 colour) {
	return dot(colour, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec3 colour = texture(TEXTURE, UV).rgb;

	// Ink lines where the brightness changes sharply.
	vec2 pixel = TEXTURE_PIXEL_SIZE;
	float right = brightness(texture(TEXTURE, UV + vec2(pixel.x, 0.0)).rgb);
	float below = brightness(texture(TEXTURE, UV + vec2(0.0, pixel.y)).rgb);
	float here = brightness(colour);
	float edge = clamp((abs(right - here) + abs(below - here)) * edge_strength, 0.0, 1.0);

	// Halftone dots in the darker areas.
	vec2 cell = fract(FRAGCOORD.xy / dot_size) - 0.5;
	float in_dot = step(length(cell), 0.35);
	float shade = mix(0.75, 1.0, in_dot * step(0.15, here));

	colour = floor(colour * colour_steps + 0.5) / colour_steps;
	COLOR = vec4(colour * shade * (1.0 - edge), 1.0);
}
