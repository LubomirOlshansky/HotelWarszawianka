## Backlog
- fixed: after a new push to a pull request, the old CI run's `gate` waited for a runner and held the new run back (#1887 lost an hour); the gate now ends with its cancelled run, and `ci_tier.py --selftest` keeps it so

## Decisions
- ADR-0012
