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
