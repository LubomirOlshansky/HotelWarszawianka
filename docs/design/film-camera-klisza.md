# KLISZA: the film camera mini-game (parked plan)

F asked on 2026-12-11 for a film-camera mini-game, then parked it in the backlog the same day.
The full final plan, which Codex Sol critiqued twice and passed with a GO, is the Claude Doc
https://claude.ai/artifact/Adb2gWvyvgbXDft2QMgk9M . The drafts and both critiques are in the
project files under `klisza/`. Nothing is built yet. This page is the short version, so a later
thread can start from it.

## The loop (v1)
1. At a FOTO kiosk, buy the ZENEK camera (25 zł) and choose the film for the free first roll.
   The FOTO kiosks are three of the existing PRASA newspaper kiosks: `foto_muzeum` (first_scene.gd,
   Marszałkowska by the museum) and two `street_details.json` rows with a legal kerbside stop.
2. Shoot 36 frames blind (no previews, the counter only) with Fotka's orbit camera, the car parked.
   Exposure is AUTO / -1 / +1 EV on top of the film's ISO against the scene's light. POZIOM or PION
   (a 2:3 frame inside the landscape view; nothing rotates).
3. Hand the roll in at any FOTO kiosk. The prints are ready after 120 s of saved, unpaused play. The
   first roll is ready at once, and EKSPRES costs more. Pick up at any FOTO kiosk.
4. The reveal: an envelope, then Kadr spots and the brief pay out.
5. The notebook gets a FILMY tab. Share a photo or a 4:5 print through godot-share v6.0 (MIT).

Stocks v1: PORTRET 400 (Portra), KINOSTAL 800T (CineStill, halation), FOTONPAN 400 (HP5 black and
white). The film look is an offline pass at developing (`film_develop.gdshader`), never per frame.

## Order of work
- v1, 4 PRs, about 8-10 agent-days:
  1. Platform gate: `photo_rig.gd` taken out of fotka.gd; SubViewport capture capped at 1440 px
     before get_image; iPhone 11 bench (hitch at most 50 ms, first print within 1.5 s, roll within
     15 s); signed share and Save Image.
  2. Buy, shoot and keep, with crash-safe staging in the wallet's `film` section (200 MB cap).
  3. Lab and reveal.
  4. Gallery, share and the brief.
- v1.1, about 5-7 days: the phone-turn camera roll (`screen_up` in post.gdshader), manual dials
  with tilt-shift, 3 more stocks, point-and-shoot and disposable cameras, story card, contact sheet.
