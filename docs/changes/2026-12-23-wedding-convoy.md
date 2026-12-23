## Roadmap
- added: "Side quests: Foto Wesele, the wedding photographer (plan in docs/design/wedding-quest.md; the convoy is in behind a flag, next are the stops, the photo, the words)"

## Evidence
Cloud, headless, prebuilt city, `--probe --bench-seconds=60`, leg 1, the convoy against the same drive without it:

| | traffic | all scripts |
| --- | --- | --- |
| without | 0.81 ms | 5.30 ms |
| four racers (first version) | +0.55 ms | +0.46 ms |
| one racer, three town cars | +0.16 ms | +0.27 ms (people +0.17, the same code in both runs) |
