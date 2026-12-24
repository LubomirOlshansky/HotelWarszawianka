## Backlog
- fixed: the pixel scenes, the club game and padel had no shared rules for pixel art; they are eight rules in the skill `pixel-scene` now, with `tools/pixel_scenes/style_check.py` to measure a picture against them

## Evidence
`python3 tools/pixel_scenes/style_check.py` on the late striker's two films (the look F picked): OK, 51 pictures, up to 85 colours in one.
Not a CI step: the drawing tools need numpy and Pillow, which CI doesn't have.
