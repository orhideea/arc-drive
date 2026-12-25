shader_type spatial;
render_mode cull_disabled;
// A jacket worn over the body: the body's own shape pushed out a little (see clothing.gd),
// cut off cleanly at the neck, wrists and hem, and open down the front.

#include "res://characters/regions.gdshaderinc"

uniform vec4 jacket_color : source_color = vec4(0.14, 0.12, 0.1, 1.0);

varying vec3 standing;

void vertex() {
	standing = CUSTOM0.xyz;
}

void fragment() {
	int region = region_at(standing);
	bool below_hem = region >= BOTTOM && standing.y < waist_height - 0.09;
	bool open_front = abs(standing.x) < 0.035 && standing.z > 0.0 && standing.y < neck_height - 0.09;
	if (region == SKIN || region == HAND || below_hem || open_front || cut_off(standing)) {
		discard;
	}
	ALBEDO = jacket_color.rgb;
	ROUGHNESS = 0.65;
	RIM = 0.25;
}
