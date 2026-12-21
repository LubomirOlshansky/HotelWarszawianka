# Night reel rig: the exact cameras of F's numbered video (not for merge)

F picked shots by the numbers in the cloud videos `night-takes-numbered.mp4` (t001-t084) and
`night-takes-85-108.mp4` (t085-t108). Take N in those videos is entry `tNNN` in `takes100.json`
(path `line`, `speed`, `start`, `len`, `cam` = mode/yaw/pitch/size/lead, optional `flags`, `date`, `amb`, `keep`).

F's picks (F's own words, 20 Dec 22:27-23:16Z):
| F's number | take | place |
| 7 | t007 | Most Świętokrzyski, side |
| 14 | t014 | Powiśle station, wide |
| 27 | t027 | Palm, Rondo de Gaulle'a (+ ambulance: t162/t163, `--ambulance=on`, field amb) |
| 31 | t031 | Nowy Świat bars, side |
| 46 | t046 | Plac Konstytucji, MDM side (runtime path + AW_MDM_ONLY, mdm-only.diff) |
| V1 10-11 | t145 | MDM follow (runtime path + AW_MDM_ONLY) |
| V1 19 | t146 | Plac Trzech Krzyży, St Alexander's |
| 70, 72 | t070, t072 | Pod Gigantami (F wants other angles too) |
| 89 (maybe) | t089 | Plac Na Rozdrożu chase |
| 107 | t107 | Police lights by LUSTERKO |

How it renders (take100.sh): the rig is `promo_reel_night.gd`, wired into `promo_mode.gd` (rig-local.diff
also holds the people mute, AW_NO_PALM_SIGN, AW_SCENE_ANY and rain-streak patches). Flags:
`--nosave --nohud --notitle --no-touch --no-input [--prebuilt] --quality=max --time=night --clock=02:00
--date=20261204 --weather=rain --wet-hold=0.45,1 --people=60 --cam=X,Z --reel=night,takes100.json,tNNN,quit`
plus the take's `flags` (default `--crash=0`), env `AW_NO_PALM_SIGN=1 AW_MDM_ONLY=1 AW_MUTE_PEOPLE=0.65`.
The reel starts after 60 lead-in frames. Grade B = fastgrade.py (or the in-game `--grade=taco`).
