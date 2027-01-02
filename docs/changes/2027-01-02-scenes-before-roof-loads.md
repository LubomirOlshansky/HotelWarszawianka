- Funny street scenes come up about half as often again: a car with a sofa on its roof no longer takes their turn, it only fills a street that stays empty.

## Backlog
- fixed: a roof load held the street until it was met (about 22 s) and then for the full gap of a real scene, so crashes, boars, dogs and couriers lost about half their turns (#2392, #2398)
- found: a big scene whose kind has no room (crash, tow truck, taxi check) keeps asking for the same kind: 372 refusals in 90 minutes of driving; the lane works (#2352) bring a limit of six tries
- found: Trakt Królewski and the small streets of Śródmieście Południowe and Muranów have few stretches with two lanes one way, where most big scenes need to stand

## Evidence
`tools/street_districts.sh --hours=11:00` (nine districts, ten minutes each, the same ways on both sides, behind the car):

| | Before | After |
|---|---|---|
| Real scenes seen a minute | 0.52 | 0.80 |
| Roof loads a minute | 0.82 | 0.67 |
| Kinds of scene met | 13 | 20 |
| Time with nothing new for over a minute | 9 % | 5 % |
| Longest empty stretch of a drive, middle one | 92 s | 69 s |
