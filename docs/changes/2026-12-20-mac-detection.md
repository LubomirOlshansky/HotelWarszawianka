- On a Mac, the game now knows it is on a Mac: a larger interface, the Mac's own picture quality, and the touch buttons step aside when you drive with the keyboard.

## Backlog
- fixed: Mac detection never fired: macOS presents the iPhone app as an iPad (F's M4 Pro sent iPad8,6), and every iPad id was turned away before the GPU was read (MAC-1)
- fixed: base M1/M2 Macs got Ultra, not High: Godot's GPU name ends in "(Apple7)"
- fixed: no iOS event carried a gpu: the "(AppleN)" suffix made the slug empty
- found: known gap: a Mac that presents as an M-chip iPad id (iPad13,x or later) still reads as an iPad; after the merge read PostHog model/gpu/platform from other Apple-silicon Macs and widen the rule if one shows up
- found: the Mac's input routes, map zoom and title fit (MAC-2..6), PRs to follow from the Mac review

## Roadmap
- added: "The iPhone app plays well on Apple-silicon Macs (detection proved on a Mac run)"

## Evidence
- Analytics: from this merge Macs move from `platform=ios` (with an iPad model) to `platform=mac_ios_app`; iOS events carry `gpu` from now on.
