extends CanvasLayer
class_name HudOverlay

var player: PlayerController
var _title_lbl: Label
var _hp_bar: ProgressBar
var _tel_lbl: Label
var _suit_lbl: Label
var _help_lbl: Label

func _ready() -> void:
	var panel := VBoxContainer.new()
	panel.position = Vector2(32.0, 26.0)
	add_child(panel)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 22)
	panel.add_child(_title_lbl)

	_suit_lbl = Label.new()
	_suit_lbl.add_theme_font_size_override("font_size", 15)
	panel.add_child(_suit_lbl)

	var bot := VBoxContainer.new()
	bot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 28)
	add_child(bot)

	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(240.0, 14.0)
	_hp_bar.max_value = 100.0
	_hp_bar.show_percentage = false
	bot.add_child(_hp_bar)

	_tel_lbl = Label.new()
	_tel_lbl.add_theme_font_size_override("font_size", 18)
	bot.add_child(_tel_lbl)

	_help_lbl = Label.new()
	_help_lbl.text = "[WASD] Move  [Shift] Sprint/Boost  [Space] Jump/Climb  [F] Flight  [Y] Suit Exit/Recall  [LMB/RMB] Repulsor/Beam  [Q] Shockwave  [J] Punch  [N] Sun  [F4] SDFGI  [Esc] Cursor"
	_help_lbl.add_theme_font_size_override("font_size", 13)
	bot.add_child(_help_lbl)

	var credit := Label.new()
	credit.text = "AEGIS Native (Vulkan)  •  Based on AEGIS by Mnilax (github.com/Mnilax/aegis)"
	credit.add_theme_font_size_override("font_size", 12)
	credit.modulate = Color(0.75, 0.85, 0.95, 0.72)
	bot.add_child(credit)

func _process(_dt: float) -> void:
	if not player:
		return
	var human := player.is_human_mode()
	_title_lbl.text = ("TONY STARK  //  " if human else "MK-II TITAN  //  ") + player.get_stance_label()
	_title_lbl.modulate = Color(0.45, 0.95, 1.0) if human else Color(1.0, 0.80, 0.36)
	_hp_bar.value = player.health
	var kmh := roundi(player.velocity.length() * 3.6)
	var alt := maxi(0, roundi(player.global_position.y))
	_tel_lbl.text = "%s %d   |   %d KM/H   |   ALT %d M" % ["HEALTH" if human else "ARMOR", ceili(player.health), kmh, alt]
	if player.suit_phase == PlayerController.SuitPhase.OUT or player.suit_phase == PlayerController.SuitPhase.RECALLING:
		_suit_lbl.text = "SUIT DISTANCE: %.1f M   [Y] RECALL" % player.get_suit_range_m()
	else:
		_suit_lbl.text = ""
