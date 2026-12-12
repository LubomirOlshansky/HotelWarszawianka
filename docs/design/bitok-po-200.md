# Bitok po 200: the hidden hookah night (F 2026-12-11)

F's ask (2026-12-11): replace the friends-only joke "Dym u Senatorka" (Ivan and Bogdan) with a
night aimed at Ukrainian Threads: the crypto bros, the arbitrage team and the UGC creators. The
research and the proposal are the Claude Doc "Bitok po 200" (linked from the pull request).
Defaults F accepted with "go": game lines PL+EN with Stas's Ukrainian words in Latin letters
(brat, tiemka, bitok, kalik); Ukrainian only in the reel's captions; no in-game voice.

## The night

| Step | Where | What happens |
| --- | --- | --- |
| Hidden start | Browary Warszawskie meet (loud_cars.gd frame, `Shisha.SPOT_ST`), in the quest's hours | Stas in a black puffer with a green phone glow stands by the white coupe. Stop beside him (18 m, under 9 km/h, 0.8 s, not flying, nothing else on) and he leans to the window: "👋 STAS" with the kit's BIORĘ / NIE TERAZ. No pin, no QUESTS row, no call. After a no he waits until the car has gone 45 m and a minute passed. |
| The reel's ring | `--shisha-call` only | "📞 STAS" asks you to come to Browary; the game itself never lets the call clock count (`auto` off in main.gd). |
| The drive | Browary to Emilii Plater 53 (~1 km) | Stas's lines (board, four of the leg's, arrive). The status line's count is the BTC ticker ("BTC 47 312 $ +0,4%", starting 46.2-48.4k like December 2026): a crash is a rugpull, a hard brake a liquidation, two seconds over 60 km/h a pump, each with a Stas line (one per 6 s). |
| The door | SENATOREK lobby, WFC (lounge.gd) | Artur asks "W jakiej sprawie?": NA STOLIK goes on to the password; the other two are asked again, the second miss lets them in out of pity. The password: BITOK PO 200, PODAJ SEED-FRAZĘ or POKAŻ WYKRES, each with its scene. Nobody answering is Stas answering right. |
| The table | the room, 38th floor | The three votes (who picks: STAS / TIMA / MISTRZ; strength STABLE / HOLD / X100; the pipe HODL / MOON / LAMBO), Mistrz Edik's mix of crypto jars (the rugpull jar is Stas's legend), the coal and the draw as before. Tima (the arbitrage team) at the next booth. |
| The balcony | the terrace | Vika films UGC and sends them back in ("Wracamy"), then the pump finale inside. |
| Back | Stas's kerb at Browary | The ticker again, the pay (120 zł, respect by the mix; half and none if they left), the card "BITOK PO 200" with the satoshi joke. |

## Rules

- Hidden: no story, no pin, no marker, no QUESTS entry. Replayable by stopping by him again.
- Parody names only (SENATOREK, no real lounge; "senator lounge" is in brand_denylist.json). No
  real people, no real exchanges or coins beyond the word Bitcoin, no gambling or drug jokes.
- Lines: game/data/shisha.json, under 90 characters, speakers Stas, Artur, Winda, Kelner, Edik,
  Tima, Vika. The check is game/tools/check_shisha.gd (step `shisha`).

## The look (second pull request)

- Eight floor fans by the tables (`Lounge.FANS`); a puff in front of one at head height is pushed
  along it (`fan_push`), so the smoke bends.
- Tima's booth: two open laptops with a cold screen glow. Over the bar: the BITOK PO 200
  lightbox (a gold panel with dark pixel-font words, all in the room mesh).
- Vika's ring light and tripod on the balcony, turned to her seat.
- Stas wears the «KAMIEŃ WYSPA» compass patch on his left sleeve (F 2026-12-11, "а шо по стоун
  айленду?"): a parody badge, yellow-green with a black compass and two buttons, in one unshaded
  mesh with his phone's glow (`Shisha.badge_mesh`). The real name is in brand_denylist.json.
  Lines: Stas's patch "z Wólki", Artur lets them in "za patch", Vika asks if it is real.
- Cost: the room mesh stays one surface (+1.9k triangles), no new draw call in the lounge;
  Stas's figure keeps its two draw calls.

## Later pull request

1. Codex portraits for Stas, Artur, Edik and Vika; the reel flag and the 10-shot reel with UA
   captions.
