- With the camera behind the car you now meet street scenes on straight streets too, and they start while you can still see them.
- More people walk their dogs around Warsaw, even in the afternoon and late at night. Look for tiny dogs, big dogs and a dachshund in a red jumper.

## Backlog
- fixed: with the camera behind the car street scenes almost never appeared, because their places were judged as if seen from above
- fixed: check_city_life counted 6,000 empty frames as its wait for the path index, so a quick machine failed it

## Evidence
Bot drives in Behind (`tools/street_sample.sh`, seed 17), moments a minute before and after: Hoża 0.5 and 1.0,
Marszałkowska 1.0 and 1.25, Powiśle 1.0 and 1.0, Aleje 1.5 and 1.5. From above nothing changed (Marszałkowska 1.5 and
1.5, the same scenes). One drive each, so the direction is sure and the size is not. A scene now counts as seen only
within 70 m through this lens.
