# Dom Pod Królami

## 1. Identity

The reconstructed Daniłowicz manor and former Załuski Library at Hipoteczna 2
houses ZAiKS. A tall white house with a shallow street pediment interrupts
a ring of low green-roofed ranges. The row of royal busts crosses their
two-storey street elevation. The roof plan frames two open courts.
[ZAiKS building history and frontage photographs](https://zaiks.org.pl/artykuly/2020/maj/historia-domu-pod-krolami)

## 2. Massing

3D check: refs/dom_pod_krolami/3dtiles/dom_pod_krolami_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -1145,-1301,-1081,-1234 --heights`.
Top, h000, h120, h180 and h240 establish the roof plan and the courts.
Street datum is near the Hipoteczna edge. The frame runs southeast along
the frontage from (−1141, −1277.3) with the courts to its northeast.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Dom Pod Królami at −1120, −1264 | One 49 × 31 m, 1,507 m², 8-corner outline tagged 14 m. LoD2 has 11–12 m and 20–22 m roof bands above its lowest ground sample | One perimeter with four low ranges, one raised house and two open courts | fixed: replace the filled outline with the roof ranges and the two court voids |
| Tall Hipoteczna house | Elevated LoD2 bands over 242 m² plus the crest | Four levels at about 3.7 m, 22 × 12.6 m, hipped grey-green roof and a shallow street-facing cross-gable | fixed: 15.7 m eaves and 21.3 m ridge, with the pediment breaking the street slope |
| Northwest end range | Northwest cross-range in the low LoD2 band | Two levels at about 3.7 m, about 8 m deep, with a green metal hip above the west court | fixed: 8 m eaves and 11.4 m crest |
| Southeast end range | Southeast cross-range in the low LoD2 band | Two levels at about 3.7 m, about 7.5 m deep, with a green metal hip above the Daniłowiczowska return | fixed: 8 m eaves and 11.4 m crest |
| Northeast rear range | Low LoD2 band between the end ranges | Two levels at about 3.7 m under a grey-green roof, joining both end hips | match: low continuous rear range |
| Northwest Hipoteczna connector | Low portion adjoining the tall house's north end | Two levels at about 3.7 m under the short green saddle between the northwest hip and tall house | match: 8 m eaves and a 9.65 m ridge |
| Southeast Hipoteczna connector | Low portion adjoining the tall house's south end | Two levels at about 3.7 m under the short green saddle immediately beyond the main street face | match: 8 m eaves and a 9.65 m ridge |
| Cross-court connector | Embedded low strip; its roof falls into the lower LoD2 band | Short lower link behind the tall house. Its dark, low roof divides the court into two open pockets | fixed: keep a 5.5 m wide, low covered link with a shallow grey roof |
| Apartment slab across Hipoteczna | Separate h 30.7 m outline around −1174, −1285, outside the survey box | Flat roof and several pale rooftop boxes. It blocks the lower left of the southwest orbit | not ours: the residential slab across the street |
| Low building across the southeast end | Separate h 14 m outline around −1091, −1204, outside the survey box | Separate light street block beyond the junction | not ours: the city keeps the block south of the site |

## 3. Facade

On Hipoteczna, keep the dark circular opening in the pediment. The two
upper rows of the main house share seven axes
`[1, 1, 1, 1.15, 1, 1, 1]`. Place the three richer headed windows and
the shallow central iron balcony in the middle group. At the two lower
levels, use seven axes through the centre with the portal in the centre
ground position. The bust band crosses above that ground row with 31
medallions on Hipoteczna and six around the southeast corner. The outer
frontage on each side has two regular connector bays and a distinct
corner bay, `[1, 1, 1.35]` from centre to end. Use dressed brown sashes
with `Bars.CROSS`, and `Head.GABLE` or `Head.ARCH` for the central
ceremonial row where the stone shows. Keep the top row plainer.

On the southeast return toward Daniłowiczowska use the photographed
two-storey rhythm `[1.15, 1, 1, 1, 1, 1.2, 1.35]`, with the service
portal in place of the broad ground opening. The northwest return has
seven positions with a blind interval, `[1.2, 1, 1, 1, -0.75, 1, 1, 1.15]`
in the direction toward Hipoteczna. Trees obscure part of this elevation.
The back and
court walls use simple paired rows of dark panes. Main court elevation
has seven rear axes. Use a narrow plinth and a shade line under the eaves.
Windows on the low wings read as separate dark punched openings.

## 4. Roof

The top render referenced above shows the long main hip, a cross-gable
on the Hipoteczna slope, paired end hips, and the lower rear and street
connections. Use desaturated grey-green sheet metal, with a quieter dark
grey-green over the court link. The orbit shows pale chimney stacks on
the main ridge and several short vents on the low ranges. Plan up to
eight small chimney or vent silhouettes for the detailed pass. Keep the
four main slopes and the open court outlines legible before adding them.

## 5. Colour and material

Street photos show warm off-white plaster `#e2e0d7` (wall), warm
grey-beige base and reliefs `#aaa092` (accent), and deep brown
`#504139` (frames). The roof uses a muted `#75827d` and the court link
uses `#626e69`. Opaque surfaces use `M_STONE`. Use `M_PANE` for
recessed grey glass and `M_LAMP` only for dedicated lamps.
[Daylight street photo](https://www.mapillary.com/app/?pKey=1404982429887458)

## 6. Ground

The ceremonial portal opens straight onto Hipoteczna, with a narrow
paved margin and no street-facing forecourt. The separate service entry
sits in the low return. Preserve the two open court floors and the
pavement outside the perimeter. Reserve the portal, plinth and royal
reliefs for the facade pass.

## 7. Night and hours

Night check: no night photo (owner archive, Hipoteczna address and night searches yielded daylight or archival views), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Hipoteczna frontage, especially the royal bust band and the central pediment | warm amber on off-white | all night | kit_flood(FLOOD_WARM) |

By day and in rain: Low west sun catches the Hipoteczna plaster and the green roof edge. Lower glass mirrors the street. Wet paving picks up a soft warm return below the entrance and relief band.

## 8. Detail level and budget

L2 triangle budget 2200 from a pre-build estimate of 1984. Massing
turntable and top comparison come first. The detailed pass takes four
closeups through dusk and the dead of night.

```sh
python3 -I tools/facade_budget.py tenement_window:42 casement_dressed:38 panes:60 french_balcony:1 gateway:2 shade:20 chimney:8 --base=390 --budget=2200
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | prism and hip with a shallow cross-gable | 22 × 12.6 m, 15.7 m eaves, 21.3 m ridge | central Hipoteczna frontage | M_STONE plaster and green-grey metal | tall house and triangular crown |
| ranges | paired long end hips with smaller connecting roofs | 8 m eaves, end ridges about 11.4 m | perimeter round the courts | M_STONE plaster and grey-green metal | low frame around the house |
| link | low prism and shallow roof | 5.5 × 11 m, about 7.3 m to roof | centre of both court pockets | M_STONE warm plaster and grey-green metal | court separation |
| windows | kit_rhythm and kit_tenement_window, kit_casements elsewhere | 1–1.4 m wide, 1.4–2.1 m high | counted street axes and main inner face | M_STONE brown frames and M_PANE | dressed punched openings |
| entrance and balcony | kit_gateway and kit_french_balcony | portal 1.7 × 2.8 m, shallow iron rail over it | central street bay and service return | M_STONE base and dark metal | ceremonial front and secondary entry |
| royal reliefs | small shaded stone reliefs with a trim band | busts about 0.5 m high | low frontage between the two window rows | M_STONE grey-beige accent | the royal busts |
| roof fixtures | kit_chimney with low vent blocks | up to eight stacks or vents, 0.4–1 m high | main crest and low roof ranges | M_STONE light grey | light roof silhouettes |
