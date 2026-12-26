# Chłodna 64

## 1. Identity

Chłodna 64 (−2862, −228), on the north side of Chłodna opposite Warsaw Trade Tower, faces south and west. The street sequence in refs/wola_nord/street/ pins the bronze corner and entrance stairs to this footprint. [Court address record](https://mokotow.sr.gov.pl/fileCheckBip.php?file=rejestr-1615387238.pdf#page=1)

## 2. Massing

3D check: refs/wola_north/3dtiles/ (top view) 2026-12-26

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Mapped L, 1744 | 19 points, 1,066 m², tag 17.5 m | Two long flat rectangles meet at a clipped corner, with a tall ground level and four upper rows | fixed: keep both wings at a 20.55 m deck with the stepped northern end |
| Foot and stair corner | Inside 1744 | Recessed base runs under the street wing and turns behind the bronze corner | fixed: cut the foot in 0.72 m at 4.55 m high, with a chamfered stair and two visible pale supports |
| Roof equipment | LoD2 gives an occupied roof around 21 m and a smaller upper band | Dark west deck with scattered vents, paler roof and raised equipment along the street wing | fixed: individual vents on the west wing and two rectangular masses on the south wing |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Chłodna | 0 | refs/wola_nord/street/ (Mapillary 377115823640983), refs/wola_nord/street/ (Mapillary 319252666449580) | yes | Four upper rows of small square punched windows in two runs, with a bronze ground band under the off-white overhang |
| Southwest chamfer | Chłodna entrance | 45 | refs/wola_nord/street/ (Mapillary 958151858318335) | yes | Tall bronze stair glazing in four vertical fields, a recessed entry and pale supports |
| West | Park toward Towarowa | 90 | refs/wola_nord/street/ (Mapillary 760003041341570) | no | Corner and west foot appear through trees. Use the orbit for the upper fields and their blank break |
| East end | Inner approach from Chłodna | 270 | none (street camera looks along the front) | no | Short return under the continuous flat roof in the orbit |
| Yard and north end | Interior court | 180 | none (yard closed to the street pack) | no | The orbit shows a dark stair break at the long wing and two straight returns |

South upper rhythm `[1,1,1,1,1,1,1,1,1,1,-0.6,1,1,1,1]` at four sill levels. The narrow mullions belong to the glazing below and in the corner. West projections stay shallower than the street reveals.

## 4. Roof

Dark grey west cap, pale equipment toward the south-east, shallow rim and low vents on the west spine. The north wing keeps the slight footprint step at its end.

## 5. Colour and material

Off-white rough precast `#d4d2c8`, bronze joinery `#ad874e`, muted brown foot `#655047` and dark slate deck `#55535a`. The tall glazing uses the M_GLASS reflection mode from Daszyński.

## 6. Ground

Drop the foot slightly into the terrain. Set the primary collision on the tucked-in foot and the separate colliders on the corner supports.

## 7. Night and hours

Night check: no night photo (street pack covers daytime), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed chamfer entrance | muted amber | dusk into early night | kit_lobby with closing schedule |

By day and in rain: The corner frames warm up in low western light. Wet paving at the corner picks up the small warm entrance and the dark window reflections.

## 8. Detail level and budget

L2 triangle budget 2830. Use the triangle allowance for the punched reveals, chamfer and roof, with flat glazing bars.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | recessed-foot L | 20.55 m to deck | both mapped wings | M_STONE | Corner cut and two long roof edges |
| street | individual reveals | 14 bays by four rows | Chłodna wing | M_STONE and M_PANE | Punched square offices over bronze |
| corner | mullion and transom fields | four columns plus glazed entry | southwest chamfer | M_GLASS and M_PAVILION | Tall bronze corner |
| plant | boxes and rim | 0.45–1.65 m high | west spine and street wing | M_STONE | Low vents and larger pale plant |
