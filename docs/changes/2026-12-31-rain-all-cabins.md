- Rain streams past the car as you drive, in the views behind and inside it. Tyres throw up a little water, and wet asphalt catches the glow of your tail lights at night.
- Rain beads and working wipers now reach all ten cars. Drops are easier to see on Low and Blocks.
- Inside, hear the rain on the roof and glass and the wipers brushing past. The street sounds quieter through the glass.

## Roadmap
- added: "Driving rain in Behind and Inside, with wheel spray and wet tail-light reflections"

## Evidence

- Weather integrates the streak phase from camera-relative travel, so a change of speed bends the streaks without a jump. Wheel spray reads the same streamed surface slices as the street shaders and shares one draw with the wet tail-light marks.
- The seven new pairs of wipers share the pane fit and stroke clock. Low and Blocks use one painted layer with larger drops, sized in internal pixels.
- The first phone run put the windscreen at +0.36 ms of GPU time on the Galaxy A56 at High, over the 0.25 ms limit. It now reads the screen once per drop instead of three times, never reads depth, and does no drop work on freshly wiped glass or outside the wipers' reach. `--glass=simple` and `--rain-look=nospray|flat` compare the costs on a phone. Measured on 04558f045: +0.22 ms GPU for the glass and +0.04 ms for the rain and spray behind the car on the A56 at High; no extra GPU on the Nothing Phone at Low.
- The six original mono sounds add 238 KiB of WAV and 50 KiB of imported resources.

## Backlog

- found: rain falls inside Mirek's drive-in bay, under its frame.
- found: the tail lights' painted marks behind a car that stands at night are two hard red triangles at Low (models.gd `_tail_streaks`).
