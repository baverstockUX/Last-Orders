// Drains the colour from whatever is behind it (the natural 1 moment,
// NaturalBurst). amount 0 leaves the screen as it is, 1 is full grey.
// Compatibility renderer and web safe: one screen read, no loops.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = textureLod(screen_tex, SCREEN_UV, 0.0);
	float grey = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(c.rgb, vec3(grey), amount), 1.0);
}
