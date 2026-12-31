---
name: critique
description: "Critiques a plan, a design, a finished feature, a screen, a picture, a reel or our own way of working in Around Warsaw: a fresh reviewer who did not make it looks at the real thing first, finds what is weak and what would make it great, proves each finding and ranks at most twelve fixes. Use when F asks for a critique, another round, 'what is weak here', 'make it cooler' or a second opinion, and after every plan written with make-plan. Not for bugs in a code diff (the daily review) or a pass/fail test of a claim (play-test)."
---

# Critique (F, 2026-12-25)

A critique answers two questions: **what is weak**, and **what would make this great**. A list of faults is half
the job. The other half is F's usual ask: how to make it cooler, funnier, clearer.

## 1. Pick the lens

| Subject | Who looks | Skill or agent with the details |
| --- | --- | --- |
| Plan or design document | agent `critic` | section 3 here |
| Built feature, quest, mini-game | agent `critic`, after `play-tester` has played it | section 4 here |
| Screen, HUD, menu, the site | agent `critic` | `impeccable` (its `reference/critique.md`) |
| Anything visible: is something crooked? | agent `crooked-check`, always, before the merge | `docs/QUALITY-GATES.md` |
| Look of the game, 2D art | agent `art-director` | `screenshot-review` |
| Rebuilt place, houses | the thread | `place-match` |
| Race street | agent `street-critic` | `race-street` |
| Reel or video | agent `critic` | `reel-check` first (its sheets go to the critic), `reel-life` (boredom), section 5 here |
| How we work, our skills | agent `critic` | section 6 here |

Those skills own their subject. This one adds what they all share: the brief, the proof, the ranking and what happens next.
Codex or Astra critiques only when F asks for it or the work crosses systems (skill `codex`).

## 2. Brief the reviewer

The reviewer did not make the thing. Give them:

- F's ask **word for word**, and what F said about earlier versions;
- the thing itself: file, checkout, pictures at full size, video;
- where to look: code, the brief, the real place;
- the round number and, from round 2, the earlier findings with what was done about each.

Never give them your opinion, your worries or how hard it was. A reviewer who is told what to think finds it.

For a built thing or a picture, bring **fresh** pictures of its **weakest** places, not the best angle: the busiest frame, the far end, night, the smallest
phone, the first second, the worst wording. Put the version of its kind that F accepted (`docs/QUALITY-GATES.md`) beside it, and ask for a verdict: level, better or weaker, and where. Put the reference (the real street, the game F named) beside it.

## 3. A plan

First read F's ask alone and write in two lines what a good answer would be. Then the plan, then today's screen it builds on (play it or
open a picture), then the code. The plan argues for its own choices: treat that as the maker's opinion.

**Play it on paper:** the first five minutes and the third time, one step after another. When does the first reward come? Can the player get stuck, or
wait with nothing to do? Can they really do the central thing with today's camera and controls? This walk finds the worst faults, so do it
before anything else. Then list the **five claims that would kill the plan if they were false** and check those first; open the rest as far as they matter. Then ask:

1. **Does it answer the ask?** Point at the part that does. "Fun" and "faster" need their own section.
2. **Is it the right size?** What is the smallest version that would please F? What could be cut with nobody noticing?
3. **When does F see something?** Which part, after how many days?
4. **Is it true?** Recompute sizes, times and prices. Look at the places on the map. Is the riskiest technical piece (speed,
   a plug-in, a store rule) proven in part 1, on a phone if only a phone can show it? A review of the ground heights found that the central idea itself would break the look and take four times the memory allowed.
5. **Who was forgotten?** Traffic, police, rivals, helicopter, side jobs, both city paths, both languages, open
   pull requests. **What is saved**, and what is lost or paid twice if the app closes in the middle?
6. **What does the player already know** that this changes?
7. **Is the measure there**, with today's number? Can the acceptance test really be run?
8. **What cheap thing is missing** (section 4's "fun", "ours" and "honest" count for a plan too) that would make it feel twice as good: a sound, a face, a camera move, a joke from the city?
9. **Could a stranger build part 1** from its page?

## 4. A built thing

Play it, or watch the player's own recording, **before** reading the code or the plan. Write down the first ten seconds as they
happen: what do I look at, what do I think I must do, when am I bored? Then:

- **Clear:** does somebody who doesn't play games know what to press within a few seconds?
- **Fun:** is there a decision, a risk, a surprise? What is different the third time?
- **Ours:** would it be the same in Berlin? Which detail would make a Varsovian laugh or say "I know that corner"?
- **Honest:** nothing that Warsaw doesn't have; not childish, not a cartoon; the joke is about something real people know.
- **Pretty:** colour, light, a picture instead of a grey card; nothing floating, cut or flat.
- **Short:** half the words. Read each text at driving speed.
- **Whole:** failing, leaving, coming back, a call at the wrong moment. Mark what you could not test.
- **Worth it:** what it takes from the phone against what it gives.

## 5. A picture, a reel, a video

Go **shot by shot**, with the time of each. For each one: what is it for, where does the eye go, what is wrong, keep, cut or fix. Then the whole:
does the first second stop a thumb, is it clear what this is, does every cut join, where does it sag, does the sound carry it? Then **two or three new shots or moments** that would
beat the weakest ones, each possible with what we have.

## 6. How we work

Take the last few real cases, not the rules. For each: where did time go, what was done twice, what did F have to correct,
which step would have caught it earlier? A fix is a changed line in a skill or a check, never "be more careful". Remove a rule for every rule
you add where you can.

## 7. What a finding looks like

| # | Weight | What happens to the player, and the proof | Fix, and its size |
| --- | --- | --- | --- |

- **Weight:** S1: F would send it back, or it can't work. S2: clearly worse for it. S3: polish.
- **Proof:** `file:line`, a time in the video, a picture, a measured number. Without proof it is an **opinion**: it may stay, marked so.
- **Fix:** something that can be done, S (an hour), M (a day), L (more). "Improve the visuals" is not a fix.
- **At most twelve**, ranked by gain for work. The same fault in five places is one finding. Fewer is fine; never fill the list.

The report, in this order:

1. **Verdict** in one line: go, fix first, shrink, or drop, and the one reason.
2. **Keep:** two or three things that work and must survive the fixes.
3. **Findings**, the table.
4. **Cut:** what nobody would miss (often the most useful line for a plan).
5. **What would make it great:** one to three ideas, bold but possible, each with its size.
6. **Checked and not checked.** What you opened, played or measured, and what you only guess.

## 8. After the critique (for the author; the critic stops at section 7)

1. **Check every S1 and S2 yourself** before acting. A finding is a claim: confirmed, not a bug, or already
   fixed. Severity is often too high (of 13 rated S1 in one outside review, one held).
2. Do the confirmed ones, best gain first. Answer the rest in one line each. Something outside the task goes to `found:` in the change note.
3. Don't fix by adding. When the fix is a layer, a special case or another card, first try to remove something. F has sent back a fix that was more complicated than the fault.
4. Write what changed: a plan gets "What the critique changed"; a picture gets before and after from the same camera.
5. **Second round** on the changed version, with the first list, by a new reviewer. It asks first "is each point really fixed, not only on paper?". Then stop: two rounds,
   unless F asks for another. When F does, take fresh pictures of the weakest places; don't polish the same corner again.
6. Tell F in a few lines: the verdict, the biggest things that changed, the picture, and what is still weak. Say it plainly when the critique found the
   idea itself wrong.
