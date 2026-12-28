extends SceneTree
## Lists the lines the page of characters speaks, in both default voices and
## every mood, for Tools/bake_viewer_voices.py. The list goes to the file
## named after `--` as [{"key", "body"}].


func _initialize() -> void:
	await process_frame
	var service: VoiceService = root.get_node(^"Voice")
	var tones: Array[StringName] = []
	var requests: Dictionary[String, Dictionary] = {}
	for voice: String in ScreenplayActor.DEFAULT_VOICES.values():
		for mood_id: StringName in [&"mood.neutral"] + ScreenplayVoices.MOODS.keys():
			var style := ScreenplayVoices.make_style(mood_id, tones)
			requests[service.cache_key(ActionPreview.WORDS_TO_SAY, voice, style)] = service.get_request_body(ActionPreview.WORDS_TO_SAY, voice, style)
	var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_string(JSON.stringify(requests))
	quit()
