extends SceneTree

var step := 1.0 / Engine.physics_ticks_per_second
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failed = true


func _space() -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_SPACE
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _run() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	var game := scene.instantiate() as Control
	root.add_child(game)
	game.set_physics_process(false)
	var ball: ColorRect = game.get_node("Court/Ball")
	var left: ColorRect = game.get_node("Court/Left")
	var right: ColorRect = game.get_node("Court/Right")
	var court: Control = game.get_node("Court")
	var center := ball.position

	Input.action_press("left_up")
	Input.action_press("right_down")
	for i in Engine.physics_ticks_per_second:
		game._physics_process(step)
	Input.action_release("left_up")
	Input.action_release("right_down")
	_check(left.position.y == 0 and right.get_rect().end.y == court.size.y, "Paddle limits")
	_check(ball.position == center, "Wait for serve")

	_space()
	game._physics_process(step)
	_check(ball.position != center, "Serve")
	_space()
	var paused := ball.position
	game._physics_process(step)
	_check(ball.position == paused, "Pause")
	_space()

	ball.position = Vector2(left.get_rect().end.x + 2, left.size.y / 2 - ball.size.y / 2)
	game.velocity = Vector2.LEFT * game.MAX_SPEED
	game._physics_process(step)
	_check(game.velocity.x > 0 and is_zero_approx(game.velocity.y), "Center return at max speed")
	ball.position = Vector2(right.position.x - ball.size.x - 2, right.position.y)
	game._physics_process(step)
	_check(game.velocity.x < 0 and game.velocity.y < 0, "Angled return")
	ball.position.y = 1
	game._physics_process(step)
	_check(game.velocity.y > 0 and ball.position.y >= 0, "Wall bounce")

	ball.position = Vector2(left.get_rect().end.x + 2, left.size.y / 2 - ball.size.y / 2)
	game.velocity = Vector2.LEFT * game.SERVE_SPEED
	Input.action_press("left_down")
	game._physics_process(step)
	Input.action_release("left_down")
	_check(game.velocity.y > 0 and game.velocity.length() > game.SERVE_SPEED + 36, "Moving hit")

	ball.position.x = -ball.size.x
	game.velocity = Vector2.LEFT * game.SERVE_SPEED
	game._physics_process(step)
	game._physics_process(step)
	_check(game.score == Vector2i(0, 1) and ball.position == center, "One point on a miss")
	for point in game.WIN_SCORE:
		_space()
		ball.position.x = court.size.x
		game.velocity = Vector2.RIGHT * game.SERVE_SPEED
		game._physics_process(step)
	_check(game.score == Vector2i(game.WIN_SCORE, 1) and game.get_node("Winner").visible, "Win")
	_space()
	_check(game.score == Vector2i.ZERO and ball.visible and game.velocity.x != 0, "Rematch")
	if not failed:
		print("Epic Pong smoke checks passed.")
	quit(int(failed))
