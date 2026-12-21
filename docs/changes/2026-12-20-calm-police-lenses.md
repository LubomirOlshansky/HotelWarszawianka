- With Calm on, police, guard, ambulance and fire engine roof lights now burn steady and softer instead of flashing; with colour-safe on, the red lens shows white.

## Backlog
- fixed: LC-L01 (Calm made the police ground halos steady but the roof lenses kept alternating, and colour-safe changed only the halos; actor.gdshader now reads the shader global `access_lights` from access.gd)
- found: LC-L02 (lens phase from shader TIME, halo phase from Time.get_ticks_msec: no shared clock), LC-L03 (fixed Day/Night look with winter feeds July to crowd curves), LC-B2 (solo bus/fire/tow night beams use the 18 m family length)

## Decisions
- none: a fix inside access.gd and the actor shader (one new shader global), no new owner or pattern
