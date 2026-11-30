## Backlog
- fixed: TD-42, no ratchet on a prebuilt sector's weight (architecture audit C3, plan PR-E): the prebuilt bake writes each sector's nodes, own pieces and bytes to map/sectors/weights.json, and verify step `sectorweight` (CI group smoke) fails a sector more than 10 % heavier than tools/sector_weight.json
- found: a change that makes sectors heavier on purpose records them again (`python3 -I tools/check_sector_weight.py --record` after the bake) and shows its bench before/after in the same PR
