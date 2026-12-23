## Backlog
- fixed: `check_delivery` held a scored order pick under 25 ms on the clock, so a busy CI machine could fail pull requests that never touched it; it now compares the pick with plainer work timed beside it in the same run
