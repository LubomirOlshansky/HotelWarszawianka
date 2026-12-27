# What players spend money on: how other games do it

22 December 2026. For the plan [Mirek's shop, part 1](../plans/2026-12-22-mirek-shop.md).

## Question

- **Player problem:** players open Mirek's shop and leave with nothing.
- **Today:** `upgrades.gd` sells cars, an engine, tyres, nitro and two looks; `garage.gd` sells paints.
- **Limits:** a small car seen from above on a phone, short sessions, about 15 zł a minute, one developer.
- **A good answer decides** what is sold first, at what price, and how the player sees what they bought.
- **Numbers** (PostHog, 45 days to 22 December, builds before 21 included, so a direction only): 94 players, median
  earner 180 zł in total, 19 opened the shop, 4 bought, 8 of the 19 had under 100 zł.

## What others do, and what worked

| Game | Worked | Failed |
| --- | --- | --- |
| [Tiny Terry's Turbo Trip](https://www.godisageek.com/reviews/tiny-terrys-turbo-trip-review/) | a small, funny shop where each buy does something; "always feels rewarding" | |
| [Taxi Life](https://gamegrin.com/reviews/taxi-life-a-city-driving-simulator-review) | | cars and hired drivers alone gave "no real sense of progression" |
| [GTA Vice City](https://www.gamesradar.com/the-gta-trilogys-vice-city-underlines-the-importance-of-autonomy-in-sandbox-games), [GTA IV](https://avclub.com/grand-theft-auto-iv-removed-economic-opportunity-to-tel-1798283372) | buying a business makes the city yours | saving it all for after the story |
| [Vice City Stories](https://gta.wiki/w/Empire_Building) | sites in three sizes with daily pay | rival attacks, ["really tedious"](https://gamesradar.com/grand-theft-auto-vice-city-stories-review/2) |
| [The Godfather](https://www.gamesradar.com/the-godfather-18/) | money has a clear use | the same takeover each time |
| [Yakuza 0](https://medium.com/super-jump/a-ux-analysis-of-real-estate-royale-yakuza-0s-game-within-a-game-876b57ad1640) | shops join because you helped the owner | too many numbers |

These are reviews and critics' articles, not talks by the people who built the games.

## What fits us

1. **A better shop** (6 to 8 agent-days): cheap things with an effect you feel or see from above.
2. **One business** (5 to 6): a share in a kebab stand, as a test after the shop.
3. **A city empire** (20 to 28): only if the test passes.

## Recommendation

The better shop first (F's choice, 22 December). Few players have played long enough to reach houses and businesses.
