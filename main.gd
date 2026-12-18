extends Control

enum State { READY, PLAYING, PAUSED, FINISHED }

const WIN_SCORE := 7
const PADDLE_SPEED := 580.0
const SERVE_SPEED := 510.0
const MAX_SPEED := 1200.0
const MAX_ANGLE := PI / 3.0

var state := State.READY
var score := Vector2i.ZERO
var velocity := Vector2.ZERO
var serve_direction := 1

@onready var court: Control = $Court
@onready var left: ColorRect = $Court/Left
@onready var right: ColorRect = $Court/Right
@onready var ball: ColorRect = $Court/Ball
@onready var prompt: Label = $Prompt


func _ready() -> void:
	$Goal.text = "FIRST TO %d" % WIN_SCORE
	get_window().focus_exited.connect(_pause)
	_reset_round()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("serve"):
		return

	match state:
		State.PLAYING:
			_pause()
			return
		State.FINISHED:
			score = Vector2i.ZERO
			_reset_round()

	if state == State.READY:
		var angle := randf_range(0.18, 0.42) * (-1 if randf() < 0.5 else 1)
		velocity = Vector2(serve_direction, 0).rotated(angle) * SERVE_SPEED

	state = State.PLAYING
	prompt.text = "PAUSE"


func _pause() -> void:
	if state == State.PLAYING:
		state = State.PAUSED
		prompt.text = "RESUME"


func _physics_process(delta: float) -> void:
	if state == State.PAUSED or state == State.FINISHED:
		return

	var left_motion := _move_paddle(left, Input.get_axis("left_up", "left_down"), delta)
	var right_motion := _move_paddle(right, Input.get_axis("right_up", "right_down"), delta)
	if state == State.PLAYING:
		_move_ball(delta, left_motion, right_motion)


func _move_paddle(paddle: Control, axis: float, delta: float) -> float:
	var start := paddle.position.y
	paddle.position.y = clampf(start + axis * PADDLE_SPEED * delta, 0, court.size.y - paddle.size.y)
	return (paddle.position.y - start) / (PADDLE_SPEED * delta)


func _move_ball(delta: float, left_motion: float, right_motion: float) -> void:
	var moving_left := velocity.x < 0
	var paddle := left if moving_left else right
	var swing := left_motion if moving_left else right_motion
	var face := paddle.get_rect().end.x if moving_left else paddle.position.x
	var edge := ball.position.x if moving_left else ball.get_rect().end.x

	# Split the step at the paddle face so fast shots can't skip it.
	var contact := (face - edge) / velocity.x
	if contact >= 0 and contact <= delta:
		_travel(contact)
		delta -= contact
		var paddle_y := paddle.get_rect().get_center().y - swing * PADDLE_SPEED * delta
		var offset := ball.get_rect().get_center().y - paddle_y
		var reach := (paddle.size.y + ball.size.y) / 2
		if absf(offset) <= reach:
			var angle := clampf(offset / reach + swing * 0.3, -1, 1) * MAX_ANGLE
			var speed := minf(velocity.length() + 36 + absf(swing) * 60, MAX_SPEED)
			velocity = Vector2(-signf(velocity.x) * cos(angle), sin(angle)) * speed

	_travel(delta)
	if ball.get_rect().end.x <= 0:
		score.y += 1
		serve_direction = -1
		_reset_round()
	elif ball.position.x >= court.size.x:
		score.x += 1
		serve_direction = 1
		_reset_round()


func _travel(seconds: float) -> void:
	ball.position += velocity * seconds
	var bottom := court.size.y - ball.size.y
	if ball.position.y < 0 or ball.position.y > bottom:
		ball.position.y = 2 * clampf(ball.position.y, 0, bottom) - ball.position.y
		velocity.y *= -1


func _reset_round() -> void:
	velocity = Vector2.ZERO
	ball.position = (court.size - ball.size) / 2
	for paddle in [left, right]:
		paddle.position.y = (court.size.y - paddle.size.y) / 2

	$LeftScore.text = str(score.x)
	$RightScore.text = str(score.y)
	if maxi(score.x, score.y) >= WIN_SCORE:
		state = State.FINISHED
		prompt.text = "REMATCH"
		$Winner.text = "PLAYER %d WINS" % (1 if score.x > score.y else 2)
	else:
		state = State.READY
		prompt.text = "SERVE"
	ball.visible = state != State.FINISHED
	$Winner.visible = state == State.FINISHED
