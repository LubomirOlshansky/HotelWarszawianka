# A wedding convoy with photo stops

Date: 2026-12-23. Plan: `docs/design/wedding-quest.md`.

## Question

- **Problem:** the player follows somebody through a living city and takes pictures, and neither part may turn into waiting or into a fail screen.
- **Today:** the tour kit (`tour.gd`: pick up, stops, cards), town cars in wedding ribbons (`road_life.gd` sends four of them now and then), the racers' driver (`traffic.gd`, `race_session.gd`), a free photo mode in Settings (`fotka.gd`).
- **Limits:** a small car seen from above on a phone, 60 fps, one sitting, warm humour.
- **To decide:** what happens when the player falls behind, what one tap does, what a bad picture costs.

## What others do

- **Follow missions** are remembered for failing at once when the target is too far or too near, for slow targets and for long runs without a checkpoint; the car versions add a clash: the target obeys the traffic, the player doesn't, and traffic can ruin the target ([TV Tropes, forum grade](https://tvtropes.org/pmwiki/pmwiki.php/Main/StalkingMission)). Designers' usual cure is to give the pace back to the player ([Game Developer, 2016](https://gamedeveloper.com/design/can-we-fix-escort-mission-game-design-)).
- **GTA's biker convoys** nag instead of failing: ride too far ahead and the leader shouts you back into formation; riders who fall far behind you reappear nearer ([GTA wiki](https://gta.wiki/w/Convoy_Riding)).
- **Assassin's Creed Black Flag Resynced** dropped the instant fail from its tailing missions ([Insider Gaming, 2026](https://insider-gaming.com/tailing-missions-have-been-revamped-in-assassins-creed-black-flag-resynced/)).
- **New Pokémon Snap** scores pose, size, facing and place in the frame ([Nintendo Life, 2021](https://www.nintendolife.com/news/2021/01/nintendo_explains_how_photo_evaluation_works_in_new_pokemon_snap)).
- **Beasts of Maravilla Island's** developer argues for yes/no goals over grades, and for letting players choose their favourites: grades feel like work for a client ([Game Developer, 2024, primary](https://gamedeveloper.com/design/the-eye-of-the-beholder-measuring-player-success-in-photography-games)).
- **TOEM's** playtesters took pictures the game judged wrongly; extra checks were added ([Game Developer, 2021, primary](https://gamedeveloper.com/design/q-a-designing-the-photogenic-vignettes-and-camera-play-in-snap-happy-adventure-i-toem-i-)).
- **Dead Rising** has a named category for funny failures, "Outtake" ([wiki](https://dead-rising.fandom.com/wiki/Photography)).

Not found: published distances or fail times of any convoy mission, a talk on convoy pacing, a wedding photographer driving mission. Our numbers are our own measurements.

## Polish weddings

- **Brama weselna:** neighbours block the convoy's way in costume, with a table or a rope, and let it go for a bottle or sweets ([Onet, 2016](https://kobieta.onet.pl/slub/wesele/tradycje-i-zwyczaje-weselne-brama-tort-i-polskie-przyspiewki-weselne/4cbfkbf), [blog, 2019](https://zwyklapannamloda.pl/2019/08/bramy-weselne-czyli-slogi-czy-sa-zenujace.html)). In our game: sweets.
- **"Gorzko!":** guests chant until the couple kiss ([Culture.pl, 2020](https://culture.pl/pl/artykul/polskie-wesele-dawniej-i-dzis)).
- **Photo sessions in Warsaw:** the Old Town and its squares, Łazienki, the University Library's roof garden ([Eska, 2024](https://www.eska.pl/news/te-miejsca-wybralabym-na-sesje-slubna-w-warszawie-maja-magiczny-klimat-aa-tM96-yh8F-915A.html)).

## What fits us

| Option | Cost | Risk | What the player feels |
| --- | --- | --- | --- |
| A. A tour with ribbons: no convoy, photo cards at stops | 1.5 days | low | the Dekalog tour again |
| **B. One lead car to follow that waits for you, guests behind you, one-tap photos** | 9 days | medium: the lead car in traffic | a merry chase with stops |
| C. A free camera to aim at every stop | 12 days | high: small targets on a phone, false "bad" pictures (TOEM) | a photo game that stops the drive |

## Recommendation

B. The convoy never fails you, keeping close pays a little, falling behind says something funny, one tap takes a picture, and a bad picture is the funny one in the album.
