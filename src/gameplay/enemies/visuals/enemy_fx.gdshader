shader_type canvas_item;
// Enemy look effects (art bible 4.3, 4.6): hit and tell flashes, elite and
// status rims, area tints, and the pixel-block death dissolve. Works on
// sprites and on procedural _draw() shapes (COLOR already holds the texture).

uniform vec4 flash_color : source_color = vec4(0.957, 0.929, 0.882, 1.0);
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 outline_color : source_color = vec4(0.969, 0.631, 0.231, 1.0);
uniform float outline_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint_color : source_color = vec4(1.0);
uniform float tint_amount : hint_range(0.0, 1.0) = 0.0;
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
uniform vec4 dissolve_edge : source_color = vec4(0.878, 0.376, 0.184, 1.0);
uniform float block_px = 2.0;
// Tell rim (scorecard readability): an outer rim tell_px texels wide in the
// threat colour for the whole telegraph; drawn over the elite rim. tell_fill
// tints the body instead, for procedural art that has no texture edge.
uniform vec4 tell_color : source_color = vec4(0.702, 0.196, 0.184, 1.0);
uniform float tell_amount : hint_range(0.0, 1.0) = 0.0;
uniform int tell_px = 1;
uniform float tell_fill : hint_range(0.0, 1.0) = 0.0;
// Act rim light (art bible 4.6.3, art rounds 2 and 3): the first pixel
// inside the Ink outline along the top edge, and along the outer sides in
// the upper part of the figure (head, shoulders, outer arm), takes the rim
// colour (Bone in Act 1, T6 in Act 2, V6 in Act 3, Gold for elites),
// rim_amount of the way. rim_px 2 thickens the top edge (bosses: head and
// shoulders, in the act ramp's step 6). Art round 4: art with no Ink
// outline takes the rim from its own edge row. rim_side_share: how far down the figure (0 to 1 of the
// texture height) the side rim runs. Sprites only.
uniform vec4 rim_color : source_color = vec4(0.796, 0.749, 0.722, 1.0);
uniform float rim_amount : hint_range(0.0, 1.0) = 0.0;
uniform int rim_px = 1;
uniform float rim_side_share : hint_range(0.0, 1.0) = 0.6;
// Art round 4: the side rim stops below this local y (sprite px, y down);
// set from the frame's opaque bounds so it means the same in an atlas.
uniform float rim_side_y = 100000.0;
// Art round 4: the top rim stops below this local y too (a boss's rim is
// head and shoulders only; others leave it unlimited).
uniform float rim_top_y = 100000.0;

// Art round 5: a palette remap of the art's own colours (up to 6 pairs),
// so an enemy whose ramp sits too near a player colour can be shifted in
// data, not repainted (the Cellar Grunt's Mould ramp one step down).
// Matched on the texture colour, so rims and tells still see the art.
// Art round 5: during a tell (rim_drop 1) a pale pixel just inside the Ink
// outline (the art's own painted rim light, Bone or Candle) takes the
// colour of the pixel one further in, so the tell rim outside the outline
// is the only rim and no white line runs beside it.
uniform float rim_drop : hint_range(0.0, 1.0) = 0.0;
uniform int remap_n = 0;
// Art round 6: the tell rim traces the outer silhouette only. A clear
// pixel walled in by art on all four sides within tell_hole_px texels (the
// opening inside a bow, between bow and string) is a hole, not outside,
// and takes no rim. 0 turns the test off.
uniform int tell_hole_px = 40;
uniform vec3 remap_from[6];
uniform vec3 remap_to[6];

varying vec2 local_pos;
// Art round 6: a restyled swing smear (EnemySmear) carries this alpha. Its
// pixels take no act rim and no point light, so the Ember red rim and the
// Straw core keep their palette colours beside a lit figure.
const float SMEAR_ALPHA = 254.0 / 255.0;
// The inverse of the room tint (EnemyVisual sets it), so an unlit smear
// pixel lands on its own palette colour after the room's CanvasModulate.
uniform vec3 smear_gain = vec3(1.0);
// Art round 7: the light cap (non-boss foes). On, a lit pixel shows no
// brighter than its own art colour in any channel and no brighter than
// lit_luma_cap (the act rim's luma: Bone N7 in Act 1), so the character
// light never pushes a foe's top towards Spark or white. room_tint is the
// Gloom CanvasModulate. A hostile palette pixel of the art (Ember red,
// Flame, Gold, Spark: eyes, hearts, wicks), the tell rim and the Candle
// flash are drawn at their palette colour on screen (times smear_gain,
// no light), marked with MARK_ALPHA.
uniform bool lit_cap_on = false;
uniform vec3 room_tint = vec3(1.0);
uniform float lit_luma_cap = 1.0;
// How far over its own art colour a lit pixel may go (1: never).
uniform float lit_art_gain = 1.0;
const float MARK_ALPHA = 253.0 / 255.0;
// Art round 8: a boss's rim pixels show the rim colour exactly (no light,
// marked like the hostile art), so its 2 px act line is Bone N7 on screen.
uniform bool rim_exact = false;
const vec3 HOSTILE[4] = vec3[](vec3(0.702, 0.196, 0.184), vec3(0.878, 0.376, 0.184), vec3(0.969, 0.631, 0.231), vec3(1.0, 0.886, 0.478));

bool is_mark(float a) {
	return abs(a - MARK_ALPHA) < 0.002;
}

bool is_hostile_art(vec3 c) {
	for (int i = 0; i < 4; i++) {
		if (distance(c, HOSTILE[i]) < 0.02) {
			return true;
		}
	}
	return false;
}

bool is_smear(float a) {
	return abs(a - SMEAR_ALPHA) < 0.002;
}

void vertex() {
	local_pos = VERTEX;
}

// True when art lies within tell_hole_px texels in all four directions.
bool walled_in(sampler2D tex, vec2 uv, vec2 px) {
	if (tell_hole_px <= 0) {
		return false;
	}
	vec2 dirs[4] = vec2[](vec2(px.x, 0.0), vec2(-px.x, 0.0), vec2(0.0, px.y), vec2(0.0, -px.y));
	for (int d = 0; d < 4; d++) {
		bool hit = false;
		for (int i = 1; i <= 48; i++) {
			if (i > tell_hole_px) {
				break;
			}
			vec2 q = uv + dirs[d] * float(i);
			if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) {
				break;
			}
			if (texture(tex, q).a > 0.5) {
				hit = true;
				break;
			}
		}
		if (!hit) {
			return false;
		}
	}
	return true;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// The art colour [param src] after the palette remap (itself when unlisted).
vec3 remapped(vec3 src) {
	for (int i = 0; i < 6; i++) {
		if (i >= remap_n) {
			break;
		}
		if (distance(src, remap_from[i]) < 0.02) {
			return remap_to[i];
		}
	}
	return src;
}

void fragment() {
	vec4 c = COLOR;
	if (remap_n > 0 && c.a > 0.0) {
		c.rgb = remapped(texture(TEXTURE, UV).rgb);
	}
	bool smear = is_smear(texture(TEXTURE, UV).a);
	if (rim_drop > 0.0 && !smear && c.a > 0.5 && dot(c.rgb, vec3(0.299, 0.587, 0.114)) > 0.55) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		vec2 dirs[4] = vec2[](vec2(0.0, -px.y), vec2(0.0, px.y), vec2(-px.x, 0.0), vec2(px.x, 0.0));
		for (int i = 0; i < 4; i++) {
			vec4 o1 = texture(TEXTURE, UV + dirs[i]);
			vec4 o2 = texture(TEXTURE, UV + dirs[i] * 2.0);
			bool ink = o1.a > 0.5 && dot(o1.rgb, vec3(0.299, 0.587, 0.114)) < 0.12;
			if ((ink && o2.a < 0.5) || o1.a < 0.5) {
				vec4 inner = texture(TEXTURE, UV - dirs[i]);
				vec3 in_rgb = remapped(inner.rgb);
				if (inner.a > 0.5 && dot(in_rgb, vec3(0.299, 0.587, 0.114)) < dot(c.rgb, vec3(0.299, 0.587, 0.114)) - 0.05) {
					c.rgb = in_rgb;
				}
				break;
			}
		}
	}
	if (outline_amount > 0.0 && c.a < 0.5) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		float n = texture(TEXTURE, UV + vec2(px.x, 0.0)).a + texture(TEXTURE, UV - vec2(px.x, 0.0)).a
			+ texture(TEXTURE, UV + vec2(0.0, px.y)).a + texture(TEXTURE, UV - vec2(0.0, px.y)).a;
		if (n > 0.5) {
			c = vec4(outline_color.rgb, outline_amount);
		}
	}
	if (tell_amount > 0.0 && c.a < 0.5) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		float n = 0.0;
		for (int w = 1; w <= 3; w++) {
			if (w > tell_px) {
				break;
			}
			float fw = float(w);
			n += texture(TEXTURE, UV + vec2(px.x * fw, 0.0)).a + texture(TEXTURE, UV - vec2(px.x * fw, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, px.y * fw)).a + texture(TEXTURE, UV - vec2(0.0, px.y * fw)).a;
		}
		n += texture(TEXTURE, UV + px).a + texture(TEXTURE, UV - px).a
			+ texture(TEXTURE, UV + vec2(px.x, -px.y)).a + texture(TEXTURE, UV + vec2(-px.x, px.y)).a;
		if (n > 0.5 && !walled_in(TEXTURE, UV, px)) {
			c = vec4(tell_color.rgb, tell_amount);
			if (lit_cap_on && tell_amount > 0.99) {
				c = vec4(tell_color.rgb * smear_gain, MARK_ALPHA);
			}
		}
	}
	// Only the art's own pixels take the rim, never an outline or tell
	// rim pixel added above (art round 4).
	if (rim_amount > 0.0 && COLOR.a > 0.5 && !smear) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		// Top edge (art round 4): count this pixel's depth below open air
		// (1 = the silhouette's own edge). When that edge pixel is dark it
		// is the Ink outline and the rim starts one row in; boss art with
		// no outline takes the rim on its edge row. rim_px rows take it.
		float up1 = texture(TEXTURE, UV - vec2(0.0, px.y)).a;
		float up2 = texture(TEXTURE, UV - vec2(0.0, px.y * 2.0)).a;
		float up3 = texture(TEXTURE, UV - vec2(0.0, px.y * 3.0)).a;
		int depth = 0;
		vec3 edge_rgb = c.rgb;
		if (up1 < 0.5) {
			depth = 1;
		} else if (up2 < 0.5) {
			depth = 2;
			edge_rgb = texture(TEXTURE, UV - vec2(0.0, px.y)).rgb;
		} else if (up3 < 0.5) {
			depth = 3;
			edge_rgb = texture(TEXTURE, UV - vec2(0.0, px.y * 2.0)).rgb;
		}
		int inset = dot(edge_rgb, vec3(0.299, 0.587, 0.114)) < 0.12 ? 1 : 0;
		bool top = depth > inset && depth <= inset + rim_px && local_pos.y < rim_top_y;
		// Outer sides, upper part only: the outline pixel beside, air past it.
		bool side = false;
		if (local_pos.y < rim_side_y) {
			vec4 l1 = texture(TEXTURE, UV - vec2(px.x, 0.0));
			float l2 = texture(TEXTURE, UV - vec2(px.x * 2.0, 0.0)).a;
			vec4 r1 = texture(TEXTURE, UV + vec2(px.x, 0.0));
			float r2 = texture(TEXTURE, UV + vec2(px.x * 2.0, 0.0)).a;
			bool here_dark = dot(c.rgb, vec3(0.299, 0.587, 0.114)) < 0.12;
			bool l_ink = dot(l1.rgb, vec3(0.299, 0.587, 0.114)) < 0.12;
			bool r_ink = dot(r1.rgb, vec3(0.299, 0.587, 0.114)) < 0.12;
			// One in from an Ink outline, or the edge itself of art with none.
			side = (l1.a > 0.5 && l2 < 0.5 && l_ink) || (r1.a > 0.5 && r2 < 0.5 && r_ink)
				|| (!here_dark && (l1.a < 0.5 || r1.a < 0.5));
		}
		// The outline itself stays Ink: only inner pixels take the rim.
		float lum_here = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		if ((top || side) && lum_here > 0.08) {
			c.rgb = mix(c.rgb, rim_color.rgb, rim_amount);
			if (rim_exact && lit_cap_on && rim_amount > 0.99) {
				c.rgb = rim_color.rgb * smear_gain;
				c.a = MARK_ALPHA;
			}
		}
	}
	if (smear && c.a > 0.5) {
		c.rgb *= smear_gain;
	} else if (lit_cap_on && COLOR.a > 0.5 && !is_mark(c.a) && is_hostile_art(c.rgb)) {
		c.rgb *= smear_gain;
		c.a = MARK_ALPHA;
	}
	if (c.a > 0.0 && tell_fill > 0.0) {
		c.rgb = mix(c.rgb, tell_color.rgb, tell_fill);
	}
	if (c.a > 0.0) {
		float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		c.rgb = mix(c.rgb, tint_color.rgb * (0.35 + lum * 1.1), tint_amount);
		c.rgb = mix(c.rgb, flash_color.rgb * (lit_cap_on ? smear_gain : vec3(1.0)), flash_amount);
	}
	if (dissolve > 0.0) {
		float h = hash(floor(local_pos / block_px));
		if (h < dissolve) {
			discard;
		}
		if (h < dissolve + 0.08) {
			c.rgb = dissolve_edge.rgb;
		}
	}
	COLOR = c;
}


// Art round 6: the default canvas light, except that a swing smear pixel
// takes none (smear_gain already lifts it to its palette colour).
void light() {
	if (is_smear(COLOR.a) || (lit_cap_on && is_mark(COLOR.a))) {
		LIGHT = vec4(0.0);
	} else if (lit_cap_on) {
		vec3 base = COLOR.rgb * room_tint;
		vec3 want = min(base + COLOR.rgb * LIGHT_COLOR.rgb, COLOR.rgb * lit_art_gain);
		float l = dot(want, vec3(0.299, 0.587, 0.114));
		if (l > lit_luma_cap && l > 0.0) {
			want *= lit_luma_cap / l;
		}
		LIGHT = vec4(max(want - base, vec3(0.0)) * (1.0 - flash_amount), LIGHT_COLOR.a);
	} else {
		LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb, LIGHT_COLOR.a);
	}
}
