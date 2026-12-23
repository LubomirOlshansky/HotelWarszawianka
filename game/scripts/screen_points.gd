extends RefCounted
## Loop 2e: the screen in points, Apple's unit for touch targets and text (44 pt is the
## smallest comfortable tap; 3 px a point on the iPhones the game targets), and the safe area
## (the Dynamic Island or notch, the rounded corners, the home indicator) in landscape.
##
## On a phone both come from the device. On a computer the window stands in for a phone: a
## window the size of a known iPhone's screen in landscape gets that iPhone's scale and safe
## area (2868x1320 is the 6.9" Pro Max, 956 x 440 pt with 62 pt each side and 21 pt at the
## bottom), any other window is taken as a phone 390 pt tall with no insets (the 6.1" class),
## so screenshots and the HUD check show what the phone would (a narrower window, 4:3 say,
## is taken as 667 pt wide instead; the iPads in the table are known too). In landscape iOS
## insets both sides the same, whichever side the island is on, so the layout holds turned
## either way.
##
##   var s := ScreenPoints.measure(get_viewport().get_visible_rect().size)
##   s["pt"]    pixels per point
##   s["safe"]  the safe area in pixels (Rect2)

const MacMode := preload("res://scripts/mac_mode.gd")

## Width x height in pixels (landscape) -> [pixels per point, left, right, top, bottom
## insets in points]. iPhones from the X on; the SE has no insets.
const PHONES := {
	Vector2i(2868, 1320): [3.0, 62.0, 62.0, 0.0, 21.0],   # 16 / 17 Pro Max
	Vector2i(2796, 1290): [3.0, 59.0, 59.0, 0.0, 21.0],   # 14 / 15 Pro Max, 15 / 16 Plus
	Vector2i(2778, 1284): [3.0, 47.0, 47.0, 0.0, 21.0],   # 12 / 13 Pro Max, 14 Plus
	Vector2i(2688, 1242): [3.0, 44.0, 44.0, 0.0, 21.0],   # XS Max, 11 Pro Max
	Vector2i(2622, 1206): [3.0, 62.0, 62.0, 0.0, 21.0],   # 16 / 17 Pro
	Vector2i(2556, 1179): [3.0, 59.0, 59.0, 0.0, 21.0],   # 14 Pro, 15, 15 Pro, 16
	Vector2i(2532, 1170): [3.0, 47.0, 47.0, 0.0, 21.0],   # 12, 13, 14, 12 / 13 Pro
	Vector2i(2436, 1125): [3.0, 44.0, 44.0, 0.0, 21.0],   # X, XS, 11 Pro
	Vector2i(2340, 1080): [3.0, 50.0, 50.0, 0.0, 21.0],   # 12 / 13 mini
	Vector2i(1792, 828): [2.0, 48.0, 48.0, 0.0, 21.0],    # XR, 11
	Vector2i(1334, 750): [2.0, 0.0, 0.0, 0.0, 0.0],       # SE (2nd, 3rd)
	# iPads (store listings, 2026-10-30): the App Store's iPad screenshots are rendered at these
	# sizes. Landscape, the status bar hidden: only the home indicator's 20 pt at the bottom.
	Vector2i(2752, 2064): [2.0, 0.0, 0.0, 0.0, 20.0],     # iPad Pro 13" (M4)
	Vector2i(2732, 2048): [2.0, 0.0, 0.0, 0.0, 20.0],     # iPad Pro 12.9", iPad Air 13"
	Vector2i(2420, 1668): [2.0, 0.0, 0.0, 0.0, 20.0],     # iPad Pro 11" (M4)
	Vector2i(2360, 1640): [2.0, 0.0, 0.0, 0.0, 20.0],     # iPad Air 11", iPad (10th)
}
## A window that is no known phone is taken as one this many points tall,
const DESKTOP_POINTS_TALL := 390.0
## and at least this many wide: the SE's width, the narrowest screen the HUD is laid out for.
## Without it a 4:3 window came out 520 pt wide and the pull-over card (about 610 pt) never
## found room, so it stayed hidden (store screenshots, 2026-10-30).
const DESKTOP_POINTS_WIDE := 667.0


## --hud-safe=TOP,BOTTOM (videos): the shares of the height Instagram's own buttons cover, kept free
## of the HUD on top of the phone's insets. Zero in the game.
static var film_safe := Vector2.ZERO


## {"pt": pixels per point, "safe": Rect2 in pixels, "insets": Vector4 (left, right, top,
## bottom) in pixels, "phone": a known iPhone size (or the device)}.
static func measure(size: Vector2) -> Dictionary:
	var pt := maxf(minf(size.y / DESKTOP_POINTS_TALL, size.x / DESKTOP_POINTS_WIDE), 0.5)
	var insets := Vector4.ZERO
	var phone := false
	if OS.has_feature("mobile"):
		pt = maxf(DisplayServer.screen_get_scale(), 1.0)
		if OS.has_feature("android"):
			pt = android_pt(DisplayServer.screen_get_dpi(), pt)
		var screen := DisplayServer.screen_get_size()
		var area := DisplayServer.get_display_safe_area()
		# The safe area is in the screen's pixels; the viewport may differ (k = 1 when it doesn't).
		var k := size.x / float(maxi(screen.x, 1))
		insets = Vector4(area.position.x * k, (screen.x - area.end.x) * k, area.position.y * k, (screen.y - area.end.y) * k)
		phone = true
	else:
		var known: Variant = PHONES.get(Vector2i(roundi(size.x), roundi(size.y)))
		if known != null:
			var p: Array = known
			pt = p[0]
			insets = Vector4(p[1], p[2], p[3], p[4]) * pt
			phone = true
	if MacMode.active():
		# Mac step 1 (mac_mode.gd): a laptop is seen from twice a phone's distance; its window is
		# taken as at most MAC_POINTS_TALL points tall (982 pt on a 14" MacBook drew the HUD half
		# the size it is on the phone), never under the window's own scale.
		pt = maxf(pt, size.y / MacMode.MAC_POINTS_TALL)
	insets.z += film_safe.x * size.y
	insets.w += film_safe.y * size.y
	var safe := Rect2(Vector2(insets.x, insets.z), size - Vector2(insets.x + insets.y, insets.z + insets.w))
	return {"pt": pt, "safe": safe, "insets": insets, "phone": phone}


## The least margin (points) a full-screen menu keeps from the screen's sides.
const MENU_MARGIN := 16.0


## The area a full-screen menu lays itself out in: the safe area, but never closer than MENU_MARGIN
## to the left and right edges. A phone without a notch (the SE, some Androids) reports no insets, and
## Pause, QUESTS and the map stood flush against the glass there (UI critique 2026-12-21).
static func menu_area(safe: Rect2, screen: Vector2, pt: float) -> Rect2:
	var left := maxf(safe.position.x, MENU_MARGIN * pt)
	var right := minf(safe.end.x, screen.x - MENU_MARGIN * pt)
	return Rect2(left, safe.position.y, maxf(0.0, right - left), safe.size.y)


## The least margin (points) a panel that runs down to the screen's foot keeps from it.
const MENU_FOOT := 10.0


## `area` ending at least MENU_FOOT above the glass: a phone with a home bar already does; without one
## the QUESTS list and card ran off the bottom edge (F 2026-12-22, "work on the insets as well").
static func above_foot(area: Rect2, screen: Vector2, pt: float) -> Rect2:
	return Rect2(area.position, Vector2(area.size.x, maxf(0.0, minf(area.end.y, screen.y - MENU_FOOT * pt) - area.position.y)))


## Perf thread (F 2026-11-20, "why are the controls smaller on Android"): Godot's Android screen
## scale is the density capped by the screen over an 800x600 window (Samsung A56, 1080 px tall at
## 450 dpi: min(2.81, 1080 / 600) = 1.8), so the HUD came out 40 % smaller than on an iPhone (3.0).
## An Android dp is 1/160 inch, an iOS point about 1/163: the density, dpi / 160, is the same unit.
## `scale` (Godot's) stays when the dpi is unknown.
static func android_pt(dpi: int, scale: float) -> float:
	if dpi < 120:
		return scale
	return clampf(dpi / 160.0, 1.0, 4.0)
