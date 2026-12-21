shader_type spatial;
// Skin and clothing for the body. person.gd paints each vertex's red channel with
// the body part it belongs to, and this shader picks that part's look:
// the skin texture, tinted, for the face and bare hands, and plain cloth everywhere else.
// Where two body parts meet, the cloth glows like a suit's piping.
// person.gd also stores where each vertex sits on the standing body (CUSTOM0), so
// outfit patterns and tattoos are drawn in place and move with the body.

uniform sampler2D skin_texture : source_color;
uniform sampler2D skin_normal : hint_normal;
uniform vec4 skin_color : source_color = vec4(0.75, 0.55, 0.42, 1.0);
uniform vec4 top_color : source_color = vec4(0.1, 0.1, 0.12, 1.0);
uniform vec4 sleeve_color : source_color = vec4(0.1, 0.1, 0.12, 1.0);
uniform vec4 hand_color : source_color = vec4(0.75, 0.55, 0.42, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.08, 0.08, 0.1, 1.0);
uniform vec4 shoe_color : source_color = vec4(0.05, 0.05, 0.05, 1.0);
uniform vec4 seam_color : source_color = vec4(0.0, 0.9, 1.0, 1.0);
uniform float cloth_roughness = 0.75;
// 0 plain, 1 a band across the chest, 2 split down the middle, 3 chevrons.
uniform int top_pattern = 0;
uniform vec4 accent_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
// Which places have tattoos, added together: 1 face, 2 neck, 4 left arm, 8 right arm, 16 hands.
uniform int tattoo_places = 0;
uniform vec4 tattoo_color : source_color = vec4(0.05, 0.05, 0.08, 1.0);
uniform bool tattoo_glow = false;
uniform float eye_height = 1.7;

// Must match the REGION_ numbers in person.gd.
const float REGIONS = 8.0;
// The skin texture's own average colour, so skin_color can tint it to any tone.
const vec3 TEXTURE_SKIN = vec3(0.8, 0.6, 0.5);
const int TATTOO_FACE = 1;
const int TATTOO_NECK = 2;
const int TATTOO_LEFT_ARM = 4;
const int TATTOO_RIGHT_ARM = 8;
const int TATTOO_HANDS = 16;

varying vec3 standing;

void vertex() {
	standing = CUSTOM0.xyz;
}

bool has_tattoo(int place) {
	return (tattoo_places & place) != 0;
}

// Evenly spaced lines: `count` per metre along `value`, each filling `width` of its gap.
bool lines(float value, float count, float width) {
	return fract(value * count) < width;
}

// Is there ink at this point of the standing body?
bool tattoo_ink(int region, vec3 p) {
	if (region == 0) {
		// Three lines down one cheek, under the eye.
		if (has_tattoo(TATTOO_FACE) && p.x > 0.03 && p.x < 0.07 && p.y > eye_height - 0.06
				&& p.y < eye_height - 0.015 && p.z > 0.03) {
			return lines(p.x, 70.0, 0.35);
		}
		// A barcode down the side of the neck.
		if (has_tattoo(TATTOO_NECK) && p.y < eye_height - 0.13 && p.y > eye_height - 0.24 && p.x > 0.02) {
			return lines(p.z, 110.0, 0.4);
		}
		return false;
	}
	// Circuit bands around the arms and hands: rings, with a zigzag beside each one.
	bool left_arm = region == 2 && p.x > 0.0 && has_tattoo(TATTOO_LEFT_ARM);
	bool right_arm = region == 2 && p.x < 0.0 && has_tattoo(TATTOO_RIGHT_ARM);
	bool hand = region == 3 && has_tattoo(TATTOO_HANDS);
	if (left_arm || right_arm || hand) {
		float along = abs(p.x);
		float zigzag = abs(fract(atan(p.z, p.y - 1.45) * 2.0) - 0.5) * 0.02;
		return lines(along, 22.0, 0.1) || lines(along + 0.012 + zigzag, 22.0, 0.05);
	}
	return false;
}

// The top's pattern: true where the accent colour goes.
bool accent_here(vec3 p) {
	if (top_pattern == 1) {
		return p.y > 1.28 && p.y < 1.36;
	}
	if (top_pattern == 2) {
		return p.x > 0.0;
	}
	if (top_pattern == 3) {
		return lines(p.y + abs(p.x) * 0.6, 9.0, 0.3);
	}
	return false;
}

void fragment() {
	float part = COLOR.r * REGIONS;
	int region = int(round(part));
	vec3 skin = texture(skin_texture, UV).rgb / TEXTURE_SKIN * skin_color.rgb;
	vec3 colour = top_color.rgb;
	float roughness = cloth_roughness;
	bool bare = false;
	if (region == 0) {
		colour = skin;
		bare = true;
	} else if (region == 1) {
		if (accent_here(standing)) {
			colour = accent_color.rgb;
		}
	} else if (region == 2) {
		// Sleeves the same colour as the skin are bare arms.
		bare = distance(sleeve_color.rgb, skin_color.rgb) < 0.02;
		colour = bare ? skin : sleeve_color.rgb;
	} else if (region == 3) {
		// Hands the same colour as the skin are bare; any other colour is a glove.
		bare = distance(hand_color.rgb, skin_color.rgb) < 0.02;
		colour = bare ? skin : hand_color.rgb;
	} else if (region == 4) {
		colour = bottom_color.rgb;
	} else if (region == 5) {
		colour = shoe_color.rgb;
		roughness = 0.4;
	}
	if (bare) {
		roughness = 0.5;
		NORMAL_MAP = texture(skin_normal, UV).rgb;
		SSS_STRENGTH = 0.3;
		if (tattoo_places != 0 && tattoo_ink(region, standing)) {
			colour = tattoo_color.rgb;
			if (tattoo_glow) {
				EMISSION = tattoo_color.rgb * 2.0;
			}
		}
	}
	ALBEDO = colour;
	ROUGHNESS = roughness;
	// A little sheen on fabric edges, so dark clothes still read at night.
	RIM = bare ? 0.1 : 0.25;
	RIM_TINT = 0.5;
	// Between two body parts the painted value is part-way between two numbers: that's a seam.
	float between = abs(part - round(part));
	if (between > 0.12 && !bare && seam_color.rgb != vec3(0.0)) {
		ALBEDO = seam_color.rgb * 0.5;
		EMISSION = seam_color.rgb * 2.5;
	}
}
