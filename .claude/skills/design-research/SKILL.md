---
name: design-research
description: "Researches how other games solve a design problem before Around Warsaw plans it: GDC talks, postmortems, dev blogs, UX articles, forums and comparable games, then says what fits our game. Use as the first step of any gameplay, design, UX or new-system plan of about a day or more (docs/WORKFLOW.md \"The loop\"), or when F asks how others do something."
---

# Design research (F, 2026-12-13)

Before we plan a gameplay, design or UX change of about a day or more, or a new system, we look
at how other games solved the same problem. We find what worked and failed for them, and what
fits ours. Fixes, content, text and polish skip this step.

## 1. Frame the question (5 lines)

Write down:
- the player problem in one sentence (for example, "chasers get stuck in traffic and the chase stops being fun");
- what we have today (the owner from `docs/architecture/extending.md`);
- the limits: an isometric small car, a phone at 60 fps, short sessions, Warsaw humour, one developer;
- what a good answer must decide.

## 2. Gather sources (a Sonnet subagent, about 20 searches)

Run the searches in parallel. Prefer primary sources, where the people who built the game explain it:
- **GDC Vault and other talks** (GDC, Digital Dragons, Nordic Game) and their slides.
- **Postmortems and dev blogs** (Game Developer / Gamasutra, studio blogs, AI and Games, Game Maker's Toolkit).
- **Design and UX writing** (Game UX Master Guide, Celia Hodent, Mobile Free to Play, Deconstructor of Fun for mobile loops).
- **Players' views** (Reddit, ResetEra, Steam reviews): what players praise or hate. This is evidence of feel, not of how it was built.
- **3 to 6 comparable games**, both close (isometric or top-down drivers, mobile open worlds) and famous (GTA, Mafia, Driver, Burnout, Crazy Taxi, Watch Dogs). Look at what they do, and why.

For each source, record its link, its date, what it claims and how strong it is (a primary talk beats a forum guess). Drop SEO filler and AI-written listicles. When two sources disagree, say so. The subagent returns at most 4 KB.

## 3. Apply it to our game (Opus, the thread)

For each idea, ask:
- Does it fit a small car seen from behind (the default) and from above on a phone?
- Does it fit our budget (draw calls, script time; skill `godot-mobile-perf`)?
- Does it fit our owners and data?
- Does it fit our tone (skill `warsaw-tone`)?

Name what we would copy, what we would change, and what we would not do, with reasons.

## 4. The brief (at most 2 pages)

Save it as `docs/research/YYYY-MM-DD-topic.md`, in this order:

1. **Question**: the 5 lines from step 1.
2. **What others do**: one short paragraph per approach, with the games and links.
3. **What worked and what failed for them**: evidence, with links.
4. **What fits us**: 2 or 3 options, each with its cost in agent days, its risk and what the player feels.
5. **Recommendation**: one option and why.
6. **Sources**: link, date and one line each.

The plan (skill `make-plan`) links to the brief, and the plan's critique (skill `critique`, docs/WORKFLOW.md "The loop") reads it too. The brief goes in the plan's PR, or in its own docs-only PR.

## Keep it lean

- About one hour of agent time and 20 searches. Stop when new sources only repeat earlier ones.
- One brief per plan. Don't redo it for every phase, but add to it when a later phase asks something new.
- Never copy another game's assets, names, levels or look. We study mechanics and feel, and we build our own (CLAUDE.md "Content").
