shader_type spatial;
// Clothing for the mannequin body. person.gd paints each vertex's red channel with
// the body part it belongs to, and this shader picks that part's colour.

uniform vec4 skin_color : source_color = vec4(0.75, 0.55, 0.42, 1.0);
uniform vec4 top_color : source_color = vec4(0.1, 0.1, 0.12, 1.0);
uniform vec4 sleeve_color : source_color = vec4(0.1, 0.1, 0.12, 1.0);
uniform vec4 hand_color : source_color = vec4(0.75, 0.55, 0.42, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.08, 0.08, 0.1, 1.0);
uniform vec4 shoe_color : source_color = vec4(0.05, 0.05, 0.05, 1.0);
uniform float cloth_roughness = 0.75;

// Must match the REGION_ numbers in person.gd.
const float REGIONS = 8.0;

void fragment() {
	int region = int(round(COLOR.r * REGIONS));
	vec3 colour = top_color.rgb;
	float roughness = cloth_roughness;
	if (region == 0) {
		colour = skin_color.rgb;
		roughness = 0.55;
	} else if (region == 2) {
		colour = sleeve_color.rgb;
	} else if (region == 3) {
		colour = hand_color.rgb;
		roughness = 0.6;
	} else if (region == 4) {
		colour = bottom_color.rgb;
	} else if (region == 5) {
		colour = shoe_color.rgb;
		roughness = 0.4;
	}
	ALBEDO = colour;
	ROUGHNESS = roughness;
	// A little sheen on fabric edges, so dark clothes still read at night.
	RIM = 0.25;
	RIM_TINT = 0.5;
}
