- If you drive away from your first kebab for good, the order now ends by itself and Kebabulo calls.

## Backlog
- fixed: the guided first order had no end for a player who only drives on. The 45 s without progress began again at every shorter road to the door, also in circles, so Kebabulo never called (night test of 27 December, row F8)

## Evidence
- Owner: `jobs.gd` (`_first_help`). The customer still walks closer twice. After that, 200 m or more away for 45 s and two turns back driven past end the order quietly (`first_drop`, reason `drove_off`).
- Guard: `check_job_play.gd`: who drives past every turn back is let go, who follows the arrow the long way round keeps the kebab.
- Played in the cloud from the title: a driver who turned away again and again lost the order 130 s after GO, and Kebabulo called about 20 s later. Three others who drove off reached the customer on their way and were paid.
