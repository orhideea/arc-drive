// Where each piece of clothing starts and stops, cut by where a point sits on the
// standing body, so every edge is a clean line. Sizes are in metres, facing +Z.
// Must match Person.EDGES and Person.region_at().

uniform float neck_height = 1.545;
uniform float shoulder_width = 0.2;
uniform float wrist_width = 0.7;
uniform float waist_height = 1.075;
uniform float ankle_height = 0.09;
// Someone with a prosthetic right arm has no arm of their own past the shoulder.
uniform bool no_right_arm = false;

const int SKIN = 0;
const int TOP = 1;
const int SLEEVE = 2;
const int HAND = 3;
const int BOTTOM = 4;
const int SHOE = 5;

// The neckline, higher at the back of the neck than at the throat.
float neckline(vec3 p) {
	return neck_height - (p.z + 0.05) * 0.3;
}

int region_at(vec3 p) {
	if (p.y > neckline(p) && abs(p.x) < 0.15) {
		return SKIN;
	}
	if (abs(p.x) > shoulder_width && p.y > neck_height - 0.2) {
		return abs(p.x) > wrist_width ? HAND : SLEEVE;
	}
	if (p.y > waist_height) {
		return TOP;
	}
	return p.y > ankle_height ? BOTTOM : SHOE;
}

bool cut_off(vec3 p) {
	return no_right_arm && p.x < -shoulder_width && p.y > neck_height - 0.2;
}

// How far a point is from the nearest edge between two pieces.
float edge_distance(vec3 p) {
	float across = abs(p.x);
	float nearest = abs(p.y - ankle_height);
	if (p.y > neck_height - 0.2) {
		nearest = min(abs(across - shoulder_width), abs(across - wrist_width));
		if (across < 0.15) {
			nearest = min(nearest, abs(p.y - neckline(p)));
		}
	} else if (p.y > ankle_height + 0.2) {
		nearest = abs(p.y - waist_height);
	}
	return nearest;
}
