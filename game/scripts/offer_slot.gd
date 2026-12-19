extends RefCounted
## The one offer slot's rules (F 2026-12-10, "all these mechanics need to be reduced to something like
## one"; plan https://claude.ai/artifact/AkSKWVzdRwVfrn5dvFC6Jw, PR 1). Every activity is a job, and its
## call or offer is one offer in one slot: at most one offer is up at a time, none comes during a run
## (the director's `may_start`), and when several are due the kinds go in one order. An offer nobody
## answered (it rang out) goes to the phone's inbox for INBOX_LIFE s, where the player can still take it.
##
## Pure (no nodes): the director (activities.gd) asks it, check_activity.gd tests it.
##
## The kinds, in the order they go when several calls are due at once:
## - STORY: a call that invites to a story chapter (`invite_id`), or calls one back ("Dokończymy?");
## - FRIEND: any other friend's call (a tour, the rave, the marina, Bartek's tow...);
## - RESCUE: the rescue line (`pill_call`);
## - REQUEST: a side job's request (`is_job`, or a request card that leaves the player free:
##   `offer_busy` off: Łuber, the trend jobs);
## - RIVAL: a rival who wants to race (an activity says so with its own `offer_kind`).

const Pacer := preload("res://scripts/pacer.gd")
const StoryArc := preload("res://scripts/story_arc.gd")

enum Kind { STORY, FRIEND, RESCUE, REQUEST, RIVAL }

## Seconds a missed offer stays in the phone's inbox (real seconds: the game clock runs 30x).
static var INBOX_LIFE: float = Pacer.num("offers", "inbox_life")
## The most offers the inbox keeps; the oldest goes first.
static var INBOX_MAX: int = int(Pacer.num("offers", "inbox_max"))


## The kind of an activity's offer (activity.gd `offer_kind` asks this unless it has its own).
static func kind_of(a: Object) -> Kind:
	if a.get("pill_call"):
		return Kind.RESCUE
	if a.has_method("invite_id") and (str(a.invite_id()) != "" or (a.has_method("cut_short") and bool(a.cut_short()))):
		return Kind.STORY
	if a.get("is_job") or not a.get("offer_busy"):
		return Kind.REQUEST
	return Kind.FRIEND


## `a` goes before `b` when both are due: the lower kind first.
static func before(a: Kind, b: Kind) -> bool:
	return int(a) < int(b)


## The inbox after `entry` came in at `now`: one entry per activity and invitation, stale ones
## gone, at most INBOX_MAX, newest last. One caller can miss for more than one invitation.
## A restored call already has an age.
static func inbox_add(box: Array, entry: Dictionary, now: float, age := 0.0) -> Array:
	var id := str(entry.get("story", ""))
	var live := inbox_live(box, now)
	var out := live.filter(func(e: Dictionary) -> bool: return e.get("story") != id) if StoryArc.number(id) > 0 \
			else inbox_drop(live, str(entry.get("tag", "")), id)
	var e2 := entry.duplicate()
	e2["at"] = now - age
	out.append(e2)
	if age > 0.0:
		out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["at"]) < float(b["at"]))
	while out.size() > INBOX_MAX:
		out.remove_at(0)
	return out


## The entries still fresh at `now` (younger than INBOX_LIFE).
static func inbox_live(box: Array, now: float) -> Array:
	var out: Array = []
	for e: Dictionary in box:
		if now - float(e.get("at", -INF)) < INBOX_LIFE:
			out.append(e)
	return out


## Drop the matching call. One activity can offer several chapters or a plain job.
static func inbox_drop(box: Array, tag: String, story: String) -> Array:
	var out: Array = []
	for e: Dictionary in box:
		if str(e.get("tag", "")) != tag or str(e.get("story", "")) != story:
			out.append(e)
	return out
