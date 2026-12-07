class_name GentleMoonIcon
extends Control
## The Gentle Nights mark: a candlelit crescent moon, hand-placed pixels in
## the art bible palette ([constant PixelIcon.COLOURS], 1 px Ink outline).
## Drawn whole-pixel at the largest whole scale that fits the control.
## [codeblock]
## var moon := GentleMoonIcon.new()
## moon.custom_minimum_size = Vector2(24, 24)
## [/codeblock]

## 12 x 12 rows; characters map through PixelIcon.COLOURS ("." clear).
const ROWS: PackedStringArray = [
	"....kkkk....",
	"..kktttk....",
	".kthtkk.....",
	".khtk.....k.",
	"khtk.....kSk",
	"khtk......k.",
	"khhtk.......",
	"khhttk....kk",
	".khhttkkkktk",
	".kohhhtttthk",
	"..kkoohhhkk.",
	"....kkkkk...",
]


func _draw() -> void:
	var w: int = ROWS[0].length()
	var h: int = ROWS.size()
	var px: int = maxi(1, floori(minf(size.x / float(w), size.y / float(h))))
	var origin: Vector2 = ((size - Vector2(w * px, h * px)) * 0.5).floor()
	for y: int in h:
		var row: String = ROWS[y]
		for x: int in w:
			var ch: String = row[x]
			if ch == "." or not PixelIcon.COLOURS.has(ch):
				continue
			draw_rect(Rect2(origin + Vector2(x * px, y * px), Vector2(px, px)), PixelIcon.COLOURS[ch])
