# ADR-0022: A player who has not picked a language gets the phone's: Polish on a Polish phone, English on any other

- Status: proposed (lands with this pull request)
- Date: 2026-12-07
- PRs: this pull request
- Area: gameplay
- Owner: game/scripts/lang.gd (`device_code`, `resolve`, `launch_locale`); boot.gd and main.gd call `resolve`
- Guards: check_language (`_check_resolve`: Polish phone → pl, en/uk/de/ru/unknown → en, a saved pick wins, a --nosave run stays English, `--locale=` stands in for the phone)

## Context
Since 2026-11-02 the game shows one language, picked on the title (POLSKI / ENGLISH) or in
Settings; `settings.lang` is "" until the player picks. On 2026-11-08 F set the not-yet-picked
default to English on every phone. Before the beta build F asked whether the first start follows
the system language; it did not. F chose "Follow the phone (Polish or English)" on 2026-12-07.

## Decision
- `settings.lang` "" (never picked) resolves to `OS.get_locale_language()`: "pl…" → Polish,
  anything else → English. A saved pick always wins and is never overwritten by the phone.
- Test runs (`--nosave`) stay English whatever the machine's language, so shots, checks and
  baselines read the same on the Mac and in CI; `--locale=xx` stands in for the phone's language.
- Release builds read no flags (release.gd), so a player's launch always reads the phone.

## Consequences
- A Polish phone's first start (title, opening line captions, the guide) is in Polish; every other
  phone's is English, as before.
- Until the player taps a language, a phone switched between Polish and English follows it.

## Revisit when
The game gets a third language, or F wants the title to ask for the language on a first start.

## History
- 2026-11-08: English on every phone (F), in lang.gd.
- 2026-12-07: written; the phone's language (F's choice on the decision card).
