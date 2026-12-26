## Backlog
- fixed: `tools/safe_rm.py` let another project in the Mac's Developer folder be named as the allowed root and emptied child by child
- found: the delete hook (`tools/hooks/guard_delete.py`) lets a plainly written `rm -rf` of another project in the Developer folder through; only `safe_rm.py` refuses it

## Decisions
- ADR-0014

## Evidence
`python3 -I tools/check_safe_delete.py` (verify step `safedelete`): the 26 December case and the everyday clears, on a throwaway tree.
