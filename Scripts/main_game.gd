extends Node2D


const PIPES = preload("res://Scenes/pipes.tscn")
const PIPE_Y_RANGE: Vector2 = Vector2(220.0, 440.0)
const PIPE_X_OFFSET: float = 300

@onready var score_label: Label = $"CanvasLayer/score label"
@onready var start_label: Label = $"CanvasLayer/start label"
@onready var pipe_timer: Timer = $"pipe timer"
@onready var cam: Camera2D = $player / Camera2D
@onready var pipe_container: Node2D = $"Pipe container"
@onready var player: Player = $player
@onready var blackout: ColorRect = $CanvasLayer / blackout
@onready var game__over_timer: Timer = $"game  over timer"
@onready var high_score_label: Label = $"CanvasLayer/high score label"
@onready var music_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var point_sound: AudioStreamPlayer = $"score point sound"
@onready var whistle: AudioStreamPlayer = $"25 points whistle"
@onready var song: AudioStreamPlayer = $"100 points"


var pipe_speed: float = 100.0







var high_score: int = 0


func save_high_score() -> void :
    var file = FileAccess.open("user://high_score.save", FileAccess.WRITE)
    if file:
        file.store_32(high_score)
        file.close()
    else:
        print("Failed to open file for writing.")

func load_high_score() -> void :
    var file = FileAccess.open("user://high_score.save", FileAccess.READ)
    if file:
        high_score = file.get_32()
        file.close()
    else:
        high_score = 0
        print("High score file not found, starting at 0.")




func _ready() -> void :
    if music_player.stream:
        music_player.stream.loop = true
    music_player.volume_db = -20
    music_player.play()
    load_high_score()
    high_score_label.text = "High Score:" + str(high_score)









var score: int = 0
var running: bool = false





func _process(_delta: float) -> void :
    if running:
        check_pipes()
    elif Input.is_action_just_pressed("Action"):
        start_game()


func _on_pipe_timer_timeout() -> void :
    spawn_pipes()

func start_game() -> void :
    running = true
    start_label.hide()
    pipe_timer.start()
    player.activate()

func reset_game() -> void :
    music_player.play()
    running = false
    pipe_speed = 100.0
    score = 0
    score_label.text = "0"
    high_score_label.text = "High Score: " + str(high_score)
    start_label.show()
    remove_pipes()
    player.reset()



func spawn_pipes() -> void :
    var new_pipes = PIPES.instantiate()
    var y_pos = randf_range(PIPE_Y_RANGE.x, PIPE_Y_RANGE.y)
    new_pipes.position = Vector2(cam.get_screen_center_position().x + PIPE_X_OFFSET, y_pos)
    new_pipes.score_point.connect(score_point)
    pipe_container.add_child(new_pipes)


func check_pipes() -> void :
    for pipes in pipe_container.get_children():
        pipes.position.x -= pipe_speed * get_process_delta_time()
        if pipes.position.x < cam.get_screen_center_position().x - PIPE_X_OFFSET:
            pipes.queue_free()

func _on_speed_timer_timeout() -> void :
    pipe_speed += 5.0





    if pipe_container.get_child_count() > 0:
        var first_pipes = pipe_container.get_child(0)
        if first_pipes.position.x < cam.get_screen_center_position().x - PIPE_X_OFFSET:
            first_pipes.queue_free()

func remove_pipes() -> void :
    for pipes in pipe_container.get_children():
        pipes.queue_free()


func score_point() -> void :
    score += 1
    score_label.text = str(score)
    point_sound.stop()
    point_sound.play()
    point_sound.volume_db = -5

    if score % 25 == 0:
        whistle.stop()
        whistle.play()
        whistle.volume_db = -10
    if score % 100 == 0:
        song.stop()
        song.play()
        song.volume_db = -10


func _on_player_died() -> void :
    music_player.stop()
    pipe_timer.stop()

    if score > high_score:
        high_score = score
        high_score_label.text = "High Score: " + str(high_score)
        save_high_score()


    game__over_timer.start()


func _on_game__over_timer_timeout() -> void :
    var tween: Tween = get_tree().create_tween()
    tween.tween_property(blackout, "color:a", 1.0, 1.0)
    tween.tween_callback(reset_game)
    tween.tween_property(blackout, "color:a", 0, 0)
