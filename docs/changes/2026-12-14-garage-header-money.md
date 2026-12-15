- On the first garage visit the money in the corner already counts the reward for finding Mirek's garage.

## Backlog
- fixed: PT-91 (Autopilot hunt), the garage header said 0 zł on the first visit while the wallet had 50 zł: the First Steps reward pays on `garage.opened`, after the card drew; the card now redraws on `wallet.changed` while open (check_garage pays on open and expects the new total)
