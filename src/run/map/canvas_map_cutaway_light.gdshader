// Light and darkness of the cellar cutaway (run-map.md "Presentation"): the
// rock is fully dark except around lights (the hero's lantern, lit and
// visited chambers, hearths). Light falls off in a few hard bands with an
// ordered dither on the game-pixel grid, so it reads as pixel art while the
// shapes underneath stay crisp at full resolution.
//
// Two terms, both banded:
// - Darkness: mixes the picture towards the act's dark colour. Near a light
//   the dark bands take a little of that light's warm colour (the warmth
//   lives in the shadow bands only; a fully lit pixel keeps its own colour).
// - Lift: a light raises the surfaces it falls on (art bible 4.6 rule 4:
//   lanterns are point lights tinted from the Hearthlight ramp), as a screen
//   blend so bright paint never blows out. Ink N1 is line work, not a
//   surface: a pixel as dark as Ink is never lifted, so every outline in a
//   lantern pool stays true Ink while the wall behind it brightens.
// The hero and his lantern are drawn above this overlay (map_view.gd), so
// neither the dither nor the light ever touches the figure.
//
// Author: run map module (P4a, round 3). Target: Compatibility renderer
// (GLES3 / WebGL2), one full-view quad, one screen read, at most 32 lights
// per fragment (a loop of 32 multiply-adds), comfortably inside the web
// budget.
shader_type canvas_item;

const int MAX_LIGHTS = 32;
// How far the dither may push a pixel across a band edge (fraction of a
// band): the darkness keeps a wide dithered fall-off, the lift a narrow one
// so a lit wall reads as hard bands rather than a haze.
const float DITHER_SPREAD = 0.9;
const float LIFT_DITHER = 0.35;
// Most of a dark band's colour a light's warmth may replace.
const float MAX_WARMTH = 0.45;
// How dark the warm colour in a shadow band is (fraction of the light's tint).
const float WARM_SHADOW = 0.32;
// Brightest channel below which a pixel counts as Ink (N1 is 0.07; the
// darkest ramp steps, M1, T1, V1 and Soot, sit at 0.10 to 0.13).
const float INK_LO = 0.078;
const float INK_HI = 0.1;
// The lift holds full strength over the inner part of a light's radius
// (1 / LIFT_FLAT of it), then falls off in bands: a lit wall, not a haze.
const float LIFT_FLAT = 2.0;
// How much of the light colour is white (the rest is the lights' tint).
const float LIFT_WHITE = 0.1;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;

group_uniforms geometry;
// Size of the overlay in game pixels.
uniform vec2 rect_size = vec2(468.0, 338.0);
// Each light: xy centre (game px, overlay space), z radius, w strength 0..1.
uniform vec4 lights[32];
// Each light's tint: rgb colour, a warmth (how much of the dark bands near it
// turn towards the tint, 0..1).
uniform vec4 tints[32];
// Each light's lift at its centre: the share of the light's colour screened
// over the surfaces it falls on (0.4 takes a near-black wall to a lit tan).
uniform float lifts[32];
uniform int light_count = 0;
group_uniforms look;
// Colour of unlit rock and how opaque the darkness gets.
uniform vec4 dark_colour : source_color = vec4(0.055, 0.04, 0.07, 1.0);
uniform float max_dark = 0.86;
// Number of light bands.
uniform float bands = 5.0;
// Size of one lift step (the lift is banded like the light).
uniform float lift_step = 0.1;
group_uniforms;

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int i = x + y * 4;
	float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[i] + 0.5) / 16.0;
}

void fragment() {
	vec2 px = floor(UV * rect_size);
	vec2 p = px + vec2(0.5);
	float unlit = 1.0;
	vec3 warm = vec3(0.0);
	float warm_sum = 0.0;
	float warm_a = 0.0;
	float lift = 0.0;
	vec3 lift_tint = vec3(0.0);
	float lift_sum = 0.0;
	for (int i = 0; i < MAX_LIGHTS; i++) {
		if (i >= light_count) {
			break;
		}
		vec4 l = lights[i];
		float d = length(p - l.xy) / max(l.z, 1.0);
		float k = clamp(1.0 - d, 0.0, 1.0);
		k = k * k * (3.0 - 2.0 * k) * l.w;
		unlit *= 1.0 - k;
		float wk = k * tints[i].a;
		warm += tints[i].rgb * wk;
		warm_sum += wk;
		warm_a = max(warm_a, wk);
		float lk = clamp((1.0 - d) * LIFT_FLAT, 0.0, 1.0) * l.w * lifts[i];
		lift = max(lift, lk);
		lift_tint += tints[i].rgb * lk;
		lift_sum += lk;
	}
	float lit = 1.0 - unlit;
	float b = bayer4(px) * DITHER_SPREAD;
	// Hard bands: quantise the light to BANDS steps; the 4 x 4 ordered
	// dither breaks each band edge into game pixels.
	float q = clamp(floor(lit * bands + b) / bands, 0.0, 1.0);
	float dark = max_dark * (1.0 - q);
	// The lift in whole steps, dithered at its edges the same way.
	float g = max(floor(lift / max(lift_step, 0.01) + bayer4(px) * LIFT_DITHER), 0.0) * lift_step;
	vec3 src = texture(screen_tex, SCREEN_UV).rgb;
	// Light colour: the lights' tint, normalised to its brightest channel
	// and a little washed to white.
	vec3 lt = mix(vec3(1.0), lift_tint / max(lift_sum, 0.0001), step(0.0001, lift_sum));
	lt = mix(lt / max(max(lt.r, max(lt.g, lt.b)), 0.001), vec3(1.0), LIFT_WHITE);
	float surface = smoothstep(INK_LO, INK_HI, max(src.r, max(src.g, src.b)));
	vec3 col = src + lt * g * (vec3(1.0) - src) * surface;
	// The dark bands take some of the nearby lights' warmth.
	vec3 tint = mix(dark_colour.rgb, warm / max(warm_sum, 0.0001), step(0.0001, warm_sum));
	vec3 shadow = mix(dark_colour.rgb, tint * WARM_SHADOW, min(warm_a, MAX_WARMTH));
	COLOR = vec4(mix(col, shadow, dark), 1.0);
}
