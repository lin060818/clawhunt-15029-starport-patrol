extends RefCounted

# 伤害公式：max(1, 攻击 - 防御)；技能用 power 代替攻击。
static func calc(attack: int, defense: int) -> int:
	return maxi(1, attack - defense)

static func heal(current_hp: int, max_hp: int, amount: int) -> int:
	return mini(max_hp, current_hp + amount)
