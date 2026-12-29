## Backlog
- fixed: the models workflow was red on main from 27 Dec: the model packs passed the 220 MB ceiling (297.8 MB, 2473 models after the house batches); raised to 400 MB
- found: tools/ci_health.py can't record an owner for a red workflow, only for a red nightly step
- found: models.aroundwarsaw.app is not updated by CI, the Cloudflare secrets are missing
