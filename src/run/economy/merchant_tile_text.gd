class_name MerchantTileText
extends RefCounted
## Fits a stock name beside the icon slot of a Merchant card: two lines at
## most, inside a fixed box, so the name never runs onto the price row
## (owner playtest 2026-12-07: "Leaky Coin Purse" wrapped to three lines over
## "81 gold"). The name is tried in the card's own face first, then in
## smaller steps (the same face at Text size 100%, then the pixel body face
## at 2x and 1x: a pixel font is only crisp at whole multiples of its native
## size, so a "smaller step" is the next crisp face, never a fraction); if
## even the smallest step needs a third line, the second line ends in an
## ellipsis and the info plate under the cards still gives the full name.
## [codeblock]
## var steps: Array[Dictionary] = MerchantTileText.steps(UiThemeBuilder.live_text_pct())
## var fit: Dictionary = MerchantTileText.fit("Leaky Coin Purse", steps, 68.0, 36.0)
## label.text = fit["text"]  # "Leaky Coin\nPurse"
## [/codeblock]

## What ends a name that had to be cut.
const ELLIPSIS: String = "..."
## Lines a name may take on a card.
const MAX_LINES: int = 2


## The faces a name may be set in at Text size [param pct] in font
## [param style] (the live style when empty), largest first: each entry is
## {"font": Font, "size": int, "cap": float}. The first is the card's own
## Micro face; every later one has a smaller cap height.
static func steps(pct: int, style: StringName = &"") -> Array[Dictionary]:
	var s: StringName = style if style != &"" else UiFonts.live_style()
	var raw: Array[Dictionary] = []
	for p: int in [pct, 100]:
		raw.append(_step(UiFonts.font_for(&"micro", s, p), UiThemeBuilder.role_size(&"micro", p, s)))
	if UiFonts.is_pixel(&"micro", s, pct):
		var body: Font = UiFonts.family_font(UiFonts.BODY)
		var native: int = int(UiFonts.NATIVE[UiFonts.BODY])
		for k: int in [2, 1]:
			raw.append(_step(body, native * k))
	else:
		raw.append(_step(UiFonts.font_for(&"micro", s, 100), UiThemeBuilder.MIN_FONT_SIZE))
	var out: Array[Dictionary] = [raw[0]]
	for i: int in range(1, raw.size()):
		if float(raw[i]["cap"]) < float(out[out.size() - 1]["cap"]) - 0.01:
			out.append(raw[i])
	return out


static func _step(font: Font, size: int) -> Dictionary:
	return {"font": font, "size": size, "cap": UiFonts.font_cap(font, size)}


## [param name] set in the first of [param p_steps] that takes it in
## [constant MAX_LINES] lines or fewer inside [param width] x [param height]
## game px ([param line_spacing] px between lines). Returns {"text" (lines
## joined by a newline), "font", "size", "lines" (int), "truncated" (bool),
## "step" (index used)}. When no step fits, the last one is used and the
## final line is cut to end in [constant ELLIPSIS].
static func fit(name: String, p_steps: Array[Dictionary], width: float, height: float, line_spacing: float = 0.0) -> Dictionary:
	var last: int = p_steps.size() - 1
	for i: int in p_steps.size():
		var font: Font = p_steps[i]["font"]
		var size: int = int(p_steps[i]["size"])
		var lines: PackedStringArray = wrap_name(name, font, size, width)
		var room: int = mini(MAX_LINES, lines_that_fit(font, size, height, line_spacing))
		if lines.size() <= room and widest(lines, font, size) <= width:
			return {"text": "\n".join(lines), "font": font, "size": size, "lines": lines.size(), "truncated": false, "step": i}
		if i == last:
			var cut: PackedStringArray = truncate(lines, maxi(room, 1), font, size, width)
			return {"text": "\n".join(cut), "font": font, "size": size, "lines": cut.size(), "truncated": true, "step": i}
	return {"text": name, "font": null, "size": 0, "lines": 1, "truncated": false, "step": -1}


## How many lines of [param font] at [param size] fit in [param height] px.
static func lines_that_fit(font: Font, size: int, height: float, line_spacing: float = 0.0) -> int:
	var h: float = font.get_height(size)
	if h <= 0.0:
		return 0
	return int(floorf((height + line_spacing) / (h + line_spacing)))


## [param name] broken greedily into lines no wider than [param width]: at
## spaces, and after a hyphen inside a word ("Wine-" / "Stained"). A single
## piece wider than [param width] keeps its own (too wide) line.
static func wrap_name(name: String, font: Font, size: int, width: float) -> PackedStringArray:
	var lines: PackedStringArray = []
	var line: String = ""
	for piece: Array in pieces(name):
		var word: String = piece[0]
		var glue: String = "" if line.is_empty() else str(piece[1])
		if line.is_empty() or text_width(line + glue + word, font, size) <= width:
			line += glue + word
		else:
			lines.append(line)
			line = word
	if not line.is_empty():
		lines.append(line)
	return lines


## The breakable pieces of [param name]: [[piece, glue]], where glue is what
## joins the piece to the one before it on the same line (a space, or
## nothing after a hyphen).
static func pieces(name: String) -> Array[Array]:
	var out: Array[Array] = []
	for word: String in name.split(" ", false):
		var parts: PackedStringArray = word.split("-")
		for i: int in parts.size():
			var p: String = parts[i] + ("-" if i < parts.size() - 1 else "")
			if p.is_empty():
				continue
			out.append([p, " " if i == 0 else ""])
	return out


## The width of the widest of [param lines], game px.
static func widest(lines: PackedStringArray, font: Font, size: int) -> float:
	var w: float = 0.0
	for l: String in lines:
		w = maxf(w, text_width(l, font, size))
	return w


## The first [param keep] of [param lines], the last of them ending in
## [constant ELLIPSIS] when anything was dropped or it is too wide for
## [param width].
static func truncate(lines: PackedStringArray, keep: int, font: Font, size: int, width: float) -> PackedStringArray:
	var out: PackedStringArray = lines.slice(0, keep)
	if out.is_empty():
		return out
	var dropped: bool = lines.size() > keep
	var i: int = out.size() - 1
	if dropped:
		# Take what follows too, so the cut falls where the room runs out.
		out[i] = out[i] + " " + " ".join(lines.slice(keep))
	if dropped or text_width(out[i], font, size) > width:
		var s: String = out[i]
		while s.length() > 1 and text_width(s.strip_edges() + ELLIPSIS, font, size) > width:
			s = s.substr(0, s.length() - 1)
		out[i] = s.strip_edges() + ELLIPSIS
	for j: int in i:
		var t: String = out[j]
		while t.length() > 1 and text_width(t, font, size) > width:
			t = t.substr(0, t.length() - 1)
		out[j] = t
	return out


## The width of [param text] in [param font] at [param size], game px.
static func text_width(text: String, font: Font, size: int) -> float:
	if font == null or text.is_empty():
		return 0.0
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x
