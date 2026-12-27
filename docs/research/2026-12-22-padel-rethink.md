# Padel: a faster match, swipes you can see

Date: 2026-12-22. Plan: <https://claude.ai/artifact/HnSV5myqEtGE6opWGKbhCM> (F chose parts 1 and 2 first).

## Question

- **Problem:** the padel match is long, swipes seem to do nothing, and rivals never miss a serve.
- **Today:** `game/scripts/padel3d/` (match_sim, controls, lesson, menus), opened by `padel_door.gd`.
- **Limits:** a phone at 60 fps, one stop in a drive across town, a player who may know neither padel nor the buttons.
- **To decide:** how long a match is, what a swipe shows, how often rivals fail.

## What others do

- **Short scoring.** Tennis Clash plays to 7 points because real tennis scoring is too long for a phone, and keeps two controls: a swipe hits (length is power, direction is aim), a tap moves ([GameAnalytics](https://gameanalytics.com/blog/how-tennis-clash-scored-a-golden-set/)).
- **A visible swipe.** Red Bull Padel: Court Legends, the closest game to ours, added an "improved swipe trail" in 1.03; a review still calls its swing timing sluggish ([App Store](https://apps.apple.com/app/id6747110230)).
- **Mistakes with a reason.** AI should err the way a person does and leave an opening, not roll dice on the result ([Intelligent Mistakes](https://www.gamedeveloper.com/design/intelligent-mistakes-how-to-incorporate-stupidity-into-your-ai-code)).

## What real padel says

- Professional men play 10 to 11 shots a point in 13 to 15 s ([2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC11359520/)). Our Elite averaged 19.
- Men miss 8.8 % of serves and women 13.0 % ([2020](https://www.mdpi.com/2076-3417/10/19/6693)); Italian Serie B players 22.6 % ([2022](https://www.mdpi.com/1660-4601/19/14/8386)).

## Options

| Option | Effect in trials (Tour, scripted player) | Risk |
| --- | --- | --- |
| Speed the whole clock up | not tried | shrinks the timing window, more simulation per frame |
| Shorter score and pauses | 237 s to 154 s a match | none seen |
| The same, ball 10 to 20 % faster | 122 s to 110 s, same share of points won | fewer long rallies |

## Recommendation

Games from 15:15, breaks under a second, flat strokes 15 % faster, serve faults of 22, 15 and 10 %.
Varied rally mistakes make matches longer on their own (fewer balls go out), so they wait for part 3 and are tuned with match length.
