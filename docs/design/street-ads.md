# Street ads: what hangs in Warsaw, and our version

21 posters (`tools/ads_atlas.py`), drawn by `street_ads.gd` on wall sheets, lit cases and shelters. Two halves:
ads like the real ones in the centre, and Warsaw's own talk of 2026 and 2027. Rules: no real name or logo
(`data/brand_denylist.json`), no real person, a meme is an idea drawn by us and never a copied picture, nothing about politicians or tragedies.

## Seen on Marszałkowska (open street photos, May to November 2026)
- Big sheets hang only where dated photos show a big ad in the real city (F, 2027-01-01), `seen` in street_ads.json
  names them and check_street_ads.gd fails without it. Three places now: Hotel Metropol's Marszałkowska front, the
  west front of the block at Jana Pawła II and al. Solidarności, the gable of Aleje Jerozolimskie 85. Of the 29 walls
  that had one, 27 show no ad in photos of 2019 to 2026, so theirs are gone. None on a museum.
- On a wall sheet only the foot shows from behind the car close up, so sheets take the posters with their words at the foot (1, 2, 5, 7, 8, 12, 15, 16, 18, 20).
- A lit wall sheet on the tower at Świętokrzyska: jewellery and perfume, black ground. Ours: KOREK, Powie TAK.
- The long store front from Świętokrzyska to Aleje: red half-price banners, shoe shops, sports marks, lit fashion windows. Ours: PÓŁ CENY, SPÓŹNIENI.
- The corner at Chmielna: a big dark car sheet. Ours: NOWY SUW. The hotel wall at the rotunda: three people with hair to sell. Ours: NA BROKUŁ, on the same wall.
- The stores' ads are square sheets 12 m wide over the glass, one for each shop (`banners` in eastern_wall_shops.json), not small posters between them.
- Everywhere: phones, flats, car buyers' yellow sheets, food. Ours: GOŁĄB 5G, 9 m², SKUP AUT, JAKI SOS?

## Warsaw's talk, 2026 and 2027
| Poster | What it is about | Source |
|---|---|---|
| WC PREMIUM | the park toilet in Park Skaryszewski for 647 thousand zł | se.pl and eska.pl, the year 2026 in Warsaw |
| PO 22 TYLKO KEFIR | no alcohol sold in the whole city from 22 to 6 since 1 June 2026 | rynekzdrowia.pl, interia.pl |
| TRÓJKA Z ZOO | three snow leopard cubs born in July, loved online | se.pl |
| LATO 2027 | bus drivers may wear shorts from summer 2027, after a skirt in the August heat | eska.pl |
| KAROLIN | the last station of metro line 2, opening in January 2027 | naszemiasto.pl, Warsaw in 2027 |
| TRAMWAJ KRET | the underground tram stop at Warszawa Zachodnia, "within a few months" | naszemiasto.pl |
| DONICA | new Złota: planters in front of gateways | se.pl |
| BETON BIO | Plac Centralny: a park was promised, paving came | architektura.muratorplus.pl |
| MIASTO PRZYSZŁOŚCI | first among cities of the future in a 2026 ranking | se.pl |
| REMONT 2 | Krucza, late again | naszemiasto.pl |
| LODOWISKO | the black ice of December 2026 | se.pl |
| NA BROKUŁ | the broccoli haircut, a finalist of the youth word of the year 2026 | rmf24.pl |
