## Backlog
- fixed: the nightly `life soak 10 min` counted 4 riders inside the car (main 7c27f613). The --life-soak rig moves the car itself, but car.gd's own physics step kept running: it moved the car a second time by `vel` (14 m/s, not the rig's 7) and turned `vel` its own way, so city life's look-ahead (the car's `vel`) pointed off the car's real line and riders were cleared off the wrong line. The rig now switches the car's physics step off while it drives. Real play is unaffected: there `vel` is the car's real motion.
- found: the same rig pattern (position and `vel` set by hand with the car's physics on) is in city_life.gd's `_zajac_rig_frame` (--zajac); no check counts overlaps there.

## Evidence
| run (10 min, --life-soak, main 161c92f) | overlaps | closest |
| --- | --- | --- |
| before | 4 | 2.30 m |
| bump carry off (diagnosis only) | 2 | 2.42 m |
| rig with the car's physics off | 0 | 2.73 m |

At each overlap the car had moved 0.70 m since the rider's last clear, across the line its `vel` predicted.
