## Backlog

- fixed: F03 in the opt-in fence trial. Unprotected kerbs up to 25 cm have no blocking faces or sweep segments. Eligible taller low rims yield. Hazard barriers stay hard.
- fixed: The trial reads tier and collision response from the baked fence record. Prebuilt city checks require the requested rule version.
- fixed: The sector split stamp covers the terrain bounds and map-shape helper it reads.

## Decisions

- none: the fence rule version in city.stamp follows the existing walls-look stamp check (check_map_data look_mismatch), and the tier contract stays opt-in; its record is written with the default switch (fence plan PR9), when it becomes global. Damage memory keeps ADR-0048's damage id.
