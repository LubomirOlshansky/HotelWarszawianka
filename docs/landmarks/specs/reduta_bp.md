# Reduta Bank Polski

## 1. Identity

The surviving former bank wing at Bielańska 10 faces the intersection with Daniłowiczowska. The long, warm masonry side has two tall tiers of arches under a recessed dark attic band and a silver-grey roof. The street end has a deeper corner pavilion and a monumental entrance. The modern Senator office alongside occupies part of the former bank site. [Warsaw Rising Museum](https://www.1944.pl/artykul/slady-powstania-warszawskiego-reduta-bank-pols%2C5088.html), [venue brochure](https://www.reduta.pl/images/reduta-oferta-bk.pdf#page=3)

## 2. Massing

Use the named map outline for replacement. The west end begins at (−1232.0, −1186.9), with the long Bielańska side on axis (0.9273, 0.3742). The remaining wing is about 40 × 15 m plus the street-end pavilion. Keep the corner jogs and leave the north service gap open.

3D check: refs/reduta_bp/3dtiles/reduta_bp_top.png 2026-12-01

The recovered reference set was captured on 2026-12-03. The map survey used `python3 -I tools/massing_parts.py -1243,-1217,-1173,-1158 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Reduta hall at −1200, −1185 | Named 18-corner outline, 41 × 20 m envelope and 624 m², tagged 14.0 m. LoD2 bands 20 m over 135 m² and 23 m over 449 m² | Two tall arched hall tiers over a raised base, about 16.6 m to the top of the historic masonry. A short dark setback attic brings the eaves to 19.6 m. A long silver-grey roof with a clipped west end runs to about 23.4 m | fixed: separate masonry, recessed attic and metal gable and retain the higher LoD2 roof range |
| Daniłowiczowska corner pavilion | Northeast projection on the same outline, about 8 × 6 m from the main line | Square shoulder with warm brick end walls and its own pale, low metal cap and a dark roof opening. The south entrance projection rises nearly to the ridge, as seen in heading 315 | fixed: preserve the corner projection and give the two ends independent roof levels |
| Part at −1189, −1194 | Separate 5 × 6 m outline, 28 m², tagged 4.0 m, little LoD2 coverage | Low or obscured element on the far side of the gap at the north end of the pavilion | not ours: standalone map part outside the named wing, with no evidence that it shares the hall roof |
| Senator and its light-stone rear shoulder | Senator's separate LoD2 run centred at −1260, −1234 and the shoulder run at −1221, −1206 | Pale modern offices west of the bank, with a lighter flat and hipped shoulder beyond the main gable | not ours: the office and the block across the rear seam retain their existing geometry |
| North across the lane | Separate LoD2 run around −1177, −1216 | Four-storey tan street block with long green roof | not ours: Daniłowiczowska neighbour beyond the service gap |

## 3. Facade

The south elevation has two deep arched rows across six principal bays, a narrower seventh end axis and a deeper corner pier. Use `kit_rhythm` weights `[1.05, 1, 1, 1, 1, 1, 0.8, -0.55]` from the Senator end. Keep the arches at two different widths and a red-brown string course between tiers. Use `kit_tenement_window` with `Head.ARCH`, dark muntins and a taupe reveal. The stained and pale stones sit in the same wall field.

On Daniłowiczowska group the masonry as `[0.85, 1, 1.8, 1, 0.85]` across the end. The broad raised doorway is in the projecting shoulder. Read the remaining side fields as a narrow bay on the south taper and paired bays on the north pavilion. Set three short windows in the cap above the door. Bring the entrance forward with the surviving shallow projection and red double doors. Use a deep shade under the street cornice and a short, dark strip where the attic pulls back. At the west party side leave the seam blind. Use a plain, quieter bay repeat in the service court.

## 4. Roof

The recovered `reduta_bp_top.png` shows two long standing-seam slopes. The south slope is broader and silver blue. The narrower north slope reads darker and meets the pale court wall. The ridge continues almost the full length, beside a separate pale cap on the northeast pavilion. A small dark vent sits near the west end of the long roof and another lies in the lower pavilion cap. The taller Daniłowiczowska entrance block has a metal cover just below the main ridge.

## 5. Colour and material

Use warm buff masonry `#bca28b`, iron-red base and string course `#81574d` and deep brown frames `#493d35`. Use `#8c9ba8` for the silver metal, `#687789` for the darker slope and `#5c5250` for the recessed attic. Volumes use M_STONE. Dressed windows and the closing-hours vestibule use M_PANE.

## 6. Ground

The raised southern foot meets the grass and trees along Bielańska. Keep red doors and short stone steps on Daniłowiczowska and the pavement clear. Follow the solid masonry outline with street-height collision. The passage on the north stays clear.

## 7. Night and hours

Night check: no night photo (an event photograph shows warm uplighting, but its image host blocks local download and the picture does not establish regular hours), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | lower part of the Daniłowiczowska entrance stone | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | recessed doors and inner transom at the Daniłowiczowska steps | muted amber | dusk through evening | kit_lobby with closes enabled |

By day and in rain: Late light picks up the buff and red stone on Bielańska. The wet pavement at the doorway catches the warmer entrance light. A lit vestibule is brighter than the wall wash.

## 8. Detail level and budget

L2 triangle budget 1450. The signed massing plan estimated 1304 triangles. The Phase 2 plan allocates 1084 triangles for the two tiers of arches, attic band, east entry and lighting.

```sh
python3 -I tools/facade_budget.py tenement_window:18 casement_dressed:16 gateway:1 panes:22 shade:14 lesenes:1:14 --base=420 --budget=1450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | stepped masonry prism | 40 × 15 m, 16.6 m masonry top | Bielańska | M_STONE buff and iron red | Tall arched hall and raised base |
| attic and main roof | setback band and asymmetric pitched metal planes | eaves 19.6 m, ridge 23.4 m | along the hall | M_STONE blue grey | Continuous silver roof |
| corner | short prismatic projection and shallow cap | about 8 × 6 m, top about 18.3 m | northeast end | M_STONE buff and silver grey | Street-end shoulder |
| entrance | projecting masonry end and low metal cover | about 9 × 2.4 m, top 22.1 m | south part of Daniłowiczowska return | M_STONE buff and silver grey | Marks the red doors and steps |
| hall arches | kit_tenement_window Head.ARCH and kit_shade | two tall rows, about 2 m per aperture | Bielańska and east end | M_PANE and M_STONE | Historic shadows and masonry arches |
| doors and lights | kit_gateway, kit_lobby and kit_flood | one raised entrance | Daniłowiczowska | M_PANE and M_STONE | Amber threshold and restrained wall wash |
