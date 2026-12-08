shader_type canvas_item;
// Art round 5 (lane combat): a canvas item that every 2D light skips while
// the room tint (CanvasModulate) still applies. The one-way plank layer
// wears it, so a candle standing on a plank cannot add its light to the
// plank's wood and push it to near white (art bible 4.5 value order).

void light() {
	LIGHT = vec4(0.0);
}
