- Holy Trinity church on Solec now has its parish house beside it: a square bell tower with a red roof, red-tiled wings wrapped round the chancel and a long range behind, instead of three plain boxes.
- The glass office block beside the white tower on Świętokrzyska now stands in the city, with its two low shops and the café terrace at its feet.
- Łucka City's low east part now stands: a garden podium with a roof garden, a pale stone annexe with a bowed front, and the lane wall.
- The low shed beside the old railway post office at Nocny Targ is back, so the white office block no longer stands with a hole at its foot.
- Prosta 28 gets the low glass block beside its tower back: five floors of glass over an open car gate and a glazed lobby, with the grey fin on its west edge.

## Backlog
- fixed: the church's "back wings" and "side annex" stand-in boxes (trojca_solec.md section 2) are gone; the real house replaces them
- found: the church's own roof is grey (`SL_ROOF`) but the 3D view shows pale green copper (open question, not changed here)
- found: `solec_dom` is a grey skin (`SLD_ROOF`) but its roof is red tile in the 3D view, so the colour changes mid-ridge at v -21.5 (open question, not changed here)
- found: the porch's low sheet roof (top 5.0 m) rises above the sills (4.0 m) of the two first-floor windows over it, as the spec gives them
- found: the site key `church_trojca_praga` is an old mistake (it is Powiśle, not Praga)
- found: house number Świętokrzyska 31/33A is the map's address point only; the blue plate in the 2021 Street View frame is too small to read (open question for the spec's owner)
- found: the east (yard) wall and the roof plant screen come from 3D Tiles only (no street photo), weaker evidence than the two glass fronts
- found: the map has chain points `frogs` (-962.4, -117.3) and `koszta` (-963.7, -141.5) on these two shops; check in a city shot that no second sign hangs beside the model's own FROGS and KOSZTA letters
- fixed: the low part of Łucka City beside the lane (OSM 4.3 m tag) drew nothing; it is now modelled from the 3D views (spec lucka_hall.md)
- found: our Łucka tower is plain white where the real base is clad in beige stone (the garden photo shows it); a separate job
- found (S7 note): no street photo of this building exists. The S7 gate is met by one garden-level photo (`commons_lucka15_taras_2017`), which proves only the annexe's north wall and the planting. The east, south and west sides are read from 3D Tiles only.
- found (inferred, not photographed): the podium's lane-wall strips and dark panels, the bowed front's red band and ribbon window, the annexe's east wall stone, the south terrace deck level, the tiny garden layout (path, gravel, four shrub beds)
- found (open): the annexe wall-top height. The garden photo shows the top edge falling to about 17-18 m at the porch; the 3D views show it level at 19 m. Built level at 19 m.
- found: the slot ledge on the annexe's east wall is drawn 0.08 proud (spec 0.04): at 0.04 it is coplanar with a joint line (z-fight check). The tower-door canopy stands on a face 3 cm out of the tower's wall for the same reason.
- found: the brief build/kolejowa/brief.md had a wrong premise: the white block (OSM 3978, probably ul. Towarowa 5) was never missing, the city already draws it; the missing building was the shed (OSM 8212) hidden by site `nocny`
- found: the market's north canopy now starts at u 80 instead of 62 (the shed fills u 29 to 78.4; shortened, not moved, as the default)
- found: the white block's real facade (windows, white walls) is a separate job: it shares one LoD2 run with the 1,838 m2 wing east of it, so a skin would repaint both
- found: the block's east and north sides and its roof are seen in no photo (built plain grey, no windows, flat roof with a pale parapet)
- found: the new roof ends about 3 m above the existing 24 m wing behind it (the wing is left alone)
- found: a second lost piece, OSM part 12118 (102 m2, 24.1 m, about (-2410, 184)), whose centre lies just outside `P28_BOX` and is not in `keep_osm`: a separate follow-up job
- found: Street View began refusing requests during the spec work (images from the east were already refused with HTTP 403)
- found: F accepted the Łucka S7 evidence (one roof-garden photo) on 2026-12-22

## Roadmap
- ticked: "Landmarks: missing real buildings (Gemini lane)": houses 6 to 10 built from Opus specs by Sonnet
