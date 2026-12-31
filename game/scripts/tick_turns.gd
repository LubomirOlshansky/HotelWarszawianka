extends RefCounted
## Space out periodic work on the main thread. Each caller keeps its own elapsed time.

const MAX_LATE := 0.085

static var _frame := -1
static var _owners: Dictionary[int, bool] = {}


## The first caller gets the frame. A tick already granted, or overdue, can also run.
static func mine(who: Object, late: float) -> bool:
	var frame := Engine.get_process_frames()
	if _frame != frame:
		_frame = frame
		_owners.clear()
	var id := who.get_instance_id()
	if not _owners.is_empty() and not _owners.has(id) and late <= MAX_LATE:
		return false
	_owners[id] = true
	return true
