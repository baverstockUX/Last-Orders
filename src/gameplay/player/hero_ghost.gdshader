shader_type canvas_item;
// Art round 9 (lane combat): the hurt blink's ghost frame for a hero drawn
// without the capped light material (figure_light_cap.gdshader carries the
// same rule). Under 1.0 the interior fill shows at ghost_alpha; the outline
// (any opaque pixel touching a clear one) stays fully opaque and the ring
// one in from it shows Straw, so the hero keeps his edge and his 3:1 on
// every blink frame.

uniform float ghost_alpha = 1.0;
// The ring one in from the outline on a ghost frame (Straw W6).
uniform vec3 ghost_rim = vec3(0.949, 0.812, 0.549);

void fragment() {
	vec4 c = COLOR;
	if (ghost_alpha < 1.0 && c.a > 0.5 && true) {
		vec2 g = TEXTURE_PIXEL_SIZE;
		float n = min(min(texture(TEXTURE, UV + vec2(g.x, 0.0)).a, texture(TEXTURE, UV - vec2(g.x, 0.0)).a),
				min(texture(TEXTURE, UV + vec2(0.0, g.y)).a, texture(TEXTURE, UV - vec2(0.0, g.y)).a));
		float n2 = min(min(texture(TEXTURE, UV + vec2(g.x * 2.0, 0.0)).a, texture(TEXTURE, UV - vec2(g.x * 2.0, 0.0)).a),
				min(texture(TEXTURE, UV + vec2(0.0, g.y * 2.0)).a, texture(TEXTURE, UV - vec2(0.0, g.y * 2.0)).a));
		if (n >= 0.5 && n2 < 0.5) {
			c.rgb = ghost_rim;
		} else if (n >= 0.5) {
			c.a *= ghost_alpha;
		}
	}
	COLOR = c;
}
