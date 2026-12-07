// Draw-time regrade of an event's painted plate (event_plate_grade.gd):
// a levels lift (black point, white point), a gamma that opens the
// mid-tones and a slight warm tint. The plate PNGs stay as painted.
//
// Target: Compatibility renderer (GLES3 / WebGL2). One texture read, one
// pow and one multiply per fragment on a 256 x 192 quad.
shader_type canvas_item;

// Source value that becomes black, and the one that becomes white.
uniform float black_point : hint_range(0.0, 0.4) = 0.0;
uniform float white_point : hint_range(0.6, 1.0) = 1.0;
// Above 1 lifts the mid-tones, below 1 deepens them.
uniform float gamma : hint_range(0.5, 2.5) = 1.0;
// Per-channel multiplier after the levels (warm: a little more red, less blue).
uniform vec3 tint = vec3(1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 v = clamp((c.rgb - vec3(black_point)) / max(white_point - black_point, 0.001), 0.0, 1.0);
	v = pow(v, vec3(1.0 / max(gamma, 0.01))) * tint;
	// COLOR already holds the texture colour here, so it is replaced, not
	// multiplied (the node's modulate is applied after this function).
	COLOR = vec4(clamp(v, 0.0, 1.0), c.a);
}
