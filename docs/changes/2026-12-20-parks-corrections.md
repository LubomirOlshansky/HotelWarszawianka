- The footbridge in Park Ujazdowski now spans the pond, and the fountain in Skwer Markowska is flush with the pavement.
- Removed duplicate monuments and the extra fountain model in Ogród Krasińskich.

## Backlog

- fixed: P01, removed ten generic monuments that overlapped custom models. Kept the main Chwała Saperom monument and removed the onshore stand-in for its riverside sculptural group.
- fixed: P02, aligned the Park Ujazdowski footbridge with the surveyed path across the pond.
- fixed: P03, removed the extra Ogród Krasińskich fountain model. The mapped ring supplies the basin and the formal garden supplies the flower ring.
- fixed: P04, classified Skwer Markowska as a dry fountain in the ground renderer and water bake.
- found: The Krasińskich playground and carousel need photo confirmation before their placements can be corrected.

## Roadmap

- added: "Park corrections follow-up: verify the Krasińskich playground and carousel against photographs."

## Evidence

- The monument placement probe found ten overlaps in the original data. The park check reproduced 10.50 m of bridge drift, 7.50 m of fountain drift and the duplicate basin prop. The map check flagged Markowska's missing dry-fountain point.
- The park monument and the riverside Sapers group are distinct parts of the same memorial. [Warsaw's local plan](https://edziennik.mazowieckie.pl/WDU_W/2023/12743/oryginal/akt.pdf#page=36), [PTTK monument guide](https://mazowsze.szlaki.pttk.pl/909-pttk-mazowsze-pomnik-chwala-saperom)
- The monument data uses the removals from a before-and-after bake with map pack 3. The baseline bake also produced 49 unrelated additions from the expanded map.
- The new water mask has zero shore depth at Markowska and keeps its still-water reflection class. The water bake was run in scratch space, with runtime and prebuilt visual checks pending.

## Re-bake note

- The 49 unrelated monument additions from the expanded map are left out of `monuments.json` on purpose. A full re-bake brings them back, and the new landmark-zone guard in `check_monuments.gd` will then flag any that overlap a landmark: add a SKIP row or a named allowance for each, after checking there is no hand-built twin.
- Audit conditions for the merge: re-run `bake_park_details.py` and `check_park_details`, `check_monuments`, `check_map_data` on the final sha (the park_details source hash goes stale when another PR changes `centrum.json`); the store chain re-bakes `water.bin` and sectors, then one runtime and one `--prebuilt` shot each of Markowska and the Ujazdowski bridge.

## Decisions

- none: these are bug fixes inside the existing park and monument bakes, no new owner or pattern.
