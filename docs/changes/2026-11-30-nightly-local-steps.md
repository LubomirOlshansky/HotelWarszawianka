## Backlog
- fixed: TD-43's first half: 23 of the 24 `local` steps (autopilot runs, soaks, sector order; `streaming` stays on the Mac) run every night on Linux (`.github/workflows/nightly.yml`, 01:30 UTC) with one summary page, the artifact `nightly-summary`; the Mac-only rest is named at its end (`tools/ci_tier.py` MAC_ONLY)
- found: making `gate` a required check on main is still F's repository setting (TD-43's second half)
