# Pałac Saski

Site `palac_saski` in `game/scripts/landmarks/plac.gd`. Adam Idźkowski's 1838–1842
classical rebuild as it stood in the 1930s. The Tomb of the Unknown Soldier occupied
the middle of the gallery from 1925. The model serves the runtime 1930 and 2030 reel shots.
Use the supplied contact sheets under `refs/saski_reel/sheets/` for the named originals
and frame times. Their individual source folders were unreadable in the build workspace.

## 1. Identity

Two pale, three-storey wings with a deep ceremonial court between them. The square-side
pavilions step forward, framing a low, long bridge of stone. Eleven round openings sit under
two aligned rows of Corinthian columns. The three middle arches belong to the Tomb. Look
for the double line of balustrades, the wing cornices, dark window sash and low grey-green roofs.

## 2. Massing

3D check: refs/palac_saski/3dtiles/palac_saski_top.png 2026-12-03 (today's lawns mark the footprint; the building itself is gone, so storeys, roofs and the colonnade come from the 1928-1939 photos and the film frames listed)

Local coordinates in metres start at the surviving Tomb, world `(-865.75, -768.7)`.
Positive u follows `GROB_AXIS` north-northwest and positive v faces the square.
The `centrum.json` garden paths on the west run near v = -10.7 and the modern cross-axis
paths straddle u = -9/9. The small planting strips are near u = -18..-11 and +12..+19.
The wider lawn extents in the modern top view constrain the footprint. The period aerials
`polona_05_1939` and `polona_38_1925` establish the U, the stepped square fronts and the
approximate light courts. Photo estimates use the surviving three 3.7 m Tomb bays as scale.

| Volume | Map | 3D view and period evidence | Verdict |
| --- | --- | --- | --- |
| North wing | Lawn north of the Tomb | `polona_05_1939` and film t0310. Three storeys to a 15.5 m eave. 43.65 m long, u = 20.35..64. Garden at v = -5, square wall at v = 38. Estimated 24 × 18 m light court at u = 30..54, v = 7.5..25.5. | fixed: restore the north wing around a light court |
| South wing | Lawn south of the Tomb | `polona_05_1939`, `polona_38_1925` and `polona_01_1928`. Mirrored 43.65 × 43 m main plan, u = -64..-20.35 and v = -5..38. 15.5 m eave and mirrored light court. | fixed: restore the south wing around a light court |
| North square pavilion | Square-side lawn edge | `polona_05_1939`, t0310 and t0320. 27.65 m of the wing's square frontage, u = 20.35..48, advances 3 m to v = 41. Common 15.5 m eave. | fixed: restore the north pavilion projection |
| South square pavilion | Square-side lawn edge | `polona_01_1928` and `polona_05_1939`. Mirrored projection at u = -48..-20.35 and v = 38..41, with the same eave. | fixed: restore the south pavilion projection |
| Colonnade | Central axis of the paved walk | `Pałac_Saski.jpg` on the Poniatowski sheet, `polona_04_1934` and t0342–t0346. Eleven 3.7 m bays, 40.7 m overall. Rows at v = ±2.98, 8 m gallery slab including edges. Gallery deck at 5.95 m. Two rows of columns 8.3 m tall, nominal shaft diameter 0.95 m. Entablature 14.25–15.5 m, crest at 16.5 m. | fixed: restore an open double colonnade above the lower arcade |
| Tomb bay | Surviving Tomb at u = 0 | `polona_23_1937`, `polona_24_1939` and existing `grob`. Central 11.1 m between pier axes. Spring at 3.6 m, 1.3 m piers and 2.4 m clear openings. Two rows 5.96 m apart. 0.3 m plinth, 2.4 × 1.6 m memorial slab and a 0.7 m flame bowl with its flame reaching 1.75 m. | fixed: incorporate the three openings and memorial in the full arcade |
| North wing roof | Lawn | `polona_05_1939` and postcard t0284–t0294. Low roof bars round the light court, 0.95 m roof rise. 1 m attic edge at the outer cornice. Four inferred stacks, about 0.9 m across and 1 m above the roof ridge. | fixed: restore the low roofline over the northern ranges |
| South wing roof | Lawn | `polona_38_1925` and t0284–t0294. Same bar roof and 0.95 m rise, 1 m attic edge and four estimated stacks. | fixed: restore the low roofline over the southern ranges |
| Gallery roof | Three roofless upper bays today | t0342–t0346 and `polona_04_1934`. Flat cap across the upper colonnade with 1 m pierced railing above the entablature. | fixed: complete the roof and continuous balustrade |
| part at -861, -764 (001) | h 6.3 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (002) | h 6.3 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (003) | h 6.3 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -775 (004) | h 6.3 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (005) | h 6.3 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (006) | h 6.3 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -770 (007) | h 6.3 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (008) | h 6.3 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -939, -751 (009) | h 6.3 m (OSM tag only), 32 corners, 2 x 2 m, 3 m2 | Saxon Garden fountain | not ours: garden fountain remains outside the footprint |
| part at -939, -751 (010) | h 6.2 m (OSM tag only), 32 corners, 6 x 6 m, 30 m2 | Saxon Garden fountain | not ours: garden fountain remains outside the footprint |
| part at -861, -764 (011) | h 5.9 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (012) | h 5.9 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (013) | h 5.9 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -775 (014) | h 5.9 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (015) | h 5.9 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (016) | h 5.9 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -770 (017) | h 5.9 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (018) | h 5.9 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -764 (019) | h 5.6 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (020) | h 5.6 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (021) | h 5.6 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -775 (022) | h 5.6 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (023) | h 5.6 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (024) | h 5.6 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -770 (025) | h 5.6 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (026) | h 5.6 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -764 (027) | h 5.5 m (OSM tag only), 4 corners, 2 x 2 m, 3 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (028) | h 5.5 m (OSM tag only), 4 corners, 2 x 2 m, 3 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (029) | h 5.5 m (OSM tag only), 4 corners, 11 x 0 m, 5 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (030) | h 5.5 m (OSM tag only), 4 corners, 2 x 2 m, 3 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -775 (031) | h 5.5 m (OSM tag only), 4 corners, 2 x 2 m, 3 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (032) | h 5.5 m (OSM tag only), 4 corners, 2 x 2 m, 3 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (033) | h 5.5 m (OSM tag only), 4 corners, 2 x 2 m, 3 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (034) | h 5.5 m (OSM tag only), 4 corners, 11 x 0 m, 4 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -770 (035) | h 5.5 m (OSM tag only), 4 corners, 2 x 2 m, 3 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (036) | h 5.5 m (OSM tag only), 4 corners, 2 x 2 m, 3 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -764 (037) | h 5.4 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (038) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (039) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (040) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (041) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (042) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (043) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (044) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (045) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (046) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (047) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (048) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (049) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (050) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (051) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (052) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (053) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (054) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (055) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (056) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (057) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (058) | h 5.4 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (059) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (060) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (061) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (062) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (063) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (064) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -770 (065) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -770 (066) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (067) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (068) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (069) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (070) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (071) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (072) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (073) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (074) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (075) | h 5.4 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (076) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (077) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (078) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (079) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (080) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (081) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (082) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (083) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (084) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (085) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (086) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (087) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (088) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (089) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (090) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (091) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (092) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (093) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -775 (094) | h 5.4 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (095) | h 5.4 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -763 (096) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -763 (097) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -763 (098) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -763 (099) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (100) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (101) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (102) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (103) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (104) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (105) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (106) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (107) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (108) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (109) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (110) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (111) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (112) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (113) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (114) | h 5.4 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (115) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (116) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (117) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (118) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (119) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (120) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (121) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (122) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (123) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (124) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (125) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (126) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (127) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (128) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (129) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (130) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (131) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (132) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -770 (133) | h 5.4 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -770 (134) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -770 (135) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (136) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (137) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (138) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (139) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (140) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (141) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (142) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (143) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (144) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (145) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (146) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (147) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (148) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (149) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (150) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (151) | h 5.4 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (152) | h 5.4 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (153) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (154) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (155) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (156) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (157) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (158) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (159) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (160) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (161) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (162) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (163) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (164) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (165) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -770 (166) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (167) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (168) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (169) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (170) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (171) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (172) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (173) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (174) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (175) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (176) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (177) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (178) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (179) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -763 (180) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -763 (181) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (182) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (183) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (184) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (185) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (186) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (187) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (188) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (189) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (190) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (191) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (192) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (193) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (194) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (195) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (196) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (197) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -770 (198) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (199) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (200) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (201) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (202) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (203) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (204) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (205) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (206) | h 5.3 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (207) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (208) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -765 (209) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (210) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (211) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -766 (212) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (213) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (214) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (215) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (216) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (217) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (218) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -769 (219) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -770 (220) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (221) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (222) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -770 (223) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (224) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (225) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (226) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (227) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (228) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (229) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -773 (230) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (231) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (232) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (233) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -763 (234) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -763 (235) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (236) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (237) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -764 (238) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (239) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (240) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -765 (241) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (242) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (243) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (244) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -767 (245) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (246) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (247) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -768 (248) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (249) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (250) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (251) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -770 (252) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (253) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (254) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -771 (255) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (256) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (257) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (258) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -772 (259) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (260) | h 4.8 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -769 (261) | h 4.7 m (OSM tag only), 4 corners, 14 x 8 m, 114 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -939, -751 (262) | h 3.4 m (OSM tag only), 32 corners, 3 x 3 m, 7 m2 | Saxon Garden fountain | not ours: garden fountain remains outside the footprint |
| part at -861, -764 (263) | h 2.9 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (264) | h 2.9 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (265) | h 2.9 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -775 (266) | h 2.9 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (267) | h 2.9 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (268) | h 2.9 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -770 (269) | h 2.9 m (OSM tag only), 5 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (270) | h 2.9 m (OSM tag only), 5 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -763 (271) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -764 (272) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -765 (273) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -767 (274) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -768 (275) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -768 (276) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (277) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -772 (278) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -771 (279) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -774 (280) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -775 (281) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -762 (282) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (283) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (284) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (285) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (286) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -767 (287) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -770 (288) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -769 (289) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -770 (290) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -774 (291) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (292) | h 2.8 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -861, -764 (293) | h 2.5 m (OSM tag only), 5 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -764 (294) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -764 (295) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -764 (296) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -764 (297) | h 2.5 m (OSM tag only), 8 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -862, -768 (298) | h 2.5 m (OSM tag only), 5 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -755 (299) | h 2.5 m (OSM tag only), 4 corners, 7 x 7 m, 51 m2 | Modern planting beside the Tomb | fixed: mapped part covered by the historical gallery |
| part at -863, -764 (300) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -766 (301) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -863, -771 (302) | h 2.5 m (OSM tag only), 5 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -763 (303) | h 2.5 m (OSM tag only), 12 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -763 (304) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -763 (305) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -763 (306) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -764 (307) | h 2.5 m (OSM tag only), 3 corners, 4 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -765 (308) | h 2.5 m (OSM tag only), 12 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -765 (309) | h 2.5 m (OSM tag only), 31 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -765 (310) | h 2.5 m (OSM tag only), 31 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -765 (311) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -765 (312) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -765 (313) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -765 (314) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -765 (315) | h 2.5 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -766 (316) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -766 (317) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -766 (318) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -864, -775 (319) | h 2.5 m (OSM tag only), 5 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -763 (320) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -772 (321) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -773 (322) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -773 (323) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -775 (324) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -775 (325) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -775 (326) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -865, -775 (327) | h 2.5 m (OSM tag only), 9 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -763 (328) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (329) | h 2.5 m (OSM tag only), 12 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (330) | h 2.5 m (OSM tag only), 32 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (331) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (332) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (333) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (334) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (335) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (336) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (337) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (338) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -765 (339) | h 2.5 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -769 (340) | h 2.5 m (OSM tag only), 4 corners, 3 x 2 m, 5 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -772 (341) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -772 (342) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -772 (343) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -773 (344) | h 2.5 m (OSM tag only), 12 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -773 (345) | h 2.5 m (OSM tag only), 32 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -773 (346) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -773 (347) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -773 (348) | h 2.5 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -774 (349) | h 2.5 m (OSM tag only), 3 corners, 4 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -866, -774 (350) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (351) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (352) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (353) | h 2.5 m (OSM tag only), 5 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -763 (354) | h 2.5 m (OSM tag only), 7 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -772 (355) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -774 (356) | h 2.5 m (OSM tag only), 12 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -774 (357) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -774 (358) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -867, -774 (359) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -766 (360) | h 2.5 m (OSM tag only), 6 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (361) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (362) | h 2.5 m (OSM tag only), 32 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (363) | h 2.5 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (364) | h 2.5 m (OSM tag only), 5 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (365) | h 2.5 m (OSM tag only), 5 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (366) | h 2.5 m (OSM tag only), 5 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (367) | h 2.5 m (OSM tag only), 5 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (368) | h 2.5 m (OSM tag only), 5 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (369) | h 2.5 m (OSM tag only), 5 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -768 (370) | h 2.5 m (OSM tag only), 5 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (371) | h 2.5 m (OSM tag only), 12 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (372) | h 2.5 m (OSM tag only), 32 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (373) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (374) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (375) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (376) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (377) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (378) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (379) | h 2.5 m (OSM tag only), 4 corners, 1 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -772 (380) | h 2.5 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -868, -774 (381) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -770 (382) | h 2.5 m (OSM tag only), 5 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -774 (383) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -774 (384) | h 2.5 m (OSM tag only), 32 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -774 (385) | h 2.5 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -869, -774 (386) | h 2.5 m (OSM tag only), 7 corners, 0 x 0 m, 0 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -773 (387) | h 2.5 m (OSM tag only), 4 corners, 1 x 1 m, 2 m2 | Surviving Tomb assembly | fixed: present-day part replaced by the continuous historical arcade |
| part at -870, -784 (388) | h 2.5 m (OSM tag only), 4 corners, 7 x 7 m, 50 m2 | Modern planting beside the Tomb | fixed: mapped part covered by the historical gallery |
| part at -939, -751 (389) | h 2.5 m (OSM tag only), 28 corners, 19 x 19 m, 287 m2 | Saxon Garden fountain | not ours: garden fountain remains outside the footprint |
| part at -939, -751 (390) | h 2.5 m (OSM tag only), 32 corners, 9 x 9 m, 64 m2 | Saxon Garden fountain | not ours: garden fountain remains outside the footprint |

## 3. Facade, base to top

Three window tiers. Film t0306–t0314 and the forecourt photo `polona_04_1934` give a 5.4 m
rusticated base, then paired upper levels under the deep eave. t0320–t0322 and
`polona_29_1939` show the upper pilasters, tall piano nobile windows and smaller second-floor
lights. The positions are photo estimates above the Tomb datum.

| Face on each wing | `kit_rhythm` list | Photo evidence |
| --- | --- | --- |
| Court return | `[1,1,1,1,1,1,1,1,1,1,1]` | `polona_04_1934`, `The_Saxon_Palace_Warsaw_1.jpg`, t0320–t0322 |
| Square pavilion | `[1,1,1,1,1,1,1,1]` | t0306–t0314, `polona_01_1928` |
| Setback square end | `[1,1,1,1]` | `polona_05_1939`, t0306–t0314 |
| Outside end return | `[1,1,1,1,1,1,1,1,1,1]` | `polona_01_1928` and the Królewska square aerial plate |
| Garden | `[1,1,1,1,1,1,1,1,1,1,1,1,1]` | `polona_11_1925`, `polona_20_1939`, `polona_22_1939` and aerial `polona_05_1939` |

The garden and outer-end counts are approximate where trees and adjacent buildings obscure the
bays. The 3 m step between square faces gets stone courses and a corner strip. The ground
row uses 1.3 × 2.3 m mullioned casements from 1.15 m. The 1.44 × 2.65 m principal windows
start at 6.05 m and wear hoods with triangular heads on the pavilion. The top row starts at
11.05 m and uses 1.3 × 2.15 m casements. The pilaster strips are 0.27 m wide and rise from
5.4 to 14.65 m. A 0.6 m plinth, rustication on a roughly 0.73 m cadence, a string course
at 5.2 m and a 0.35 m crown course with 0.44 m projection finish the fronts. These moulding
dimensions are estimated from the statue and façade view in t0320–t0322. Two sheltered
pavilion doors use a 2.7 m wide kit arcade from 0.63 to 4.5 m. The light courts have simple dark
panes, 1.2 × 2.1 m, spaced in six or four bays by wall length, in the same three vertical
registers. The gallery in `polona_07_1925` and `polona_24_1939` has a 1 m rail between
upper column bases and a second along the skyline. The centre retains the Tomb's 3.6 m
arch spring and 1.2 m arch radius. The six-segment approximation extends the arches
across the gallery. The gallery's upper slab is 8.24 m wide, ending a 6 cm step below the
wing cornice to keep the joint clean.

## 4. Roof

Use the upper perspective in `polona_05_1939` and the postcard in t0284–t0294. Each wing
has four shallow hipped roof bars around the light court, with a low eave screen and short
masonry chimneys. The two long roof bars are about 43 × 12 m and the two returns are
about 9.5 × 18 m. The gallery has a flat roof and a balustrade on both long sides.
The aerial and the postcard resolve the roof form and scattered stacks better than the
stack count or exact roof seams. The estimates in the massing table use that distinction.

## 5. Colour and material

| Part | Colour | Material |
| --- | --- | --- |
| Pale plaster walls | `#e4dbbf` | shared M_STONE |
| Stone accent, columns, rusticated base and cornice | `#b7aa8f` | shared M_STONE with cream floodlight |
| Dark window frames | `#554b41` | shared M_STONE |
| Dark glass and low roof | `#414447`, `#777e76` | shared M_PANE, M_STONE |
| Tomb paving, bronze and flame | existing `GROB_GRANITE`, `GROB_BRONZE`, `GROB_FLAME` | shared M_STONE and M_LAMP |

The colour frame t0310 gives a cream façade in sun and a warmer masonry base in shade.
The tinted postcard t0284–t0294 suggests a muted metal roof. Exact paint and roof hues
are estimates. The site's geometry goes into the shared landmark mesh and material.

## 6. Ground

Use the surviving Tomb's terrain datum for all volumes and sink solid foundations below grade.
The two wings retain the existing lawns underneath. Keep the square and garden approaches
from the current map. Preserve the open space between the wings. The standalone Tomb's
model is replaced by its integrated three-arch bay in the 1930 and 2030 shots.

## 7. Night and hours

Night check: refs/saski_reel/photos/polona_nac/polona_25_1925.jpg 2026-12-03

Family: floodlit stone

The palace family uses the kit's cream stone floodlight. The contact-sheet tile confirms
the illuminated court and gallery. The beams above the roof in the photograph are ceremonial.

Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| flood | Colonnade, arcade stone and the court walls | cream | all night | `kit_flood(FLOOD_CREAM)` |
| lobby | Memorial flame in the bowl under the three middle arches | amber | all night | shared `M_LAMP` flame geometry from the Tomb |

By day and in rain: Low western sun rakes the garden cornice and the column shafts. The
dark panes pick up muted sky colour. Wet paving can pick up the pale stone and the amber flame.

## 8. Detail level and budget

L3, fixed triangle budget 8000. The initial `facade_budget.py` estimate was 7430 triangles,
including reserves for the massing, curved arcade, columns, parapets and dressing.
The finished mesh is 7852 triangles. Review every
turntable row, the close-up day/dusk/night/dead rows, and the two runtime city shots.

## 9. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| saski_wing | Two perimeter shells with light courts | 43.65 × 43 × 15.5 m each | Either side of gallery | M_STONE | Three-storey masses |
| saski_pavilion | Stepped front of each perimeter | 27.65 m long, 3 m projection | Square ends nearest forecourt | M_STONE | Framing the court |
| saski_front | `kit_rhythm`, `kit_casements`, `kit_tenement_window`, `kit_lesenes`, `kit_arcade` | Three window rows, bay lists above | Wing facades and pavilion doors | M_STONE, M_PANE | Rustication and tall piano nobile |
| saski_roofs | Four hips per wing and `kit_chimney` | 0.95 m rise, four stacks per wing | Behind the attic edges | M_STONE | Low roof silhouette |
| saski_gallery | Paired `kit_colonnade` in Corinthian order | 11 bays on each side, 8.3 m shafts with bases and heads | Over the lower arcade | M_STONE | Open order and broad entablature |
| saski_arcades | Double arcade, curved soffits and thin rails | 3.7 m bay, 3.6 m spring, 5.95 m deck height | Between wings | M_STONE | Open vaulted passage |
| grob_memorial | Tomb slab, wreaths and flame bowl | 2.4 × 1.6 m slab, 0.7 m bowl | Under the middle three arches | M_STONE, M_LAMP | Tomb of the Unknown Soldier |
