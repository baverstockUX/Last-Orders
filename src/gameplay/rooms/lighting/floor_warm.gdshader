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
// Art round 7: the most luma a warmed pixel may reach on screen (its
// tinted base plus the light), so a lit highlight never nears Spark.
uniform float lit_max_luma = 2.0;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

// Art round 7: the room tint (Gloom CanvasModulate; RoomLighting sets it
// once the room is up). A bright pixel (moss drip, over max_luma) shows
// no brighter than its own painted colour under any light.
uniform vec3 room_tint = vec3(1.0);
varying vec3 art_rgb;

void fragment() {
	art_rgb = texture(TEXTURE, UV).rgb;
	COLOR = COLOR;
}

// LIGHT_COLOR already carries the light's energy (Godot 4 canvas lights).
void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		// The room's even fill keeps its usual look, except that a bright
		// pixel stops at its painted colour (art round 7).
		vec3 add = COLOR.rgb * LIGHT_COLOR.rgb;
		if (luma(COLOR.rgb) > max_luma) {
			add = clamp(art_rgb - COLOR.rgb * room_tint, vec3(0.0), add);
		}
		LIGHT = vec4(add, LIGHT_COLOR.a);
	} else {
		float l = luma(COLOR.rgb);
		float stepped = floor(clamp(LIGHT_COLOR.a, 0.0, 1.0) * float(steps) + 0.5) / float(steps);
		if (l > max_luma || stepped <= 0.0) {
			LIGHT = vec4(0.0);
		} else {
			// As bright as the light's own add would leave the stone, but
			// in Hearthlight: the stone moves towards a warm colour of that
			// value, stepped by the falloff, at most warm_mix of the way.
			// Art round 7: worked on screen (base is the pixel under the
			// room tint), and the warm target is held to lit_max_luma, so
			// a lit stone keeps the warm hue (never pink) and never climbs
			// towards Spark.
			vec3 base = COLOR.rgb * room_tint;
			vec3 plain = base + COLOR.rgb * LIGHT_COLOR.rgb;
			float tl = min(luma(plain), lit_max_luma);
			vec3 target = warm * (tl / max(luma(warm), 0.001));
			vec3 add = mix(base, target, warm_mix * stepped) - base;
			// Moss (the Cellar Mould lip and drips: olive art, red near
			// green, little blue) shows no brighter than it is painted.
			if (art_rgb.b < art_rgb.g * 0.6 && abs(art_rgb.r - art_rgb.g) < 0.12) {
				add = min(add, max(art_rgb - base, vec3(0.0)));
			}
			LIGHT = vec4(add, 1.0);
		}
	}
}
