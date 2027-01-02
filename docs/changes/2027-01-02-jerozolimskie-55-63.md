- The avenue’s old shopfronts between Pankiewicza and Emilii Plater have their round windows, deep gateways and corner café.

## Backlog

- fixed: Ground floors at Aleje Jerozolimskie 55–63 were flat, dark and out of step with the street.
- found: The configured prebuilt map reproduces 97 existing venue-sign survey failures in `check_parodies`. The eight new inscriptions clear the denylist.

## Evidence

The fitted fronts use the existing façade and GroundKit geometry in one mesh per site. The
comparison sheets in `build/r3b/` show the two driving directions, 20 m out and 5 m up at
35° to the wall, a straight view and reference photos. The night panels approximate vertex
lighting. The review shortened the lounge entrance, refined the passage and rail at No. 59,
raised the contrast of the signs, and simplified the rustication behind the named leases.

Nos. 61 and 63 share one site key. The triangle counts below use the flat-map mesh-budget
probe, with the separately drawn chain front excluded.

| Site | Before | After | Added |
| --- | ---: | ---: | ---: |
| `jerozolimskie_55` | 2,935 | 4,604 | 1,669 |
| `jerozolimskie57` | 2,460 | 3,939 | 1,479 |
| `jerozolimskie_59` | 1,203 | 2,330 | 1,127 |
| `jerozolimskie_61` | 2,693 | 5,698 | 3,005 |
| **Total** | **8,291** | **16,571** | **8,280** |

Splitting the shared mesh by triangle centre at the party wall gives 1,082 → 1,717
triangles for No. 61 and 1,611 → 3,981 for No. 63. The terrain build added 8,252 overall.
All four avenue collision spans match the baseline. A pavement sample across 32 emitted
avenue display or passage mouths put their sills and thresholds 0.025–0.135 m above the
highest pavement sample. The FROGS fit and the KÓŁKA and KEBAB FM roof geometry match
the baseline dumps. The recessed lamps and letter strokes use vertex colours, and the
façade continues to use the existing material and draws. The game views and benchmark
need the renderer.

### Replaced geometry at 38e51b37135c

| Before line in `jerozolimskie.gd` | Geometry removed or replaced | Why |
| --- | --- | --- |
| 167–188 | Shared invented-lease helper, including its default bright fascia letters, glass profile, shelf silhouettes and optional awning | All five old lease calls were replaced with the surveyed rooms and signs. |
| 866–869, 894–895, 899, 905–907, 936 | No. 63 solid avenue foot and part of the owned west foot, old bands and course, first-upper windows, two solid first-upper balcony fronts, five generic shop panes, and two lowest Emilii Plater windows | Cut the photographed shop and takeaway mouths, fit the ivory courses and tall cross windows, and open the two low stone balustrades. The remaining return windows use the original positions. |
| 866–869, 912–914, 918, 924–929 | No. 61 solid avenue foot, old bands and two ledges, seven first-upper casements, two solid lower balcony fronts, central arch and six generic shop panes | Make room for the narrow lounge, measured sash spacing, scored plaster and open stone balustrades. |
| 1011, 1019–1020, 1023, 1025–1029 | No. 59 solid avenue foot, overlay strip and course, first-upper casements, stock arch, short iron balcony and eight generic shops | Open the two broad shop groups, isolated grille, moulded passage, picture cases and display. Keep one widened iron balcony over the passage. |
| 1061, 1115, 1142–1148 | No. 57 solid avenue foot, solid long red parapet, offset stock gate, OKRUSZEK with orange awning, DRUK and GUZIK, and their lit lettering | Use the round gate at the centre, narrow barred eastern openings and the west bakery visible before the renovation. Model the long rail with red balusters. |
| 1165, 1203–1205, 1213, 1216–1220 | No. 55 solid avenue foot, orange skirt, old bands and course, short entry balcony, stock arch, APTEKA ZYGZAK with green awning and ALIBI BANK, including their lit lettering | Expose the gold rusticated piers, round windows, photographed passage, long iron balcony and three narrow named leases. |
