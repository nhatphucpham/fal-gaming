class_name StageMouth
extends RefCounted
## How open a mouth is while a line plays: read from the loudness of the
## voice, or made up from the text's rhythm when there is no voice.

const STEPS_PER_SEC: float = 15.0
## Loudness (share of the line's loudest step) from which each level opens.
const OPENINGS: Array[float] = [0.12, 0.34, 0.66]

var _levels := PackedByteArray()


## `stream` may be null; a line of `seconds` then moves by itself.
func _init(stream: AudioStream, seconds: float) -> void:
	var wav := stream as AudioStreamWAV
	if wav != null and wav.format == AudioStreamWAV.FORMAT_16_BITS:
		_read(wav)
	elif wav != null:
		_listen(wav)
	else:
		_make_up(seconds)


func get_level(time: float) -> int:
	var step := int(time * STEPS_PER_SEC)
	return _levels[step] if step >= 0 and step < _levels.size() else 0


func _read(wav: AudioStreamWAV) -> void:
	var channels := 2 if wav.stereo else 1
	var step_samples := int(wav.mix_rate * channels / STEPS_PER_SEC)
	var data := wav.data
	var loudness := PackedFloat32Array()
	var sample_count := data.size() / 2
	for first: int in range(0, sample_count, step_samples):
		var sum := 0.0
		# Every eighth sample is plenty to tell loud from quiet.
		for at: int in range(first, mini(first + step_samples, sample_count), 8):
			sum += absf(data.decode_s16(at * 2))
		loudness.append(sum)
	_open_by(loudness)


# A compressed one is played through, unheard.
func _listen(wav: AudioStreamWAV) -> void:
	var playback := wav.instantiate_playback()
	playback.start()
	var step_samples := int(AudioServer.get_mix_rate() / STEPS_PER_SEC)
	var loudness := PackedFloat32Array()
	for step: int in ceili(wav.get_length() * STEPS_PER_SEC):
		var samples := playback.mix_audio(1.0, step_samples)
		var sum := 0.0
		for at: int in range(0, samples.size(), 8):
			sum += absf(samples[at].x)
		loudness.append(sum)
	_open_by(loudness)


func _open_by(loudness: PackedFloat32Array) -> void:
	var loudest := 0.001
	for value: float in loudness:
		loudest = maxf(loudest, value)
	for value: float in loudness:
		var level := 0
		for opening: float in OPENINGS:
			level += 1 if value / loudest > opening else 0
		_levels.append(level)


func _make_up(seconds: float) -> void:
	for step: int in int(seconds * STEPS_PER_SEC):
		var beat := 0.5 + 0.5 * sin(step * 1.9) * cos(step * 0.63)
		_levels.append(0 if step % 11 == 10 else clampi(int(beat * 4.0), 0, 3))
