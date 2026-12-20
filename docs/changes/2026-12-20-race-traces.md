## Backlog

- fixed: A05, an initially unreachable rival kept route progress unset
- fixed: A06, the real-car bench checked the Trzy mosty player finish late and gave ties to Seba

## Decisions
- none (applies ADR-0039 one chase stack)

## Evidence

- The race bench now records why rivals get stuck (race_trace.gd; off in play, on only in the real-car bench).
- A06, Trzy mosty final, pro cohort, 3 draws per catch mode (player s before -> after, rival s): ON 434.82->434.67 / 421.15, 428.02->427.97 / 413.98, 446.42->446.37 / 419.77; OFF 457.02->456.98 / 464.37->465.53, 460.82->460.63 / 463.72, 466.42->466.23 / 456.10. The player's time moves 0.03-0.18 s earlier (checked every frame); no winner changes.
