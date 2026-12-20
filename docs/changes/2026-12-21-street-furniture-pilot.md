- Warm street lamps now follow Marszałkowska’s kerbs between Rondo Dmowskiego and Świętokrzyska. Six verified zebra approaches gain D-6 signs. Existing stop assemblies keep their flags.

## Roadmap

- added: "Street furniture pilot on Marszałkowska"

## Evidence

- 43 corridor lamps became 44 single LED fixtures. The longest zero-light centreline runs fell from 12 to 11 m northbound and from 27 to 8 m southbound.
- The furniture post-pass writes the supports, sockets, mapped suppressions, signs and payloads into `centrum.json`. The citywide light bake reads those sockets and writes `lights.bin`.
- The tracked pilot changes 28,506 RG8 texels, all inside the First Scene frame. The 3,569 generated lamp transforms outside the frame match byte for byte.
- The [pilot street record](../streets/marszalkowska-centrum-furniture.md) records evidence, ownership and rejections. Renderer verification is pending.
