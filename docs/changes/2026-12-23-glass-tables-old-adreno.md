## Backlog
- found: the tower glass tables (#1804) were still in the old Adrenos' building shader; suspected cause of the Nothing Phone 1's 3 fps, to be confirmed on the phone

## Evidence
`check_shader_budget` fails on the old code with "const table GLASS_MODULE[64] is over 16 rows" (and six more).
