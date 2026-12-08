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
// shoulders). rim_side_share: how far down the figure (0 to 1 of the
// texture height) the side rim runs. Sprites only.
uniform vec4 rim_color : source_color = vec4(0.796, 0.749, 0.722, 1.0);
uniform float rim_amount : hint_range(0.0, 1.0) = 0.0;
uniform int rim_px = 1;
uniform float rim_side_share : hint_range(0.0, 1.0) = 0.6;

varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 c = COLOR;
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
		if (n > 0.5) {
			c = vec4(tell_color.rgb, tell_amount);
		}
	}
	if (rim_amount > 0.0 && c.a > 0.5) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		// Top edge: the outline pixel above, open air above that (or, for a
		// 2 px rim, one more inner row under it).
		float up1 = texture(TEXTURE, UV - vec2(0.0, px.y)).a;
		float up2 = texture(TEXTURE, UV - vec2(0.0, px.y * 2.0)).a;
		float up3 = texture(TEXTURE, UV - vec2(0.0, px.y * 3.0)).a;
		bool top = up1 > 0.5 && up2 < 0.5;
		if (rim_px > 1 && !top) {
			top = up1 > 0.5 && up2 > 0.5 && up3 < 0.5;
		}
		// Outer sides, upper part only: the outline pixel beside, air past it.
		bool side = false;
		if (UV.y < rim_side_share) {
			float l1 = texture(TEXTURE, UV - vec2(px.x, 0.0)).a;
			float l2 = texture(TEXTURE, UV - vec2(px.x * 2.0, 0.0)).a;
			float r1 = texture(TEXTURE, UV + vec2(px.x, 0.0)).a;
			float r2 = texture(TEXTURE, UV + vec2(px.x * 2.0, 0.0)).a;
			side = (l1 > 0.5 && l2 < 0.5) || (r1 > 0.5 && r2 < 0.5);
		}
		// The outline itself stays Ink: only inner pixels take the rim.
		float lum_here = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		if ((top || side) && lum_here > 0.08) {
			c.rgb = mix(c.rgb, rim_color.rgb, rim_amount);
		}
	}
	if (c.a > 0.0 && tell_fill > 0.0) {
		c.rgb = mix(c.rgb, tell_color.rgb, tell_fill);
	}
	if (c.a > 0.0) {
		float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		c.rgb = mix(c.rgb, tint_color.rgb * (0.35 + lum * 1.1), tint_amount);
		c.rgb = mix(c.rgb, flash_color.rgb, flash_amount);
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
