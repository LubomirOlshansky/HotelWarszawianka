- Fixed four things build 20 testers ran into: a finished padel match no longer offers itself again at the gate, the first kebab no longer leaves Kebabulo's call stuck when you say "not now" at another stand, the game shows its real build number, and Kemal's counter, the Palm tasting and the padel court now have their own quiet sound instead of the engine, rotor and radio.

## Backlog
- fixed (B20-37): Kuba re-invited you to padel 0.25 s after the chapter ended (car still at the DESKA gate); a questline's greeting now re-arms when its run starts or ends.
- fixed (B20-37, A-02): quitting the court, a late DESKA arrival, a declined order and other failed runs were logged as `how=done` (and a declined kebab counted as the first job); `Activity.finish(how)`.
- fixed (new, both bug hunts): a NOT NOW at any stand or station other than the guided one left the first win waiting forever, so Kebabulo never called; first10 reads `Jobs.first_on()`. HELI and the phone now open on the first paid job after a skipped first win.
- fixed (B20-10): Settings shows "v0.1 (N)" and feedback sends the full build name plus quality, fps and GPU; `release.sh` writes the iOS build stamp (iPhones reported "dev").
- fixed (A1b): re-tapping the lit option of any settings row re-applied the whole quality setup and logged again; it now does nothing.
- fixed (A2): Xclipse 9xx (S22 family) starts at Medium, not High.
- fixed (A1): a manual Low keeps the governor's traffic and people cuts and never shows the "heavy" toast; `fps_sample` carries cpu_ms, governor state and tris, and `quality_tier` follows level changes.
- fixed (B20-34): stand scenes and the padel court fade radio, engine, rotor, traffic and city beds (Sfx.scene_hold, new Scene bus); the money ting is quiet during a stand scene.
- perf: `Sfx.apply_buses()` runs each mix frame over the six buses (`BUSES`) but only calls `AudioServer.set_bus_volume_db` when a level changed (an `is_equal_approx` compare per bus), so a steady frame costs six reads and compares, no writes.
- found: site Worker (site/forms.js) drops the new feedback keys; they also ride in `device` until the site lane adds them. privacy page needs a site_build regenerate.
- phone check: 21zzstep0a

## Roadmap
- v1.0 checklist: "Beta feedback build 20 fixes" (adds; step 0 of /mnt/project-files/build20-feedback/PLAN.md v3)

## Decisions
- ADR-0034 (new), ADR-0004 (History: Xclipse 9xx, manual Low), ADR-0027 (History: guided order only)
