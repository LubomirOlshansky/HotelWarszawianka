## Human-match profiles. The teammate uses the same profile at every opponent level.
extends RefCounted

const RIVALS: Array[Dictionary] = [
	{"speed": 0.90, "reach": 0.16, "interval": 12, "power_level": 0, "face": 0.018,
		"read_error": 0.40, "frame_error": 0.185, "wide_serve": 0.40, "inside_serve": 0.18,
		"aim": 0.45, "timing": 16.0, "glass": 0.35},
	{"speed": 0.99, "reach": 0.18, "interval": 10, "power_level": 1, "face": 0.012,
		"read_error": 0.235, "frame_error": 0.16, "wide_serve": 0.13, "inside_serve": 0.04,
		"aim": 0.56, "timing": 13.0, "glass": 0.295},
	{"speed": 1.06, "reach": 0.20, "interval": 8, "power_level": 2, "face": 0.007,
		"read_error": 0.166, "frame_error": 0.147, "wide_serve": 0.05, "inside_serve": 0.015,
		"aim": 0.76, "timing": 10.5, "glass": 0.205},
]
const PARTNER: Dictionary = {"speed": 0.96, "reach": 0.18, "interval": 10, "power_level": 1, "face": 0.012,
	"read_error": 0.24, "frame_error": 0.155, "wide_serve": 0.16, "inside_serve": 0.06,
	"aim": 0.53, "timing": 13.0, "glass": 0.25}
