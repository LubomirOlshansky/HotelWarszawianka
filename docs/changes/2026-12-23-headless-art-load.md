## Backlog

- fixed: `offerpairs-runs` failed now and then on pull requests that did not cause it (#1912 "Initializing already initialized RID", #1881 a leaked DummyMesh). `threaded_art.gd` loaded the padel and chair race art on a worker thread in headless runs, where the renderer gives out mesh RIDs without a lock (decision 0005); headless it now loads on the main thread, one file a frame. The game with a screen still loads on the worker.
- guard: `check_stream_race.gd` loads the same art while the main thread makes and frees meshes

## Decisions

- ADR-0005 applies
