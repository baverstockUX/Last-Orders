class_name BondIconSheet
extends Control
## Debug sheet of every bond icon for review (art critics, evidence): each
## keepsake icon at 16 px (3x and 1x in its HUD locket) and its 12 px version with its name and family, the tankard pips at
## every step, and the HUD badge. Opened by [code]--tavern-demo=bond_icons[/code].

const BG := Color("#1C1622")


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(640, 360)), BG)
	var db: GameDb = KeepsakeBadge.live_db()
	var font: Font = ThemeDB.fallback_font
	var x: float = 16.0
	var y: float = 16.0
	draw_string(font, Vector2(x, y + 8), "Keepsakes", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiPalette.HONEY)
	y += 18.0
	var i: int = 0
	var entries: Array = db.entries(&"keepsakes") if db != null else []
	for k: Dictionary in entries:
		var cx: float = x + float(i % 3) * 204.0
		var cy: float = y + float(i / 3) * 76.0
		draw_rect(Rect2(Vector2(cx, cy), Vector2(196, 70)), Color("#2E2536"))
		var tex: Texture2D = BondGlyphs.keepsake_texture(k, BondGlyphs.SIZE_BIG)
		draw_texture_rect(tex, Rect2(Vector2(cx + 6, cy + 11), Vector2(48, 48)), false)
		# The hand-drawn 12 px icon (tavern panels) and the HUD locket at 1x.
		draw_texture(BondGlyphs.keepsake_texture(k), Vector2(cx + 60, cy + 54))
		draw_texture(KeepsakeBadge.locket_texture(), Vector2(cx + 172, cy + 44))
		draw_texture(tex, Vector2(cx + 174, cy + 46))
		draw_string(font, Vector2(cx + 60, cy + 22), str(k.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UiPalette.BONE)
		draw_string(font, Vector2(cx + 60, cy + 36), str(k.get("family", "")).capitalize(), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UiPalette.STRAW)
		draw_string(font, Vector2(cx + 76, cy + 64), "from " + str(k.get("patron", "")).capitalize(), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#988C94"))
		i += 1
	var ty: float = y + 2.0 * 76.0 + 8.0
	draw_string(font, Vector2(x, ty + 8), "Bond steps (tankard pips, 1x and 2x)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiPalette.HONEY)
	for s: int in 5:
		BondGlyphs.draw_pips(self, Vector2(x + 30 + s * 70, ty + 28), s, 1)
	for s: int in 5:
		BondGlyphs.draw_pips(self, Vector2(x + 48 + s * 116, ty + 56), s, 2)
	draw_texture_rect(BondGlyphs.texture(&"travel_light", BondGlyphs.SIZE_BIG), Rect2(Vector2(x, ty + 76), Vector2(32, 32)), false)
	draw_string(font, Vector2(x + 44, ty + 98), "Travel light", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UiPalette.BONE)
