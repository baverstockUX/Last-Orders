// canvas_ui_logo_gilt: technical-artist, Last Orders (2026-12-06).
// Target: Compatibility renderer (WebGL 2 and OpenGL 3.3), canvas_item, on
// the title's Logo Label only. Budget: one colour compare and one mix per
// glyph pixel; nothing else on screen uses it.
//
// Gilds the painted-sign lettering: the letters' fill (recognised by the
// Label's font colour, Hearthlight H5) runs from Spark at the top of the
// letters through H5 to Gold at the baseline, like gold leaf catching the
// candle above. The outline and shadow passes keep their own colours.
// heat (TitleSequence.logo_heat): the title's opening strikes the letters in
// with lightning; 3 is white hot (flat Candle), 2 and 1 the afterglow (the
// gilt one step hotter, then half a step), 0 the usual gilt. Whole steps
// only, no blend over time.
// under (TitleThreat.logo_under): the cellar's light from below on the big
// beat; 1 turns the letters' bottom edge Cellar Mould, 2 a deeper band
// with the edge one step brighter. Whole bands, no blend.
shader_type canvas_item;

group_uniforms palette;
// The LabelSettings font colour, to tell the fill from the outline passes.
uniform vec4 fill_key : source_color = vec4(1.0, 0.710, 0.302, 1.0);
uniform vec4 top_colour : source_color = vec4(1.0, 0.886, 0.478, 1.0);
uniform vec4 mid_colour : source_color = vec4(1.0, 0.710, 0.302, 1.0);
uniform vec4 bottom_colour : source_color = vec4(0.969, 0.631, 0.231, 1.0);
uniform vec4 hot_colour : source_color = vec4(0.957, 0.929, 0.882, 1.0);
uniform vec4 glow_colour : source_color = vec4(1.0, 0.910, 0.690, 1.0);
uniform int heat = 0;
uniform vec4 under_colour : source_color = vec4(0.722, 0.698, 0.329, 1.0);
uniform vec4 under_edge_colour : source_color = vec4(0.863, 0.851, 0.557, 1.0);
uniform int under = 0;
group_uniforms layout;
// The letters' top and baseline in the Label's own px (cap height band).
uniform float top_y = 12.0;
uniform float bottom_y = 58.0;
group_uniforms;

varying vec4 v_colour;
varying float v_y;

void vertex() {
	v_colour = COLOR;
	v_y = VERTEX.y;
}

void fragment() {
	vec3 d = v_colour.rgb - fill_key.rgb;
	if (dot(d, d) < 0.004) {
		float k = clamp((v_y - top_y) / max(bottom_y - top_y, 1.0), 0.0, 1.0);
		vec3 g = k < 0.5 ? mix(top_colour.rgb, mid_colour.rgb, k * 2.0) : mix(mid_colour.rgb, bottom_colour.rgb, (k - 0.5) * 2.0);
		if (heat >= 3) {
			g = hot_colour.rgb;
		} else if (heat == 2) {
			g = k < 0.5 ? hot_colour.rgb : glow_colour.rgb;
		} else if (heat == 1) {
			g = k < 0.34 ? glow_colour.rgb : (k < 0.67 ? top_colour.rgb : mid_colour.rgb);
		}
		if (under >= 2 && k > 0.62) {
			g = k > 0.8 ? under_edge_colour.rgb : under_colour.rgb;
		} else if (under == 1 && k > 0.8) {
			g = under_colour.rgb;
		}
		COLOR.rgb = g;
	}
}
