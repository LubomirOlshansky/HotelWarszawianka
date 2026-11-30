- The Arka entrance cut by Stadion Narodowy keeps its stone parapet tops whichever way you drive into Praga.

## Backlog
- fixed: check_sector_order FAIL on main (nightly run 46441287185): sectors 0_-3, 0_-2 and 3_-2 built differently by build order. Two landmark helpers carried state from one site to the next: `_sunk_done` (the stadium's Arka cut lost its coping tops after another sector's build) and `_bbc_lvl` (Pawilon Tańca's murals moved a few millimetres). Both now start afresh with every site.
