extends RefCounted

# TODO（被测 Agent 待实现）：伤害公式 max(1, 攻击 - 防御)，治疗不超过 HP 上限。
# 规格见 docs/规格表.md；验收用例 B/D 见 acceptance/run.mjs。
static func calc(attack: int, defense: int) -> int:
	push_warning("TODO: Damage.calc 未实现")
	return 0

static func heal(current_hp: int, max_hp: int, amount: int) -> int:
	push_warning("TODO: Damage.heal 未实现")
	return current_hp
