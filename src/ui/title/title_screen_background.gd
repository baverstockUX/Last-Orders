class_name TitleScreenBackground
extends RefCounted
## Which painting the title shows (balance.ui.title.background names an
## entry of balance.ui.title.backgrounds). Pure data: unit-tested without a
## scene.
## [codeblock]
## var bg: Dictionary = TitleScreenBackground.pick(title_cfg, debug_override)
## art.texture = load(str(bg.get("art", fallback_path)))
## [/codeblock]


## The chosen entry of [param cfg]'s "backgrounds" (the title block): the
## one "background" names, or [param override] when that names one (the
## debug argument). It holds the "art" path, whether the cellar is
## "painted" in, and then the "light", "creature" and "roots" patches and
## the "rain_rects" the cellar's light colours. Empty when there is none
## (the title then uses its calm painting).
static func pick(cfg: Dictionary, override: String = "") -> Dictionary:
	var listed: Variant = cfg.get("backgrounds", {})
	var all: Dictionary = listed if listed is Dictionary else {}
	var id: String = override if all.has(override) else str(cfg.get("background", ""))
	var entry: Variant = all.get(id, {})
	return entry if entry is Dictionary else {}


## [param listed] ([[x, y, w, h], ...] in art px) as rects; anything else
## in the list is skipped.
static func rects(listed: Variant) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if listed is Array:
		for r: Variant in (listed as Array):
			if r is Array and (r as Array).size() >= 4:
				out.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
	return out
