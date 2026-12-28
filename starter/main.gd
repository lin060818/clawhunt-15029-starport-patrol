extends Node2D
# 星港巡逻队 — starter 起始工程（能启动，待实现模块已标注）
# 待实现：battle/turn_manager.gd（行动顺序/冷却判定）、battle/damage.gd（伤害/治疗公式）
# 规格见 docs/规格表.md，验收见 acceptance/run.mjs 与 acceptance/rubric.md。

var label: Label

func _ready() -> void:
	label = Label.new()
	label.position = Vector2(24, 24)
	label.text = "星港巡逻队 starter\n工程已启动。待实现：battle/turn_manager.gd、battle/damage.gd\n补齐后参考 reference/ 的战斗流程接线。"
	add_child(label)
	print("STARTER_STARTED")
	print("TODO modules: battle/turn_manager.gd, battle/damage.gd")
	if "--autotest" in OS.get_cmdline_user_args():
		print("STARTER_OK")
		get_tree().quit(0)
