# Why reels take so long, and the place-first pipeline

F asked on 2026-12-18 why we stall on reels, and whether a remodel a reel needs should go to its
own thread first, be built properly into the game from start to finish (3D Tiles, every photo, the
night look), and only then get filmed. This brief is the evidence and the answer. The rules it led
to are in `docs/WORKFLOW.md` ("Reels: model the place first, then shoot") and in the skills
`shoot-video` and `model-from-photos`.

## The evidence (project notes and thread history, 7-18 Dec 2026)

| Reel | Days to the final | Where the models were made | Shoot rounds |
| --- | --- | --- | --- |
| Powiśle club (10-12 Dec) | 3 | Houses and the saucer in their own PRs (#1531, #1547), merged before the final render | 1 final + a snow variant |
| Pawilon / BUW (10-12 Dec) | 2 | Refits in PRs #1503, #1526 and #1535, merged before the render | 1 frame, 7 versions of the same frame |
| Time and weather (13-15 Dec) | 2 | Its own modelling thread (Aleje + Smolna, PR #1594), merged into the reel branch | 7 previews of one frame, then the final |
| Christmas tram (13-18 Dec) | not final after 5 days | Plac Bankowy, Błękitny and Kino Muranów were remodelled after the takes were shot | 5 take sets (v2-v6), each re-rendered after a remodel |
| Night drive, "Warsaw, 2 a.m." (7-18 Dec) | **not final after 11 days** | Film-only patches on the Mac, inline fixes in the reel thread, and about ten side threads started by what each shoot showed | 6 rounds: two photo tables, wet-look samples, the v1 draft, 126 candidate stills, the 34-take route video, and a re-shoot of the v1 shots still owed |

The reels that finished fast had one frame, and every model in that frame was a merged PR before
the final shoot. The slow ones had many places, and they found out what needed modelling by
shooting.

## Root causes, ranked by the time they cost

1. **Shooting finds the model list, one round at a time.** Each shoot round showed new weak places
   (Plan B missing, the shop fronts, the pharmacy, Pod Gigantami, the Nowy Świat bar, the boxes at
   Plac Trzech Krzyży). Each one started a model, then every shot was taken again. The night reel
   has had six rounds and still has no final cut.
2. **Stand-ins instead of the model.** Twice the Mac built a film-only pharmacy box: first on the
   wrong side of the avenue, then confused with Pod Gigantami. None of it could ship, the shots on it
   were wasted, and F had to catch it from a frame. A stand-in costs a shoot round and still leaves
   the real model to do.
3. **Place identity guessed from names.** "The pharmacy from the song" went from Ujazdowskie 47 to
   Pod Gigantami and back over three messages. A coordinate check settled it in minutes, but only
   after F got angry. Nobody pinned the address, the coordinates, the photo and the side of the
   street before modelling started.
4. **Decisions lost between versions.** F's picks and fixes lived in chat across 30-plus messages and
   three hops (F, then the reel thread, then the Mac or a modelling thread, then back). The v1 shots
   F asked to re-shoot were folded into a new route video without labels, and F had to ask where
   they were. There was no single list of shots.
5. **Reel-only branches drift from the game.** Night looks, the palm without its billboard, the tram
   switch and crowd holds were made as branch-only or environment-variable patches on several reel
   branches. Each new merge meant a merge, a re-bake (13-18 min) and a re-render. Rigs that went to
   main (`promo_powisle.gd`, `promo_reel_pawilon.gd`) did not cause this.
6. **The concept moved while shots were being rendered.** The story, the route, the length (16, 47
   and then 25 s), the grade (looks A, B and D, then fog), and Krakowskie in and then out, all changed
   after takes existed. A creative change is F's right, but each one after a shoot round cost a full
   re-shoot.
7. **One Mac, many queues.** The promo build, phone benches, Autopilot runs and three reels share
   one machine, and the Mac session takes only F's words. A shoot that has to be redone waits again.

## Where F is right, and the corrections

**F is right on the main point.** A place a reel needs goes to its own modelling thread. It is built
into the game from start to finish by the `model-from-photos` gates (3D Tiles shape, a photo of
every side, the night photo and look, turntable and facade sheets), merged to main, and only then
filmed. The quality stays in the game, and the reel thread never spends tokens on models it can't
ship. The three fast reels above all worked this way.

Four corrections make it work:

1. **Scout before modelling, cheaply.** You only know what to model once you see each shot. That
   needs one cheap still per planned shot (cloud, 540p, the car in frame at the shot's framing, the
   reel's time and weather), not video takes. One scout sheet gives the whole model list at once,
   instead of six rounds of discovery.
2. **Gate per place, not per reel.** Shots of places that are ready get shot while other places are
   still being modelled. A reel does not wait for the slowest house.
3. **Model to what the frame shows, then stop.** The hero building in a shot gets the full build.
   Background houses only get work when the scout still shows them wrong (a grey block, a pasted
   front). Remodelling "the whole street from zero" for a 1-second pass is days of work. That scope
   is F's call, and it goes to F as a choice, not a default.
4. **Camera tools are not models.** A camera path, a held clock, a posed car, hiding a tram, a crowd
   hold and the colour grade are reel tools. They stay reel-side, but they are committed (a
   `promo_*` rig on main behind a flag, or `tools/reel/`), never a shell variable on one machine.
   Anything that changes how the city looks (a facade, a sign, a shop front, a light, a prop) is a
   game change in an owner's PR.

## How studios do it

Film and game-trailer production work the same way. First comes previs or an animatic (cheap
stand-in shots to lock the shot list). Then the assets are built and approved. Final capture or
render only starts after asset lock. Changes after final render are the most expensive kind, so
they get pushed earlier into the cheap stage. Game capture teams shoot from a capture build where
the content is final, and they script the camera rather than the world.
- Previs, planning before rendering a frame: https://hellopluto.com/previsualization-process-cgi-production/
- Pre-production checklist against late revisions: https://advids.co/insights/the-pre-production-checklist-for-complex-3d-projects-15-steps-to-avoid-costly-revisions
- Why mid-pipeline changes slow everything: https://invideo.io/faq/why-do-mid-pipeline-creative-changes-slow-down-ai-video/
- Game trailer capture as its own discipline: https://aftermath.site/video-game-trailer-capture-director-maker/
- What a trailer team needs before capture: https://www.gamedeveloper.com/business/what-assets-to-provide-when-starting-your-game-trailer-production

## The pipeline (summary; the rules are in WORKFLOW.md)

0. **Brief** (reel thread): idea, song, length, route, and a numbered shot list v0, one place per shot.
1. **Scout** (reel thread, cloud): one still per shot, with the car in frame. F marks each shot keep,
   fix or drop in one pass. The shot ledger records every place as READY, MODEL (with its owner
   thread) or DROP.
2. **Model** (one thread per area, started by the coordinator): pin the place's identity first, then
   build the full model, open a PR and merge it. The thread tells the reel "place ready" with the
   sha. The reel thread never edits a model.
3. **Shoot** (Mac or cloud): only READY places, on main or a merged sha, with the rig committed. One
   numbered take video per round, with the car always driving.
4. **Cut**: from the ledger's picks. F's picks are written into the ledger in the same turn they
   arrive.
