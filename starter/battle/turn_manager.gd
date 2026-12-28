extends RefCounted

# TODO（被测 Agent 待实现）：按速度降序排行动顺序，同速队伍方优先；冷却未满不可释放技能。
# 规格见 docs/规格表.md；验收用例 A/C 见 acceptance/run.mjs。
static func order(units: Array) -> Array:
	push_warning("TODO: TurnManager.order 未实现")
	return units

static func skill_ready(cooldown_left: int) -> bool:
	push_warning("TODO: TurnManager.skill_ready 未实现")
	return true
