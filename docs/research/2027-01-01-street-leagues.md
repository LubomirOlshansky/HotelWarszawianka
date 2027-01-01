# How street racing games build tracks, leagues and rivals (1 Jan 2027)

Question: what makes leagues of city races fun, and what of it can a small low-poly game do? Read next to
[race-craft](../design/race-craft.md) (how our rivals drive), [race start](../design/race-start-spot.md) and
[fun driving](2026-12-31-fun-driving.md). Seen: four YouTube videos by transcript (the
Underground 2 one for its first 18 minutes), three Instagram reels by their text, the rest are articles.

## Leagues and tournaments

- **Underground had few streets and many events.** 112 events in five chapters, 12 of them tournaments that often close a
  chapter; a batch opens the next ([wiki](https://nfs.fandom.com/wiki/Need_for_Speed:_Underground/Underground_Mode)). Every route
  could be run both ways; a tournament gives points by place over several races, and the knockout drops the last car each lap
  ([race modes](https://nfs.fandom.com/wiki/Need_for_Speed:_Underground/Race_Modes)).
- **It was too long.** One player's review would cut the 112 to about 80 because the last 20 feel the same, liked meeting the same corners
  again (you learn the braking points), and liked the knockout best
  ([Cadence](https://cadence.moe/video-games/need-for-speed-underground)).
- **Underground 2 lost the rhythm.** Driving to each event and leaving the motorway slowed it; the quick race-to-race pace of
  the first was missed; what stayed is four districts that each look like themselves, and clear signs. Its last rival failed: nobody had met him on
  the way ([retrospective, video](https://www.youtube.com/watch?v=ZEG9VGxg70Y)).

## Tracks

- Lanes about 1.6 cars wide, corner speeds within about 30 % of each other, an easier corner before a tight one, exits wider than
  entries, a height change that opens a view ([rational track design](https://gamedeveloper.com/design/a-rational-approach-to-racing-game-track-design)).
- Real city: surface first and play it early, then the landmarks people expect, and change the layout where it plays badly
  ([Project Gotham Racing 2 diary](https://www.gamespot.com/articles/project-gotham-racing-2-designer-diary-2/1100-2911774/)).
- Underground's arrows, closed streets and start lines also came from a licence holder who wanted no illegal racing; they made the way
  readable ([developer interview](https://lparchive.org/Need-for-Speed-Most-Wanted/Update%2011)).
- Long easy stretches with short hard ones between them: two hard corners of the same kind, where you get better at one by learning the other, and an easy
  run before the line ([F-Zero X track taken apart, video](https://www.youtube.com/watch?v=1EWJJppFs08)).
- Small team: sketch, rough track, long tests at several speeds and with the AI, kerbs and dressing only weeks later
  ([Miracle Karts, Godot](https://itch.io/devlog/649321/miracle-karts-devlog-3-making-tracks.amp)).
- Straights get dull and too many bends hide the goal, so Mario Kart World gave the straights something to do
  ([Nintendo](https://www.nintendo.com/en-gb/News/2025/May/Ask-the-Developer-Vol-18-Mario-Kart-World-Chapter-2-2832717.html)).

## Rivals

- Underground's rivals drove to a good lap time plus some seconds by level; a rope was the stopgap (same interview).
- Players ask for named rivals, room for a real fight and a beatable pace, not a rope
  ([GamesRadar](https://gamesradar.com/most-modern-racing-games-suck-heres-what-theyre-doing-wrong)).
- Seven developers' racing AIs on tracks they had not seen: the careful ones that slow for the corner went through, the fast ones
  ended in the wall ([video](https://www.youtube.com/watch?v=5a5O8yQpQu8), first half). A fixed line alone fails when somebody is in
  the way; weigh every direction by wish and danger ([Godot devlog, video](https://www.youtube.com/watch?v=IURWQt-Cvuc)). Ours already
  brakes for bends and picks a side to pass.
- On a solo maker's reels about racers in traffic, the best liked wish (937 likes) is to keep a few bad drivers in the field;
  others want a driver to fit the car's stereotype and to flinch at a near crash
  ([reel](https://www.instagram.com/p/DhL_g3XhYuZ/), [earlier one](https://www.instagram.com/p/DgK4-IYh7V7/)).

## Width, edges, barriers and nitro (second, short round)

- A lane of 1.6 car widths, two lanes for three cars side by side, a shoulder of 50 to 75 % of a car
  ([arcade track design](https://gamedeveloper.com/design/feature-the-fundamentals-of-arcade-style-racing-track-design)).
- "Invisible walls are terrible"; not too narrow near the start; what is in the way is seen from afar
  ([SuperTuxKart](https://supertuxkart.net/Making_Tracks:_Gameplay_Fundamentals)).
- A dozen known places per city as points to steer by, and each district looks different
  ([Midnight Club II diary](https://www.gamespot.com/articles/midnight-club-ii-designer-diary/1100-2911351/)).
- Most Wanted closes its streets with lit arrows ([maker's interview](https://lparchive.org/Need-for-Speed-Most-Wanted/Update%2011)); a barrier costs a lot of speed there, and nitro
  comes back while you drive ([guide](https://www.gamepressure.com/needforspeedmostwanted/the-basics-car-handling/zb1fd)).
- Underground's walkthrough lets the outer wall turn the car at a right angle and pushes rivals into walls, which costs them more; nitro is kept for the last straight
  ([GameSpot](https://www.gamespot.com/articles/need-for-speed-underground-walkthrough/1100-6085684/)).
- In most games boost is given in exchange for something; best used out of a bend or to pass ([Giant Bomb](https://giantbomb.com/wiki/Concepts/Boost)). Burnout's makers chain it: a whole
  bar burnt fills the next ([PlayStation Blog](https://blog.playstation.com/?p=209647)).
- Not found: a maker's own numbers for speed lost at a wall, by angle. Ours are to be tuned by driving.

## What fits us

1. Few streets, many races: the same corners again in a cup. The other way round only where our one-way streets allow it.
2. A league is three tracks and a cup, about 20 minutes. Twelve tracks, not 112 events.
3. From one race to the next by one tap. The drive to the start is only for the first time.
4. The last rival is met in the first league and talks on the way.
5. Track first, plain; dressed only after somebody wants to drive it again.
6. A driver's fault that one can see and use is worth more than a cleverer line.
7. Not taken: a rope, style points, a police chase inside a race, a cut-scene story.
