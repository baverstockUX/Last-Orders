shader_type canvas_item;
// Art round 8 (lane combat): the decor layer's light cap (art bible 4.1 and
// 4.5). A decor pixel at or over keep_luma (a Bone label, a Candle
// highlight on a bottle) shows exactly as painted: its colour is divided by
// the room tint (the CanvasModulate multiplies it back) and it takes no
// light, so no candle pool clips it to pure white. Darker decor pixels take
// the room lights as before.

uniform vec3 room_tint = vec3(1.0);
uniform float keep_luma = 2.0;
const float MARK_ALPHA = 253.0 / 255.0;

void fragment() {
	vec4 c = COLOR;
	if (c.a > 0.5 && dot(c.rgb, vec3(0.299, 0.587, 0.114)) >= keep_luma) {
		c.rgb = c.rgb / max(room_tint, vec3(0.05));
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
