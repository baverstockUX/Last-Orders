shader_type canvas_item;
// Backdrop value cap (art bible 4.5, art round 2): a far or mid backdrop
// pixel brighter than luma `cap` (after the layer's shade, before the room
// tint) is scaled down to it, hue kept. Darker pixels pass unchanged.

uniform float cap = 1.0;

void fragment() {
	vec4 c = COLOR; // already the texture times the modulate
	float l = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
	if (l > cap) {
		c.rgb *= cap / l;
	}
	COLOR = c;
}
