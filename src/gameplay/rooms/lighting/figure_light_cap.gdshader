shader_type canvas_item;
render_mode unshaded;
// Art round 6 (lane combat): the hero's capped light (art bible 4.5 and
// 4.6.3). Room lights stacked on the hero (lantern, candle, character
// light) clipped his pale pixels to pure white beside a floor candle. The
// capped hero is drawn unshaded instead, at the steady light he carries:
// his art times gain (the room tint times balance hero_gain), each channel
// held at cap (Candle N8), so no pixel shows brighter than N8 and none ever
// clips, whatever candle he stands by. His rim light is Straw W6: a pale
// pixel on the figure's top edge, one in from the Ink outline, shows rim.
// (An unshaded item takes neither the lights nor the room CanvasModulate.)

uniform vec3 cap = vec3(0.957, 0.929, 0.882);
uniform vec3 rim = vec3(0.949, 0.812, 0.549);
uniform vec3 gain = vec3(1.0);
uniform int rim_rows = 1;
uniform float rim_luma = 0.55;
// Art round 7: art pixels at or over keep_luma (Straw, Bone, Candle) show
// exactly as painted; the gain lifts only the darker ones, so the light
// steps never clip to a pale slab.
uniform float keep_luma = 2.0;
// Art round 9: the hurt blink's ghost frames. Under 1.0 the interior fill
// shows at this alpha, while the outline (any opaque pixel touching a clear
// one) and the rim stay fully opaque and the ring one in from the outline
// all round shows the rim colour, so the hero keeps his edge and his 3:1 on
// every blink frame.
uniform float ghost_alpha = 1.0;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec4 c = COLOR;
	bool is_rim = false;
	if (rim_rows > 0 && c.a > 0.5 && luma(c.rgb) > rim_luma) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		int depth = 0;
		vec3 edge_rgb = c.rgb;
		for (int i = 1; i <= 4; i++) {
			vec4 up = texture(TEXTURE, UV - vec2(0.0, px.y * float(i)));
			if (up.a < 0.5) {
				depth = i;
				break;
			}
			edge_rgb = up.rgb;
		}
		int inset = (depth > 1 && luma(edge_rgb) < 0.12) ? 1 : 0;
		is_rim = depth > inset && depth <= inset + rim_rows;
	}
	c.rgb = is_rim ? rim : min(luma(c.rgb) >= keep_luma ? c.rgb : c.rgb * gain, cap);
	if (ghost_alpha < 1.0 && c.a > 0.5 && !is_rim) {
		vec2 g = TEXTURE_PIXEL_SIZE;
		float n = min(min(texture(TEXTURE, UV + vec2(g.x, 0.0)).a, texture(TEXTURE, UV - vec2(g.x, 0.0)).a),
				min(texture(TEXTURE, UV + vec2(0.0, g.y)).a, texture(TEXTURE, UV - vec2(0.0, g.y)).a));
		float n2 = min(min(texture(TEXTURE, UV + vec2(g.x * 2.0, 0.0)).a, texture(TEXTURE, UV - vec2(g.x * 2.0, 0.0)).a),
				min(texture(TEXTURE, UV + vec2(0.0, g.y * 2.0)).a, texture(TEXTURE, UV - vec2(0.0, g.y * 2.0)).a));
		if (n >= 0.5 && n2 < 0.5) {
			c.rgb = rim;
		} else if (n >= 0.5) {
			c.a *= ghost_alpha;
		}
	}
	COLOR = c;
}
