- Warm street lamps now follow Marszałkowska’s kerbs between Rondo Dmowskiego and Świętokrzyska. Six verified zebra approaches gain D-6 signs. Existing stop assemblies keep their flags.

## Backlog

- found: a store re-bake of the prebuilt city is owed for the pilot (centrum.json, lights.bin, sectors, index)
- found: the tracked lights.bin is main's file with only the pilot-frame texels and tail spliced in, because a cloud light bake differs from the Mac's outside the pilot; the next full Mac light bake regenerates the whole file and must keep the 28,506 pilot texels (same bake_lights.py code)

## Roadmap

- added: "Street furniture pilot on Marszałkowska"

## Decisions

- ADR-0049

## Evidence

- 43 corridor lamps became 44 single LED fixtures. The longest zero-light centreline runs fell from 12 to 11 m northbound and from 27 to 8 m southbound.
- The furniture post-pass writes the supports, sockets, mapped suppressions, signs and payloads into `centrum.json`. The citywide light bake reads those sockets and writes `lights.bin`.
- The tracked pilot changes 28,506 RG8 texels, all inside the First Scene frame. The 3,569 generated lamp transforms outside the frame match byte for byte.
- `bake_sectors.py` files `furniture` (7 values) and `furniture_suppressed` (2) by sector like the other point lists, and copies each head record (6 values) to the sector that files its support, since a head can lie across a sector edge; `furniture_signs` and the payloads stay in the index.
- The [pilot street record](../streets/marszalkowska-centrum-furniture.md) records evidence, ownership and rejections. Renderer verification is pending.
