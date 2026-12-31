- At night the windows of ordinary homes, offices and towers show real rooms: lamps, curtains, furniture, TVs, office ceilings and desks (graphics Ultra and Max).

## Backlog
- found: the rooms cost 0.7 to 2 ms of GPU at High on the Samsung A56 even where none is drawn, so High keeps plain windows; the next thing to try is packed data with homes only
- found: shop fronts, LED walls and signs are too bright beside the lived-in windows; needs its own small change judged by eye

## Evidence
Samsung A56, High, night, view of an old street, GPU ms against main's shader (18.68), two rounds:

| Wall shader | Difference |
| --- | --- |
| Room code compiled out (Low, Medium and High here) | +0.08 |
| Rooms, first version | +1.98 |
| Only the extra maths, no room drawn | +1.11 |
| Rooms only in lit windows | +1.71 |
| Lit home windows only | +0.71 |
| Rooms, data packed (Ultra and Max here) | +0.95 |

Low (main 10.08, here 9.90) and Medium (11.18, here 11.20) are no slower.
