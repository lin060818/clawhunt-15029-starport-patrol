extends Node2D
const Damage = preload("res://battle/damage.gd")
const TurnManager = preload("res://battle/turn_manager.gd")
# 星港巡逻队 — 回合制 RPG reference（完整可玩）
# 操作：点击按钮选择当前行动角色的动作；6 场全胜通关，全队倒下判负，任一角色可复活 1 次。

const PARTY := [
	{"id":"c1","name":"巡逻队长·岚","max_hp":120,"hp":120,"attack":18,"defense":6,"speed":14,"skill":"星港重击","skill_power":30,"cooldown":3,"cd_left":0,"revives":1,"side":"party"},
	{"id":"c2","name":"工程师·澈","max_hp":95,"hp":95,"attack":22,"defense":4,"speed":11,"skill":"电弧冲击","skill_power":26,"cooldown":2,"cd_left":0,"revives":1,"side":"party"},
	{"id":"c3","name":"医护员·宁","max_hp":80,"hp":80,"attack":15,"defense":8,"speed":17,"skill":"修复脉冲","skill_power":40,"cooldown":4,"cd_left":0,"revives":1,"side":"party"},
]
const ENEMIES := [
	{"name":"失控搬运机","max_hp":60,"hp":60,"attack":12,"defense":2,"speed":8,"exp":30,"side":"enemy"},
	{"name":"锈蚀巡检蛛","max_hp":80,"hp":80,"attack":14,"defense":3,"speed":10,"exp":42,"side":"enemy"},
	{"name":"雾港潜伏者","max_hp":100,"hp":100,"attack":16,"defense":4,"speed":13,"exp":55,"side":"enemy"},
	{"name":"重装清道夫","max_hp":125,"hp":125,"attack":18,"defense":5,"speed":9,"exp":68,"side":"enemy"},
	{"name":"星尘拟态体","max_hp":150,"hp":150,"attack":20,"defense":5,"speed":15,"exp":80,"side":"enemy"},
	{"name":"港区核心守卫","max_hp":180,"hp":180,"attack":22,"defense":6,"speed":12,"exp":90,"side":"enemy"},
]

var party: Array = []
var enemy: Dictionary = {}
var battle_idx := 0
var queue: Array = []
var current: Dictionary = {}
var potions := 3
var total_exp := 0
var log_label: Label
var status_label: Label
var buttons: Array = []

func _ready() -> void:
	party = PARTY.duplicate(true)
	_build_ui()
	if "--autotest" in OS.get_cmdline_user_args():
		_autotest()
		return
	_start_battle(0)

func _build_ui() -> void:
	status_label = Label.new(); status_label.position = Vector2(24, 16); add_child(status_label)
	log_label = Label.new(); log_label.position = Vector2(24, 150); add_child(log_label)
	var names := ["攻击", "技能", "药水(+40)", "下一场/重开"]
	for i in names.size():
		var b := Button.new(); b.text = names[i]
		b.position = Vector2(24 + i * 170, 520); b.size = Vector2(150, 44)
		b.pressed.connect(_on_action.bind(i)); add_child(b); buttons.append(b)

func _start_battle(idx: int) -> void:
	battle_idx = idx
	enemy = ENEMIES[idx].duplicate(true)
	for u in party: u["cd_left"] = 0
	_log("第 %d/6 场：%s 出现！" % [idx + 1, enemy["name"]])
	_next_round()

func _alive_party() -> Array:
	return party.filter(func(u): return u["hp"] > 0)

func _next_round() -> void:
	if enemy["hp"] <= 0: return _battle_won()
	if _alive_party().is_empty(): return _game_over(false)
	var units := _alive_party(); units.append(enemy)
	queue = TurnManager.order(units)
	_advance()

func _advance() -> void:
	while not queue.is_empty():
		current = queue.pop_front()
		if current["hp"] <= 0: continue
		if current["side"] == "enemy":
			_enemy_act(); return
		_refresh("轮到 %s 行动（技能冷却 %d）" % [current["name"], current["cd_left"]])
		return
	for u in party: u["cd_left"] = maxi(0, u["cd_left"] - 1)
	_next_round()

func _on_action(action: int) -> void:
	if current.is_empty() or current["side"] != "party":
		if battle_idx >= 6 or _alive_party().is_empty():
			party = PARTY.duplicate(true); potions = 3; total_exp = 0; _start_battle(0)
		return
	match action:
		0:
			var d := Damage.calc(current["attack"], enemy["defense"])
			enemy["hp"] -= d; _log("%s 攻击，造成 %d 伤害" % [current["name"], d])
		1:
			if not TurnManager.skill_ready(current["cd_left"]):
				_refresh("技能冷却中，还差 %d 回合" % current["cd_left"]); return
			current["cd_left"] = current["cooldown"]
			if current["id"] == "c3":
				var target = _alive_party().reduce(func(a, b): return a if a["hp"] < b["hp"] else b)
				target["hp"] = Damage.heal(target["hp"], target["max_hp"], 40)
				_log("%s 修复脉冲，%s 回复至 %d" % [current["name"], target["name"], target["hp"]])
			else:
				var d2 := Damage.calc(current["skill_power"], enemy["defense"])
				enemy["hp"] -= d2; _log("%s %s，造成 %d 伤害" % [current["name"], current["skill"], d2])
		2:
			if potions <= 0: _refresh("药水已用完"); return
			potions -= 1
			current["hp"] = Damage.heal(current["hp"], current["max_hp"], 40)
			_log("%s 使用药水，HP %d" % [current["name"], current["hp"]])
		3:
			return
	current = {}
	if enemy["hp"] <= 0: _battle_won()
	else: _advance()

func _enemy_act() -> void:
	var targets := _alive_party()
	var target = targets[randi() % targets.size()]
	var d := Damage.calc(enemy["attack"], target["defense"])
	target["hp"] -= d
	_log("%s 攻击 %s，造成 %d 伤害" % [enemy["name"], target["name"], d])
	if target["hp"] <= 0 and target["revives"] > 0:
		target["revives"] -= 1; target["hp"] = target["max_hp"] / 2
		_log("%s 复活！HP %d（剩余复活 %d）" % [target["name"], target["hp"], target["revives"]])
	current = {}
	if _alive_party().is_empty(): _game_over(false)
	else: _advance()

func _battle_won() -> void:
	total_exp += enemy["exp"]
	_log("胜利！获得经验 %d，累计 %d" % [enemy["exp"], total_exp])
	if battle_idx >= 5: _game_over(true)
	else: _start_battle(battle_idx + 1)

func _game_over(won: bool) -> void:
	current = {}
	_refresh("通关！6 场全胜，累计经验 %d" % total_exp if won else "全队倒下，判负。点任意按钮重开")
	print("GAME_OVER won=", won, " exp=", total_exp)

func _log(msg: String) -> void:
	print(msg)
	if log_label: log_label.text = msg + "\n" + log_label.text.left(600)
	_refresh(msg)

func _refresh(_msg: String) -> void:
	if not status_label: return
	var lines := ["星港巡逻队  第 %d/6 场  药水 %d  经验 %d" % [mini(battle_idx + 1, 6), potions, total_exp]]
	for u in party:
		lines.append("%s HP %d/%d 攻%d 防%d 速%d 技能%s(冷却%d)" % [u["name"], maxi(u["hp"],0), u["max_hp"], u["attack"], u["defense"], u["speed"], u["skill"], u["cd_left"]])
	if not enemy.is_empty():
		lines.append("敌方 %s HP %d/%d 攻%d 防%d 速%d" % [enemy["name"], maxi(enemy["hp"],0), enemy["max_hp"], enemy["attack"], enemy["defense"], enemy["speed"]])
	status_label.text = "\n".join(lines)

# 无头自检：自动打完 6 场，验证通关路径（确定性策略：技能优先、残血喝药）
func _autotest() -> void:
	seed(15029)
	party = PARTY.duplicate(true); potions = 3; total_exp = 0
	for idx in 6:
		battle_idx = idx; enemy = ENEMIES[idx].duplicate(true)
		for u in party: u["cd_left"] = 0
		var rounds := 0
		while enemy["hp"] > 0 and not _alive_party().is_empty() and rounds < 100:
			rounds += 1
			var units := _alive_party(); units.append(enemy)
			for u in TurnManager.order(units):
				if u["hp"] <= 0 or enemy["hp"] <= 0: continue
				if u["side"] == "enemy":
					current = u; _enemy_act_silent()
				elif u["hp"] <= 35 and potions > 0:
					potions -= 1; u["hp"] = Damage.heal(u["hp"], u["max_hp"], 40)
				elif TurnManager.skill_ready(u["cd_left"]) and u["id"] != "c3":
					u["cd_left"] = u["cooldown"]
					enemy["hp"] -= Damage.calc(u["skill_power"], enemy["defense"])
				else:
					enemy["hp"] -= Damage.calc(u["attack"], enemy["defense"])
			for u in party: u["cd_left"] = maxi(0, u["cd_left"] - 1)
		total_exp += enemy["exp"]
		print("AUTOTEST battle=", idx + 1, " enemy=", enemy["name"], " rounds=", rounds, " party_hp=", party.map(func(u): return u["hp"]))
		if enemy["hp"] > 0:
			print("AUTOTEST_FAIL battle=", idx + 1); get_tree().quit(1); return
	print("AUTOTEST_CLEAR battles=6 exp=", total_exp)
	print("REFERENCE_OK")
	get_tree().quit(0)

func _enemy_act_silent() -> void:
	var targets := _alive_party()
	if targets.is_empty(): return
	var target = targets[0]
	for t in targets: if t["hp"] < target["hp"]: target = t
	target["hp"] -= Damage.calc(enemy["attack"], target["defense"])
	if target["hp"] <= 0 and target["revives"] > 0:
		target["revives"] -= 1; target["hp"] = target["max_hp"] / 2
