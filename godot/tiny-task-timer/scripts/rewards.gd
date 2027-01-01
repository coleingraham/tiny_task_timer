extends RefCounted
class_name Rewards
## XP, levels, badges and room decorations. All the tuning numbers are here.

const XP_PER_MINUTE := 10
## Stops a timer left running from being worth a fortune.
const MAX_XP_MINUTES := 60
const XP_COMPLETE := 20
const XP_BEST := 30
const XP_GOLD := 10

const TITLES := ["Newcomer", "Helper", "Explorer", "Go-getter", "Adventurer",
	"Trailblazer", "Hero", "Champion", "Legend", "Grand Master"]

const BADGES := [
	{"id": "first", "name": "First steps", "text": "Finish your first run", "stat": "runs", "goal": 1, "icon": "flag"},
	{"id": "runs10", "name": "Getting good", "text": "Finish 10 runs", "stat": "runs", "goal": 10, "icon": "flag"},
	{"id": "runs50", "name": "Unstoppable", "text": "Finish 50 runs", "stat": "runs", "goal": 50, "icon": "flag"},
	{"id": "best1", "name": "Record breaker", "text": "Beat a best run", "stat": "bests", "goal": 1, "icon": "trophy"},
	{"id": "best10", "name": "Record smasher", "text": "Beat 10 best runs", "stat": "bests", "goal": 10, "icon": "trophy"},
	{"id": "gold10", "name": "Gold collector", "text": "Earn 10 gold parts", "stat": "golds", "goal": 10, "icon": "star"},
	{"id": "streak3", "name": "On a roll", "text": "3 day streak", "stat": "streak", "goal": 3, "icon": "flame"},
	{"id": "streak5", "name": "Full week", "text": "5 day streak", "stat": "streak", "goal": 5, "icon": "flame"},
	{"id": "streak10", "name": "On fire", "text": "10 day streak", "stat": "streak", "goal": 10, "icon": "flame"},
	{"id": "hours5", "name": "Deep focus", "text": "5 hours of focus", "stat": "hours", "goal": 5, "icon": "clock"},
	{"id": "hours25", "name": "Time lord", "text": "25 hours of focus", "stat": "hours", "goal": 25, "icon": "clock"},
	{"id": "quests3", "name": "All-rounder", "text": "Play 3 different quests", "stat": "quests", "goal": 3, "icon": "medal"},
]

## Unlocked by level and drawn in the house. "tiles" are [sheet, column, row, map x, map y]
## in 16px cells; sheet is "rpg" or "indoor".
const DECORATIONS := [
	{"level": 2, "name": "Flower garden", "tiles": [["rpg", 29, 9, 11, 3], ["rpg", 30, 9, 12, 4], ["rpg", 31, 9, 11, 5], ["rpg", 30, 9, 11, 9], ["rpg", 29, 9, 12, 10]]},
	{"level": 3, "name": "Cozy rug", "tiles": [
		["rpg", 47, 28, 4, 5], ["rpg", 48, 28, 5, 5], ["rpg", 49, 28, 6, 5],
		["rpg", 47, 30, 4, 6], ["rpg", 48, 30, 5, 6], ["rpg", 49, 30, 6, 6]]},
	{"level": 4, "name": "Toy chest", "tiles": [["rpg", 37, 9, 7, 8]]},
	{"level": 5, "name": "Penguin pal", "tiles": [["rpg", 52, 17, 6, 4]]},
	{"level": 6, "name": "Camping tent", "tiles": [
		["rpg", 46, 10, 11, 6], ["rpg", 47, 10, 12, 6], ["rpg", 46, 11, 11, 7], ["rpg", 47, 11, 12, 7]]},
	{"level": 7, "name": "Fireplace", "tiles": [["rpg", 55, 8, 7, 3]]},
	{"level": 8, "name": "Dino plush", "tiles": [["rpg", 44, 24, 2, 5]]},
	{"level": 9, "name": "Treasure pile", "tiles": [["rpg", 43, 11, 8, 8]]},
	{"level": 10, "name": "Golden throne", "tiles": [["rpg", 43, 10, 9, 8]]},
]


static func focus_xp(seconds: int) -> int:
	return roundi(minf(seconds / 60.0, MAX_XP_MINUTES) * XP_PER_MINUTE)


## Total XP needed to reach a level: 0, 100, 300, 600, 1000...
static func xp_for_level(level: int) -> int:
	return 50 * level * (level - 1)


static func level_for_xp(xp: int) -> int:
	var level := 1
	while xp >= xp_for_level(level + 1):
		level += 1
	return level


static func title_for_level(level: int) -> String:
	return TITLES[mini(level, TITLES.size()) - 1]


static func decorations_at(level: int) -> Array:
	return DECORATIONS.filter(func(d: Dictionary) -> bool: return d.level <= level)


static func next_decoration(level: int) -> Dictionary:
	for item: Dictionary in DECORATIONS:
		if item.level > level:
			return item
	return {}


static func badge_progress(user: User, today: int) -> Dictionary:
	var out := Stats.totals(user)
	out["streak"] = Stats.streak(user, today)
	out["hours"] = out.focus / 3600.0
	out["quests"] = user.task_list.filter(
		func(t: TaskData) -> bool: return not t.sessions.is_empty()).size()
	return out


## Adds the run to the player's history, pays out rewards, and says what happened.
static func finish_session(user: User, task: TaskData, session: SessionRecord) -> Dictionary:
	var previous_best := Stats.best_session(task)
	var focus := session.focus_seconds()
	var golds: Array[String] = []
	for uid: String in session.done:
		var best := Stats.best_split(task, uid)
		if best > 0 and session.splits[uid] >= Stats.MIN_RECORD_SECONDS and Stats.is_better(task, session.splits[uid], best):
			golds.append(uid)

	var counts := Stats.same_race(task, session) or task.goal_mode == TaskData.GoalMode.PRACTICE
	var beat_best := counts and focus > 0 and previous_best != null \
		and Stats.is_better(task, focus, previous_best.focus_seconds())
	session.was_best = beat_best
	session.golds = golds.size()

	# Bonuses can't be worth more than one XP per second worked, so tapping
	# "done" over and over earns nothing.
	var bonus := 0
	if session.is_complete():
		bonus += XP_COMPLETE
	if beat_best:
		bonus += XP_BEST
	bonus += XP_GOLD * golds.size()
	session.xp = focus_xp(focus) + mini(bonus, focus)

	var xp_before := user.xp
	user.xp += session.xp
	task.sessions.append(session)

	return {
		"task": task, "session": session, "previous_best": previous_best,
		"beat_best": beat_best, "golds": golds, "stars": _stars(task, session, previous_best),
		"xp_before": xp_before, "xp_after": user.xp,
		"level_before": level_for_xp(xp_before), "level_after": level_for_xp(user.xp),
		"new_badges": award_badges(user),
	}


static func award_badges(user: User) -> Array:
	var progress := badge_progress(user, Utils.today())
	var earned := []
	for badge: Dictionary in BADGES:
		if badge.id not in user.badges and progress[badge.stat] >= badge.goal:
			user.badges[badge.id] = int(Utils.now())
			earned.append(badge)
	return earned


## 1 for showing up, 2 for finishing every part, 3 for landing within 10% of the best.
static func _stars(task: TaskData, session: SessionRecord, best: SessionRecord) -> int:
	if not session.is_complete():
		return 1
	if not best:
		return 3
	var target := best.focus_seconds()
	var close := session.focus_seconds() <= target * 1.1 \
		if task.goal_mode == TaskData.GoalMode.RACE else session.focus_seconds() >= target * 0.9
	return 3 if close else 2
