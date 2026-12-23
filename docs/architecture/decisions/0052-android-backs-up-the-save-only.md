# ADR-0052: Android backs up the save and the settings, by an include list

- Status: proposed (lands with #1859)
- Date: 2026-12-22
- PRs: #1859
- Area: platform
- Owner: game/addons/nw_android_export/plugin.gd (`KEPT`), game/scripts/wallet.gd, game/scripts/settings.gd
- Guards: check_save (`_android_backup`: the listed files are the game's own names; settings from another phone), tools/export_android.sh (refuses an AAB whose merged manifest lacks the backup or either rule file)

## Context
`user_data_backup/allow` was off, so a new Android phone or a reinstall lost the career; about 80 % of the
players are on Android. Android's Auto Backup keeps up to 25 MB per app in the player's own Google account and
restores it before the first launch. Without rules it would take all of `user://`: the statistics' random
ID (two phones would then count as one player), its queue, photos, and the shader cache.

## Decision
- The backup is on, with an **include** list: `save.cfg`, `save.prev.cfg`, `settings.cfg`. Android 11 and
  older read `nw_backup_rules.xml`, Android 12 and newer `nw_data_extraction_rules.xml` (cloud and phone to phone).
- A new kept file is a new key in the save or the settings (docs/architecture/extending.md), so it is
  backed up by itself. A file that identifies the install or belongs to one phone never joins the list.
- `settings.cfg` names the phone it was kept on. On another phone the quality choice, the full image, Auto's steps and
  the loading bar's times start again.

## Consequences
- The developer never receives the save: the Play "Data safety" answers do not change; the privacy page names the backup.
- A restored save may point to photos that are not there; the notebook already draws no photo then.
- A backup from a newer build opened by an older one is read and never overwritten (`wallet.newer`).

## Revisit when
The game gets accounts or a cloud save, or a kept file would pass the 25 MB limit.

## History
- 2026-12-22: written.
