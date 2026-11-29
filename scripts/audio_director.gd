extends Node

const SAMPLE_RATE := 22050
const MAX_VOICES := 8

var _active_voices: Array[AudioStreamPlayer2D] = []

func _ready() -> void:
	GameManager.noise_emitted.connect(_on_noise_emitted)

func _on_noise_emitted(world_position: Vector2, loudness: float) -> void:
	if not GameManager.is_run_active():
		return
	_play_impact(world_position, loudness)

func _play_impact(world_position: Vector2, loudness: float) -> void:
	_prune_voices()
	if _active_voices.size() >= MAX_VOICES:
		return

	var intensity := clampf(loudness / 420.0, 0.18, 1.0)
	var duration := 0.11 if loudness < 200.0 else 0.16
	var frequency := lerpf(118.0, 72.0, intensity)
	var stream := _make_tone(frequency, duration, intensity)

	var voice := AudioStreamPlayer2D.new()
	voice.name = "WorldSound"
	voice.global_position = world_position
	voice.stream = stream
	voice.volume_db = linear_to_db(0.10 + intensity * 0.12)
	voice.max_distance = 520.0
	voice.attenuation = 1.4
	voice.finished.connect(_on_voice_finished.bind(voice))
	add_child(voice)
	_active_voices.append(voice)
	voice.play()

func _make_tone(frequency: float, duration: float, intensity: float) -> AudioStreamWAV:
	var sample_count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)

	for index in range(sample_count):
		var time := float(index) / float(SAMPLE_RATE)
		var progress := float(index) / float(sample_count)
		var envelope := pow(1.0 - progress, 3.2)
		var fundamental := sin(TAU * frequency * time)
		var overtone := sin(TAU * frequency * 2.37 * time) * 0.22
		var grit := sin(TAU * frequency * 5.13 * time) * 0.07
		var sample := (fundamental + overtone + grit) * envelope * intensity * 0.28
		bytes.encode_s16(index * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))

	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = SAMPLE_RATE
	audio.stereo = false
	audio.data = bytes
	return audio

func _on_voice_finished(voice: AudioStreamPlayer2D) -> void:
	_active_voices.erase(voice)
	if is_instance_valid(voice):
		voice.queue_free()

func _prune_voices() -> void:
	for index in range(_active_voices.size() - 1, -1, -1):
		if not is_instance_valid(_active_voices[index]):
			_active_voices.remove_at(index)
