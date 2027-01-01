extends RefCounted
class_name Sfx
## Fire-and-forget sounds: Sfx.play("split").

static var enabled := true
static var _player: AudioStreamPlayer


static func play(id: String) -> void:
	if not enabled:
		return
	if not is_instance_valid(_player):
		_player = AudioStreamPlayer.new()
		_player.stream = AudioStreamPolyphonic.new()
		(Engine.get_main_loop() as SceneTree).root.add_child(_player)
		_player.play()
	var playback: AudioStreamPlaybackPolyphonic = _player.get_stream_playback()
	playback.play_stream(load("res://assets/sounds/%s.wav" % id))
