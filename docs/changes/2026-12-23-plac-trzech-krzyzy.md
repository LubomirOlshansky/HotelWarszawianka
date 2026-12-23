- Plac Trzech Krzyży looks like the real square: lime trees, flower beds, old-style lamps, café tables and a wedding at the church.
- Ten houses round plac Trzech Krzyży are built from photos, from the rounded corner of Nowy Świat 2 to the netted ruin on Mokotowska.

## Backlog
- fixed: a house with a bent outline kept its old measured roof standing through the new model (Książęca 6); guarded in check_sites
- found: the 3D view of plac Trzech Krzyży is older than the 2023-25 rebuild, so its ground can't be used

## Evidence
Probe on the prebuilt city, main against this branch, High, summer noon, no traffic (cloud llvmpipe, so only the counts are comparable):

| spot | main pass | shadow pass | triangles, all passes |
| --- | --- | --- | --- |
| -106,625 heading 0 | 52 → 57 draws | 26 → 31 draws | 1.00 → 1.11 M |
| -138,540 heading 180 | 51 → 56 draws | 24 → 29 draws | 0.98 → 1.08 M |
