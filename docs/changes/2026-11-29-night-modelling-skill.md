## Backlog
- fixed: new building models had no night design (night research 2026-11-29: at night only Złota 44 and the Palace read as themselves); every new or touched landmark spec now has a "Night and hours" section (night photo, family, window profile, light elements, the low sun and the wet street), `tools/check_spec.py` rule S6 holds it, `tools/spec_night_legacy.txt` lists the 289 specs written before it (only shrinks)
- fixed: the facade sheet (`tools/closeups.sh`) showed only day and night: rows are now day, dusk and night, `--rain` adds a wet night row, `--rows=` picks; the turntable has a night row (the low ring and the top at night); both run at most 3 game runs at once
- found: Part B of the night build plan owes the kit calls the specs now name (`kit_night`, `kit_edge_line`, `kit_crown_band`, `kit_lobby`, `kit_aviation`, `kit_flood`) and the closeups row "dead of night" with its clock flag
- found: no night photo store yet: night photos go to `refs/SLUG/night/` on the Mac when it is online (the cloud reaches few photo hosts)

## Roadmap
- added: "Night look: every landmark spec designs its night (Part A done 2026-11-29); Part B clock, skins and kit; Part C city passes"
