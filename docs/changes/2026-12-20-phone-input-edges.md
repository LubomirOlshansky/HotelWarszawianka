- Android Back steps out of COTAM or an app before putting the phone away. Controller focus stays on the feedback form while it is open.
- The open phone fits the window as it resizes, and a ringing call updates when you switch languages.
- Missed calls disappear when they expire, even with the phone open. Calling a bar-crawl group back reaches the same group for the same route.

## Evidence

| Review | Regression check |
| --- | --- |
| PH-04, PH-05/C02 | check_phone_hub |
| PH-06 | check_phone_hub, check_hud |
| PH-07 | check_call_cards |
| PH-08 | check_phone_hub, check_activity |
| B04 | check_activity, check_bar_crawl |
| PH-09/C10 | check_phone_hub |
