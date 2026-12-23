# QUESTS menu: how other games lay out a quest list (22 Dec 2026)

## Question
- Problem: the three large cards are easy to see but hard to scan, and the full list behind them is one long scroll of about 35 rows in five groups. F remembers The Witcher having a proper, separated list.
- Today: `quest_book.gd` (groups, items), `quests_screen.gd` (front page, list and sheet), PR #1864.
- Limits: a phone on its side, about 330 pt of height under the header, 44 pt touch targets, short sessions.
- To decide: how the groups are separated, and how much shows at once.

## What others do
- **The Witcher 3**: the journal separates main quests, side quests, contracts and treasure hunts [1]. The folding groups with details on the right are from memory; no source found described the screen.
- **Cyberpunk 2077**, update 2.0 (2023): the same studio moved jobs into "separate tabs, depending on type" and shows the distance to each quest in the journal [2].
- **Zelda: Breath of the Wild**: the log has separate sections with their own marks: main, shrine, side, memories [3].
- **Genshin Impact** (January 2026, also on phones): a new overview sorts quests by category, so returning players see where they left off [4].
- **Assassin's Creed Shadows**: a board of people and groups. One writer calls it one of the best parts of the game [5]; another says it gives no easy way to gauge which side quests matter [6].

## What worked and what failed
- Nielsen Norman Group: "Card layouts are less scannable than lists", they take more space and hide ranking [7]. This supports F's reaction.
- The Witcher 3 was criticised for tiny text on release (2015) [8]. Our floor stays 13 pt for labels.
- Limits of this evidence: no developer talk on quest menus turned up, and the player threads on Cyberpunk's journal could not be opened.

## Options (drawn with the game's real quests)
- **A. One list, groups fold.** Closest to the remembered Witcher. On a phone the five group names take most of the height: with STORY open, four rows show and FRIENDS, SIDE JOBS and RACES are below the edge.
- **B. Groups on the left, one list, details on the right.** All five groups always show with their counts, and six rows of the chosen group fit. Distance has its own column. On the smallest phone the sheet is narrow: its picture goes, and two buttons must stack.
- **C. A column for each group.** Shows most at once (about 18 quests), but long names are cut on small phones, the fourth and fifth groups need a sideways swipe, and details need an extra tap.

## Recommendation (F picked B, 22 Dec)
B. It opens on the group with the next step, that row chosen and marked NEXT. Finished rows are ticked and later ones dimmed. It replaces the three cards. The "not tried yet" idea can become a small tag on a row.

## Sources
1. https://www.gamepressure.com/thewitcher3/categories-of-quests/zc7858 (guide, undated)
2. https://www.cyberpunk.net/en/news/49060/update-2-0 (developer, 21 Sep 2023)
3. https://zeldawiki.wiki/wiki/Adventure_Log (wiki)
4. https://gamesandchill.com/en/news/genshin-impact-version-luna-iv-introduces-new-quest-overview-interface-and-recollection-feature/ (news, 13 Jan 2026)
5. https://robotsoverdinosaurs.net/?p=130336 (opinion, undated)
6. https://punishedbacklog.com/things-assassins-creed-shadows-gets-wrong/ (opinion, 6 Aug 2025)
7. https://www.nngroup.com/articles/cards-component/ (research group, 6 Nov 2016)
8. https://kotaku.com/the-witcher-3-s-tiny-text-is-a-nightmare-to-read-1705783946 (press, 20 May 2015)
