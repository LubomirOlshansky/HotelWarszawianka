- Cars no longer drive through the pub on the corner of Plac Konstytucji or through the stone pillars of the new arcades on Aleja Wyzwolenia, and the car park on the square no longer has two cars standing inside each other.

## Backlog
- fixed: daily review S2 (A), two parking layouts on Plac Konstytucji: the place script drew its own bays and cars over the central island, which is the baked lot way/5477501, and put a car on a baked one in the east pocket; the lot now owns the island and the place keeps only the east pocket and the hotel forecourt
- fixed: daily review S2 (B), the pub's west wall let a car nose through from outside (the two wings' collider faces are wound opposite ways); the collider now collides from both sides
- fixed: daily review S2 (C), the front piers of the Wyzwolenia arcades had no collision; each pier now has a footprint from the same sizes the kit draws it with
- found: the central island's former place-drawn paver pads and bay paint are gone with the rows (the lot bake paints its own bays there); look at the island at night on the phone

## Roadmap
- added: "MDM: phone look at the central island bays (the lot bake's) and at the Wyzwolenia arcade piers"

## Decisions
- own choices, not a record: one layout owner per parking area (the lot bake wins where a baked lot exists, the place adds cars only outside every lot); a collider that can be met from both sides is made two-sided, not rewound per wing; the pier footprints come from `kit_arcade_piers`, the one function that also draws them
- guards: `check_place_scripts.gd` captures the place's `parked` callback and compares it with lots.json and the final baked cars, and ray-probes both pub wings from outside; `check_sites.gd` probes every Wyzwolenia pier (hit) and opening (clear)
