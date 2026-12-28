extends RefCounted

# 行动顺序：速度高者先行动；同速时队伍方优先。
static func order(units: Array) -> Array:
	var sorted := units.duplicate()
	sorted.sort_custom(func(a, b):
		if a["speed"] != b["speed"]:
			return a["speed"] > b["speed"]
		return a["side"] == "party" and b["side"] != "party")
	return sorted

static func skill_ready(cooldown_left: int) -> bool:
	return cooldown_left <= 0
