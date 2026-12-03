- On a Mac keyboard, A / D and the arrow keys now steer smoothly: a tap nudges the car, a held key turns in fully, instead of every press jerking the wheel to full lock.

## Backlog
- fixed: Mac (iPhone app on a MacBook): keyboard steering in Classic gave full lock on the first frame of a key press
- found: Godot's iOS driver has no pressesCancelled handler, so a key cancelled by the system (not a focus loss) could stay held; watch for it on the Mac

## Roadmap
- no line to tick: a Mac input fix (Mac step 2, the native build and desktop HUD, stays in the backlog)
