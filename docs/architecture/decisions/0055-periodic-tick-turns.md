# ADR-0055: Deferrable periodic work takes turns by process frame

- Status: accepted
- Date: 2026-12-31
- PRs: pending
- Area: performance
- Owner: game/scripts/tick_turns.gd
- Guards: check_crowds (verify step `crowds`)

## Context

Periodic timers that start together can keep putting their work in the same frame throughout a drive.

## Decision

A deferrable timer calls `TickTurns.mine(self, lateness)` when due. It resets when it runs and
passes the elapsed time to its work. The first caller and any caller past the lateness limit
can run. Each caller that already ran can run again in the same frame for manual stepping.

## Consequences

Deferrable timers can spread out after a collision. Overdue work can still coincide on a slow
frame. A timer whose steps are counted (police, first10) carries its remainder, so a late step never
loses one. Samples that decide a speed or a finish (street records, buses) stay on their own clocks.

## Revisit when

The number or frequency of deferrable timers means they regularly hit the lateness limit.

## History

- 2026-12-31: written.
