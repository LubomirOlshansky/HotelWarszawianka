class_name PixelReel
extends Resource
## One pixel-art scene as it is stored (tools/pixel_scenes/pack.gd writes it, pixel_scene.gd plays it):
## the first picture whole, then for each next one only the pixels that changed. Lossless WebP, so 58
## pictures of 768 x 352 take 0.1 to 0.4 MB, and only the one on the screen is unpacked.

@export var size := Vector2i(768, 352)
@export var fps := 10.0
## The first picture (WebP).
@export var first := PackedByteArray()
## Picture by picture: the box that changed (WebP, clear where nothing did), empty when nothing changed.
@export var frames: Array[PackedByteArray] = []
## Where each box goes: x, y pairs in the scene's pixels.
@export var at := PackedInt32Array()


## This reel being played: the picture on the screen and the changes played onto it so far. One for each place that shows it.
class Player:
	var image: Image
	var frame := 0
	var _reel: PixelReel

	func _init(reel: PixelReel) -> void:
		_reel = reel
		image = _unpack(reel.first)

	func count() -> int:
		return _reel.frames.size()

	## Plays the changes up to picture `n` onto `image`; back to the first picture when `n` lies behind. False: nothing new.
	func show(n: int) -> bool:
		n = clampi(n, 0, count() - 1)
		if n == frame:
			return false
		if n < frame:
			frame = 0
			image = _unpack(_reel.first)
		while frame < n:
			frame += 1
			if not _reel.frames[frame].is_empty():
				var box := _unpack(_reel.frames[frame])
				image.blend_rect(box, Rect2i(Vector2i.ZERO, box.get_size()), Vector2i(_reel.at[frame * 2], _reel.at[frame * 2 + 1]))
		return true

	func _unpack(bytes: PackedByteArray) -> Image:
		var img := Image.new()
		img.load_webp_from_buffer(bytes)
		img.convert(Image.FORMAT_RGBA8)
		return img


func player() -> Player:
	return Player.new(self)
