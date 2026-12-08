shader_type canvas_item;
// Art round 9 (lane combat): a prop's lit top edge (the Warden's shelf).
// Its art paints the lip a pale yellow that the room lights lifted to
// #F1E59E, off the palette. Pixels of lip_from are drawn instead in the
// act's top edge colour lip_to, exactly: divided by the room tint (the
// CanvasModulate multiplies it back) and taking no light, as the floors'
// shown edge does. Every other pixel is lit as before.

uniform vec3 lip_from = vec3(0.863, 0.851, 0.557);
uniform vec3 lip_to = vec3(0.722, 0.698, 0.329);
uniform vec3 room_tint = vec3(1.0);
uniform float tolerance = 0.03;
const float MARK_ALPHA = 253.0 / 255.0;

void fragment() {
	vec4 c = COLOR;
	if (c.a > 0.5 && distance(c.rgb, lip_from) < tolerance) {
		c.rgb = lip_to / max(room_tint, vec3(0.05));
		c.a = MARK_ALPHA;
	}
	COLOR = c;
}

void light() {
	if (abs(COLOR.a - MARK_ALPHA) < 0.002) {
		LIGHT = vec4(0.0);
	} else {
		LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb, LIGHT_COLOR.a);
	}
}
