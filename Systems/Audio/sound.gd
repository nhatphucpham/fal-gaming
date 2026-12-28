class_name Sound
extends RefCounted
## How presentation code reaches the `Audio` autoload: static calls that
## forward to the AudioService in the tree, and do nothing when there is
## none (scripts run with --script load no autoloads; a test adds its own
## AudioService). Sound never blocks and never fails a caller.
## [codeblock]
## Sound.play(&"coin")
## Sound.play_music(&"music_prep")
## [/codeblock]


static func play(id: StringName, extra_db: float = 0.0) -> void:
	if AudioService.instance != null:
		AudioService.instance.play(id, extra_db)


static func play_music(id: StringName, extra_db: float = 0.0) -> void:
	if AudioService.instance != null:
		AudioService.instance.play_music(id, extra_db)


## The sound track being made now, which gets what is played instead of the
## speakers; null outside a step of a FilmExport.
static func get_film() -> FilmSound:
	return AudioService.instance.film if AudioService.instance != null else null


## Sends what is played from now on to a film's sound track, not to the
## speakers; null ends that.
static func set_film(film: FilmSound) -> void:
	if AudioService.instance != null:
		AudioService.instance.film = film


## Battle speed 1, 2 or 4: effects pitch up a little with it.
static func set_battle_speed(speed: int) -> void:
	if AudioService.instance != null:
		AudioService.instance.battle_speed = speed


static func is_muted() -> bool:
	return AudioService.instance != null and AudioService.instance.is_muted()


## Flips mute and saves it; false without an AudioService.
static func toggle_muted() -> bool:
	return AudioService.instance != null and AudioService.instance.toggle_muted()


static func is_unlocked() -> bool:
	return AudioService.instance == null or AudioService.instance.is_unlocked


static func unlock() -> void:
	if AudioService.instance != null:
		AudioService.instance.unlock()
