shader_type canvas_item;
// Scan lines and a tint over a panel, so it reads as a TV or a camera feed.

uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);

void fragment() {
	float line = step(0.5, fract(FRAGCOORD.y / 3.0));
	vec2 from_center = UV - 0.5;
	float vignette = smoothstep(0.35, 0.75, length(from_center * vec2(1.0, 1.4)));
	COLOR = vec4(tint.rgb * tint.a, tint.a * 0.6);
	COLOR.a = max(COLOR.a, line * 0.12);
	COLOR.rgb = mix(COLOR.rgb, vec3(0.0), vignette);
	COLOR.a = max(COLOR.a, vignette * 0.8);
}
