- The street under the glass bridge on Plac Krasińskich is whole: you can drive straight through from the square to Bonifraterska, and so does the traffic.
- Small clipped trees stand in front of the Supreme Court's green columns.

## Backlog

- fixed: the street under the Institute of National Remembrance's bridge had a 14 m hole (no asphalt, kerbs, pavement or lanes), because the bake leaves out every way OSM tags `tunnel=building_passage`. `tools/open_passages.py` joins the ones whose building is modelled open, one table entry a place, with a check that they stay joined (verify step `openpassages`)
- found: 20 more streets are cut the same way under a building (`python3 -I tools/open_passages.py --list`; Ciepła, Kozia, Bagno, Widok and Warecka among them); each needs its house opened at street level before its road can be joined
