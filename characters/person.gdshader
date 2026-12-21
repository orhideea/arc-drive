shader_type spatial;
// Skin and clothing for the body. person.gd paints each vertex's red channel with
// the body part it belongs to, and this shader picks that part's look:
// the skin texture, tinted, for the face and bare hands, and plain cloth everywhere else.
// Where two body parts meet, the cloth glows like a suit's piping.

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

// Must match the REGION_ numbers in person.gd.
const float REGIONS = 8.0;
// The skin texture's own average colour, so skin_color can tint it to any tone.
const vec3 TEXTURE_SKIN = vec3(0.8, 0.6, 0.5);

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
	} else if (region == 2) {
		colour = sleeve_color.rgb;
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
