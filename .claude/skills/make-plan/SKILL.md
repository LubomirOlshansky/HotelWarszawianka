---
name: make-plan
description: "Writes the build plan for a change to Around Warsaw: the ask and its measure, facts checked in the code and by playing, what the player meets step by step, the smallest version that answers the ask, then parts as pull requests with files, guards and agent-days. Use when F asks for a plan, ideas ranked by importance or 'how would we do this', and before any gameplay, design, UX or new-system change of about a day or more (docs/WORKFLOW.md \"The loop\", step 1). Fixes, content, text and polish skip it."
---

# Make a plan (F, 2026-12-25)

Built from the project's own history: about 20 plans and their reviews, and what F took, cut or sent back.
A good plan here is small at the start, exact in the middle, and honest about what nobody knows yet.
Opus writes it. Research comes first (skill `design-research`), the critique after (skill `critique`).

## 1. Fix the ask (before reading any code)

- Copy F's ask word for word, translated if needed, with the date. If it can be read two ways, say which reading you took.
- Say in one sentence what the **player** gets. Say in one more why it matters now.
- Name **the measure and today's number**: a play-stats event, a time from the title, a frame time, a score on a picture.
  Player numbers: `docs/STATS.md` says which events exist and how to ask PostHog. Leave out our own phones, the Mac and dev builds, split by build, and
  name a small sample as small. No number yet? Getting it is part 0.
- **Test the premise.** Where is the loss really? A number or a cure that comes with the ask is a claim too. In the trial of this skill, a plan to clear the
  screen for the first delivery found that most players finish that delivery and leave in the minutes after it.
- Look for what exists: `docs/plans/`, `docs/design/`, `docs/research/`, project memory, and open pull requests on the same files
  (`gh api "repos/{owner}/{repo}/pulls?state=open&per_page=100"`, then `/pulls/N/files` for the likely ones).
  An idea F already turned down comes back only with what has changed since.
- Choose the size. **Under a day:** no plan, build it. **1 to 3 days:** the short form. **More:** the full form (both in step 5).

## 2. Get the facts

A plan written from memory is wrong in the places that cost most.

- **Play or look at today's version first**, from the title, at phone size, and take pictures (skills `play-test`,
  `screenshot-review`). Time what the player waits for. Constants in the code are not timings.
  Can't run it? Use an existing picture, write "not played", and make playing it the first task of part 1.
- **Read the owner** of each piece (`docs/architecture/extending.md`): name the function, the value and the file. Check that each
  hook you count on exists and does what its name says.
- **List who else uses it**: traffic, police, rivals, trams, the helicopter, side jobs, saves, both city paths, both
  languages, both kinds of steering. Forgotten users of a shared system are the most common finding of our reviews.
- **Put places on the map** (map and story work): coordinates checked against roads, footways and walls. Two past plans stood things on a pavement or flew through towers.
- **Take the research with real references**: games, videos, places. What would we copy, what not, and why does it fit a small
  car seen from behind (the default) and from above on a phone?

Each fact in the plan says how it is known: measured, played, read in `file:line`, or **assumed**. Assumed facts get checked in the first part.

## 3. Design from the player's side

- Write what the player **sees, does and hears, step by step**, from the moment before they meet it to the moment after. Include the
  first time, a failure, leaving in the middle and coming back.
- Answer the word in the ask. If F said "fun", the plan has a section on what makes it fun; if "faster", a number before and after.
- **Find the smallest version that answers the ask**, and put it first. One place, one street, one mission. What it
  teaches decides the rest. If the smallest version can't move the measure, say so and recommend the next size up.
- **Cut what needs its own rescue code.** An option that brings a special case, a second state to save or an exception for one mission usually costs more than it gives.
- Check it against the core design doc and the tone (skill `warsaw-tone`): could this be in any city? Is it
  something Warsaw really has? Is it funny without being a cartoon? Is every text short enough to read while driving?
- When the look changes, give it as **pictures, not words**: two or three real options (a mock-up over a game frame, a test render), with
  one recommended. A text-only screen is a draft, not an option.
- Say what it costs the phone: draw calls, script time, memory, against the budgets (skill `godot-mobile-perf`). If it may be too slow for what it gives, the plan says what is dropped.

## 4. Cut it into parts

- Every part is **one pull request**, useful alone, safe if the next part never comes.
- **The first or second part changes something F can see.** Groundwork that shows nothing until part 9 means the order is wrong.
- Riskiest question first: if the whole plan hangs on a frame time or a look, part 1 is the test, with the number at which we stop.
- Each part has: what changes for the player, files and functions, values, the guard (which `check_*.gd` it extends and what it asserts), the trap, agent-days, and what it waits for.
- A fresh thread must be able to build a part from its section alone, without asking.
- Estimates are in agent-days. Our plans grew by 15 to 25 % in review, nearly always for saves, checks and the second city path. Count those from the start.

## 5. Write it down

`docs/plans/YYYY-MM-DD-name.md`. Say each thing once: a part points at the step numbers of the player's path instead of telling it again.

**Short form** (1 to 3 days, one or two pages): In short · What the player meets · Facts it stands on · Parts · Not here · Questions for F.
**Full form** (more than 3 days), without the sections that have nothing to say:

```markdown
# Name: build plan
Date. F's ask, word for word. The reading taken. Links: research brief, earlier design, critique.

**Goal** and **measure**: today N, wanted M, read from X.
## In short              the idea, first visible change, total days (5 lines, for F)
## What the player meets step by step, with pictures of the options
## Facts it stands on    each: measured / played / file:line / assumed
## Rules for all parts   owners, budget, saves, what never changes
## Part 1..n             player, files, values, guard, trap, days, waits for
## Order and cost        table; where F can stop and still have something good
## Checks for the whole  how we know it worked; what only the phone can show
## Not here              what was left out, and why
## Questions for F       each with the default that is built if F says nothing
## What the critique changed
```

## 6. Critique, then F

1. Run skill `critique` on the file. Work each finding in or answer it, and write the ones that changed the plan in the last section.
2. Fable's one final pass only when the plan is over a day of work or can't be undone (CLAUDE.md "Model routing").
3. Show F only what F decides: "In short", the pictures, and one card with two to four sizes of the work. Recommend the
   smallest that answers the ask. F nearly always takes the small first step, then asks for more.
   Work F already picked at this size needs no second yes; ask again only if the size or the idea changed. Each option has its days and what the player gets. Ideas come ranked by gain for work, with a map or a picture where there is one.
4. The build goes to fresh threads, one part each: goal, the plan's section, what was ruled out, how to check.

## Before you call it a plan

- [ ] The first page answers F's own words, and the measure has today's number.
- [ ] Somebody played or looked at today's version, or the plan says nobody did and who will.
- [ ] Every hook, place and number was opened and checked, or is marked assumed.
- [ ] Something visible comes in part 1 or 2, and stopping after any part leaves a whole game.
- [ ] Other users of the system, saves, both city paths and both languages are named.
- [ ] No open pull request is rebuilding the same files, or the plan says who goes first.
- [ ] Every acceptance test can really be run, by somebody named.
- [ ] Each question for F has a default.
