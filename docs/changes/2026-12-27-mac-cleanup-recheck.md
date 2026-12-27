## Backlog
- fixed: the Mac's daily clean-up judged files only once at its start, followed a clean-up folder that was a link, and could miss an edit git was told to ignore; every item is judged again right before it goes

## Evidence
`python3 -I tools/mac_cleanup.py --selftest` (verify step `safedelete`): a file opened, rebuilt or swapped after the list, a linked folder and hidden edits all stay.
