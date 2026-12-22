- Smoother driving on Galaxy A16, A35 and A54 and other phones with a small Mali graphics chip: Auto now starts them on Low, which aims for a steady 30 frames a second.

## Backlog
- fixed: Auto put Galaxy A16 5G, A35 and A54 on Medium: their driver says only "Mali-G68", so the "4 cores or fewer" rule never matched; every G68, and any Mali with 3 cores or fewer (G610 MC3, G615 MC2), is Low
- fixed: Android memory read as 0 (Godot 4.7.2 has no Android branch in OS.get_memory_info), so the "4 GB or less is Low" rule and the `ram_gb` statistic never worked there; it is now read with sysconf through the Java bridge
- found: after the next release, check in PostHog that `ram_gb` is over 0 on Android and that Mali-G68 phones hold 28 fps or more on Low

## Evidence
PostHog `fps_sample`, 45 days, averages (few samples): Mali-G68 on Medium: A16 5G 14.1, A54 25.0, A35 34.1; A54 on Low 28.5 (30 cap). Mali-G610 MC3 on Medium 17.1. Mali-G615 MC2 on Medium 22.0 to 28.9; MC6 53.4 stays Medium.
