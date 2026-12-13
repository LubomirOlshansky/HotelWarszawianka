- The English kebab order card now says who it is for and where to drive.
- The "slow down, it lifts off" hint now comes in time for the first kebab stand, and only while you drive towards it.
- A locked helicopter stays locked from the keyboard and the gamepad too.
- The steering hint stays on screen until you actually steer or press gas.
- Clearer mission words: Kemal's ring, Bartek's tow, the rescue's HELI hints, the ŁUBER pick-up, the boat race rules, the chair race.

## Backlog
- fixed: EN kebab card had no customer or address (onboarding plan 13 Dec, phase 1 item 1)
- fixed: stand lift-off line at 13 m/s while the stand takes the order below 12 m/s (any speed in between was refused silently)
- fixed: H key and pad bypassed the locked HELI chip (main.gd asked first10.heli_locked(), which always said false); dead first10 heli lock removed
- fixed: loading tip "HELI works anywhere" contradicted the locked chip on a fresh save
- fixed: any tap (toast, menu, Skip) hid the ghost finger and counted as the first input
- fixed: Bartek's tow call and payout pitched padel even after that chapter was done
