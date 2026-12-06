# Pomnik Tadeusza Kościuszki

## 1. Identity

The 2010 replica at Plac Żelaznej Bramy has a tall light-granite pedestal, a standing figure above and dark sculptural groups against the lower stone. [Warsaw Capital Development Authority](https://szrm.pl/inwestycjebrkubaturowe/zakonczone/pomnik-tadeusza-kosciuszki-1574/)

## 2. Massing

The mapped 7 × 8 m monument polygon and the top view centre the pedestal at about (−1468, −619.4). The point (−1461.94, −619.42) belongs to the generic marker on its east side. Align the rectangular terrace slightly east-northeast along the plaza paving. Use 10 m above the platform for the replica's overall height.

3D check: refs/pomnik_kosciuszki/3dtiles/pomnik_kosciuszki_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py -1479,-630,-1455,-608 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Square lawn and stairs | About 13.8 m square grass area | Top view shows the square lawn set into pale slabs with a stepped rim | fixed: elevate the lawn on low square tiers; keep park paths |
| Granite foot, shaft and cornice | Named 25-corner OSM shell 7 × 8 m, 46 m², h 4 m, no LoD2 | Top shows several terraces and projecting groups. North orbit shows a tall central stone shaft above the stepped foot | fixed: replace shell with a stepped base and cap at 6.65 m |
| Standing crown | Generic statue marker at east edge of polygon | Orbit reads a thin upright; reference photographs show the standing bronze holding a document, with a sword near the opposite side | fixed: centred bronze figure to 10 m above lawn |
| Lower sculptural groups | Part of the OSM shell perimeter | Top and north orbit show paired dark volumes at the sides of the pale base. Daylight photography clarifies the low figures and front eagle | fixed: broad lower groups and front eagle silhouette kept in the pedestal footprint |

## 3. Facade

The tapered shaft carries the dark name over a thin rule. Keep the stone moldings and the dark flank and eagle group silhouettes. Fine relief figures are simplified at this scale. The sculpture has no window bays.

## 4. Roof

The 3D top shows a flat light stone shoulder and the bronze crown narrowly centred. The figure stands on a short square top and the adjacent lawn remains visible on all sides.

## 5. Colour and material

Use pale cool granite #bdb9ad, tread granite #a4a09b and bronze #504c40. Use subdued grass #6b754e at the top of the terrace. The monument parts share M_STONE.

## 6. Ground

The square raised lawn and steps extend into the paved plaza, with the main collision only around the granite foot. Preserve city paths and surrounding trees.

## 7. Night and hours

Night check: no night photo (the available plaza photographs do not show the monument clearly after dark; the contractor confirms illumination), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | foot of the pedestal toward the sculpture groups and shaft | cream | all night | kit_flood(FLOOD_CREAM) |

By day and in rain: The pale shaft separates from the unlit bronze in low sun. The paving at the steps should pick up a little cream spill in rain.

[Illumination contractor](https://www.apin.waw.pl/rok-2010/pomnik-tadeusza-kosciuszki.html)

## 8. Detail level and budget

L1 triangle budget 740. The pre-build count includes 542 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=542 --budget=740
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| terrace | three square tiers with grass cap | 17.4 m square overall | around monument | M_STONE stone and turf | Inset stepped lawn |
| shaft | stepped prisms and tapered central shaft | 6.65 m above lawn | monument centre | M_STONE granite | Strong pale vertical |
| statue | standing figure | 3.35 m tall | on shaft cap | M_STONE bronze | Crown silhouette |
| groups | three bronze relief masses | up to 2.1 m high | both lower flanks and front | M_STONE bronze | Low dark projections |
