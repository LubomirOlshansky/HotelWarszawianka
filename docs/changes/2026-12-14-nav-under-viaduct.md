- Navigation under bridges: the street name at your turn no longer blinks on and off under a viaduct, and inside a roundabout the exit number by the car stays when a bridge hides the exit's name.

## Backlog
- fixed: F 14 Dec (build 21 candidate, Rondo Czterdziestolatka under the Jana Pawła II viaduct): the turn-entrance street name blinked as the camera's sightline grazed the deck's edge (now held steady for 0.3 s, target_route.gd ENTRANCE_STEADY_S), and round the roundabout (distance 0 from entry to exit) a hidden exit name left no cue by the car (hud.gd fallback now covers rings); guarded in check_hud
- found: the yellow "where is my car" marker over the car shows whenever the view is wider than 55 m, so the speed zoom lights it while driving fast (F asked what it is)
