shader_type canvas_item;
// Player death: the room drains of colour towards the warm candle palette
// (a duotone from warm_dark to warm_light by brightness). Drawn by a full
// screen ColorRect on a CanvasLayer between the world and the HUD, so the
// HUD keeps its colours. Reads the screen texture, which the Compatibility
// renderer (and so the web build) supports for canvas items; no bus effects,
// no post-process environment.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
// 0 leaves the room untouched, 1 is the full duotone.
uniform float amount : hint_range(0.0, 1.0) = 0.0;
// How much darker the fully drained room is (0 none, 1 black).
uniform float dim : hint_range(0.0, 1.0) = 0.0;
uniform vec3 warm_dark : source_color = vec3(0.165, 0.078, 0.059);
uniform vec3 warm_light : source_color = vec3(0.957, 0.929, 0.882);

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 warm = mix(warm_dark, warm_light, l);
	COLOR = vec4(mix(c, warm, amount) * (1.0 - dim * amount), 1.0);
}
