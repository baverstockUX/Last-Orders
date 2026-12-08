shader_type canvas_item;
// Art round 6 (lane combat): how a light falls on the solid floor layer
// (art bible 4.5 and 4.6 rule 4). A candle's own colour added to the
// lavender stones lifted them to pink, and to near white on the moss lip
// and its drips. Here a light instead moves a floor pixel towards Hearthlight
// (warm), in a few hard steps of its falloff, never more than warm_mix of
// the way, and leaves bright pixels (luma over max_luma: the moss lip and
// drips, whose shown colours stay capped) unlit.

uniform vec3 warm = vec3(1.0, 0.71, 0.302);
uniform float warm_mix : hint_range(0.0, 1.0) = 0.45;
uniform int steps = 3;
uniform float max_luma = 0.5;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

// LIGHT_COLOR already carries the light's energy (Godot 4 canvas lights).
void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		// The room's even fill keeps its usual look.
		LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb, LIGHT_COLOR.a);
	} else {
		float l = luma(COLOR.rgb);
		float stepped = floor(clamp(LIGHT_COLOR.a, 0.0, 1.0) * float(steps) + 0.5) / float(steps);
		if (l > max_luma || stepped <= 0.0) {
			LIGHT = vec4(0.0);
		} else {
			// As bright as the light's own add would leave the stone, but
			// in Hearthlight: the stone moves towards a warm colour of that
			// value, stepped by the falloff, at most warm_mix of the way.
			vec3 plain = COLOR.rgb + COLOR.rgb * LIGHT_COLOR.rgb;
			vec3 target = warm * (luma(plain) / max(luma(warm), 0.001));
			vec3 lit = mix(COLOR.rgb, target, warm_mix * stepped);
			LIGHT = vec4(lit - COLOR.rgb, 1.0);
		}
	}
}
