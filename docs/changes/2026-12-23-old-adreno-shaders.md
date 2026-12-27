## Backlog
- fixed: main after #1904 and #1966 drew no ground, roads or buildings on the Nothing Phone 1 (Adreno 642L, "Failed to link shaders", VkResult -13); old Adrenos now draw frozen copies of both shaders as of 7c27f613
- found: old Adrenos don't get later ground and building shader work until their driver links it (test it with the shader probe on that phone, then drop shaders/old_adreno)
