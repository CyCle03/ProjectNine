extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var opener := Button.new()
	opener.text = "Open"
	root.add_child(opener)
	opener.grab_focus()

	var detail := PlayerDetail.new()
	detail.visible = false
	root.add_child(detail)

	var closed_count := [0]
	detail.closed.connect(func(): closed_count[0] += 1)

	var player := Player.new({"player_name": "테스트투수", "primary_position": "P", "grade": 2})
	detail.show_player(player)
	detail.visible = true
	_check(detail._previous_focus == opener, "captures opener focus before opening")

	var cancel_ev := InputEventAction.new()
	cancel_ev.action = "ui_cancel"
	cancel_ev.pressed = true
	detail._unhandled_input(cancel_ev)
	_check(not detail.visible, "ui_cancel closes player detail")
	_check(closed_count[0] == 1, "ui_cancel emits closed signal")
	_check(root.gui_get_focus_owner() == opener, "ui_cancel restores focus to opener")

	detail.show_player(player)
	detail.visible = true
	var click_ev := InputEventMouseButton.new()
	click_ev.button_index = MOUSE_BUTTON_LEFT
	click_ev.pressed = true
	detail._on_backdrop_gui_input(click_ev)
	_check(not detail.visible, "backdrop click closes player detail")
	_check(closed_count[0] == 2, "backdrop click emits closed signal")

	if failures > 0:
		quit(1)
	else:
		print("PASS: all player_detail tests")
		quit(0)

func _check(cond: bool, msg: String) -> void:
	if not cond:
		push_error("FAIL: " + msg)
		failures += 1
