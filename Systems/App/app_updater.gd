class_name AppUpdater
extends Node
## Keeps the installed Windows app up to date: asks GitHub for the latest
## release shortly after the start and every few hours, downloads its
## installer when told to, checks it and lets it take the app's place.
## Elsewhere `is_supported` is false and nothing is asked. See
## Docs/systems/app_updater.md.
## [codeblock]
## updater.changed.connect(func() -> void: button.visible = updater.has_update())
## updater.download()   # then, in State.READY: updater.install()
## [/codeblock]

## `state` is another one now.
signal changed()
## While downloading, about how much is here, 0 to 1.
signal progressed(share: float)

enum State { IDLE, CHECKING, LATEST, CHECK_FAILED, FOUND, DOWNLOADING, DOWNLOAD_FAILED, READY }

const REPOSITORY: String = "nhatphucpham/fal-gaming"
## A file release.yml adds to every release. Not GitHub's API: that answers an
## address only 60 times an hour, and whoever shares the address uses them up.
const LATEST_URL: String = "https://github.com/%s/releases/latest/download/update.json" % REPOSITORY
const DOWNLOADS_URL: String = "https://github.com/%s/releases/download/" % REPOSITORY
## Where a person finds the installer when the app cannot fetch it.
const PAGE_URL: String = "https://github.com/%s/releases/latest" % REPOSITORY
const FOLDER: String = "user://updates"
## The part of a release's text that is shown in the app; release.yml writes it.
const NEWS_HEADING: String = "## Có gì mới"
## /SILENT shows only the progress; falemag.iss reads /relaunch.
const INSTALL_ARGUMENTS: PackedStringArray = ["/SILENT", "/NORESTART", "/relaunch=1"]
## Not while the first film opens.
const FIRST_CHECK_SEC: float = 5.0
const NEXT_CHECK_SEC: float = 6.0 * 3600.0
const CHECK_TIMEOUT_SEC: float = 20.0
const MAX_ANSWER_BYTES: int = 1 << 20
const PROGRESS_SEC: float = 0.25
## A download that brings nothing for so long has failed.
const MAX_STALL_SEC: float = 30.0
## Read at once, each a frame's work at most.
const CHUNK_BYTES: int = 1 << 20

var state: State = State.IDLE
## Whether this app can be replaced by a newer installer.
var is_supported: bool = false
## Such as "0.3.1"; empty in a build that is not a release.
var installed_version: String = ""
## The newer version, "" while none is known, with its size and what is new in
## it (empty when the release does not say).
var version: String = ""
var size_bytes: int = 0
var news: String = ""
## What the server answered (an HTTP code) when the last check failed, 0 when
## no whole answer came.
var failed_check_code: int = 0

## Only tests ask elsewhere.
var latest_url: String = LATEST_URL
var downloads_url: String = DOWNLOADS_URL

var _checker := HTTPRequest.new()
var _downloader := HTTPRequest.new()
var _check_timer := Timer.new()
var _progress_timer := Timer.new()
var _installer_url: String = ""
var _sha256: String = ""
var _seen_bytes: int = 0
var _stalled_sec: float = 0.0
# Counts the downloads, so that one given up while it is checked says nothing
# about the next.
var _attempt: int = 0


func _init() -> void:
	installed_version = ProjectSettings.get_setting("application/config/version", "")
	is_supported = OS.has_feature("windows") and is_version(installed_version)


func _ready() -> void:
	_checker.timeout = CHECK_TIMEOUT_SEC
	_checker.body_size_limit = MAX_ANSWER_BYTES
	_checker.request_completed.connect(_on_checked)
	add_child(_checker)
	_downloader.download_chunk_size = CHUNK_BYTES
	_downloader.request_completed.connect(_on_downloaded)
	add_child(_downloader)
	_progress_timer.wait_time = PROGRESS_SEC
	_progress_timer.timeout.connect(_watch_download)
	add_child(_progress_timer)
	_check_timer.timeout.connect(_check_by_itself)
	add_child(_check_timer)
	if is_supported:
		_check_timer.start(FIRST_CHECK_SEC)


## Whether there is a newer version to offer.
func has_update() -> bool:
	return version != ""


## Asks which version is the latest; not in the middle of a download.
func check() -> void:
	if not is_supported or state in [State.CHECKING, State.DOWNLOADING, State.READY]:
		return
	_set_state(State.CHECKING)
	var error := _checker.request(latest_url)
	if error != OK:
		_fail_check(error_string(error))


## Brings the installer of `version` here.
func download() -> void:
	if not has_update() or state in [State.CHECKING, State.DOWNLOADING, State.READY]:
		return
	_clear_folder()
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_attempt += 1
	_seen_bytes = 0
	_stalled_sec = 0.0
	_downloader.download_file = get_installer_path()
	_set_state(State.DOWNLOADING)
	var error := _downloader.request(_installer_url)
	if error != OK:
		_fail_download(error_string(error))
		return
	_progress_timer.start()


func cancel_download() -> void:
	if state == State.DOWNLOADING:
		_stop_download()
		_set_state(State.FOUND)


## Starts the downloaded installer and closes the app, which the installer
## opens again. Returns false when Windows does not let it start.
func install() -> bool:
	if state != State.READY:
		return false
	if OS.create_process(ProjectSettings.globalize_path(get_installer_path()), INSTALL_ARGUMENTS) < 0:
		_fail_download("installer_not_started")
		return false
	print("[info][App] update_started from=%s to=%s" % [installed_version, version])
	get_tree().quit()
	return true


func get_installer_path() -> String:
	return FOLDER.path_join(_name_installer(version))


## Whether `text` is a version of ours, such as "0.3.1".
static func is_version(text: String) -> bool:
	var parts := text.split(".")
	return parts.size() == 3 and Array(parts).all(func(part: String) -> bool: return part.is_valid_int() and not part.begins_with("-") and not part.begins_with("+"))


static func is_newer(candidate: String, present: String) -> bool:
	var candidate_parts := candidate.split(".")
	var present_parts := present.split(".")
	for i: int in 3:
		if candidate_parts[i].to_int() != present_parts[i].to_int():
			return candidate_parts[i].to_int() > present_parts[i].to_int()
	return false


## What a release's text says under NEWS_HEADING, "" when it has none.
static func read_news(release_text: String) -> String:
	var lines: PackedStringArray = []
	var is_inside := false
	for line: String in release_text.replace("\r", "").split("\n"):
		if line.begins_with("## "):
			is_inside = line.strip_edges() == NEWS_HEADING
		elif is_inside:
			lines.append("• " + line.substr(2) if line.begins_with("- ") or line.begins_with("* ") else line)
	return "\n".join(lines).strip_edges()


func _check_by_itself() -> void:
	# The installer that opened this app may lie there still.
	if state != State.DOWNLOADING and state != State.READY:
		_clear_folder()
	_check_timer.start(NEXT_CHECK_SEC)
	check()


func _on_checked(result: int, code: int, _headers: PackedStringArray, answer: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != HTTPClient.RESPONSE_OK:
		_fail_check("result_%d_http_%d" % [result, code], code if result == HTTPRequest.RESULT_SUCCESS else 0)
		return
	var json := JSON.new()
	var release: Dictionary = json.data if json.parse(answer.get_string_from_utf8()) == OK and json.data is Dictionary else {}
	var found := str(release.get("tag_name", "")).trim_prefix("v")
	if not is_version(found):
		_fail_check("no_version", code)
	elif not is_newer(found, installed_version):
		version = ""
		_set_state(State.LATEST)
	elif not _take_installer(release, found):
		_fail_check("no_installer", code)
	else:
		version = found
		news = read_news(str(release.get("body", "")))
		_set_state(State.FOUND)


# Keeps where the installer is and what it must be; false when the release
# has none that can be trusted.
func _take_installer(release: Dictionary, found: String) -> bool:
	var assets: Variant = release.get("assets")
	if not assets is Array:
		return false
	for asset: Variant in assets:
		if not asset is Dictionary or str(asset.get("name", "")) != _name_installer(found):
			continue
		var url := str(asset.get("browser_download_url", ""))
		var sha256 := str(asset.get("digest", "")).trim_prefix("sha256:").to_lower()
		if not url.begins_with(downloads_url) or sha256.length() != 64 or not sha256.is_valid_hex_number():
			return false
		_installer_url = url
		_sha256 = sha256
		size_bytes = int(asset.get("size", 0))
		return size_bytes > 0
	return false


# Offline is no trouble of the app: a version found before stays on offer.
func _fail_check(reason: String, code: int = 0) -> void:
	failed_check_code = code
	print("[warn][App] update_check_failed reason=%s" % reason)
	_set_state(State.FOUND if has_update() else State.CHECK_FAILED)


func _watch_download() -> void:
	var here := _downloader.get_downloaded_bytes()
	_stalled_sec = 0.0 if here != _seen_bytes else _stalled_sec + PROGRESS_SEC
	_seen_bytes = here
	if _stalled_sec >= MAX_STALL_SEC:
		_stop_download()
		_fail_download("stalled")
	else:
		progressed.emit(clampf(float(here) / size_bytes, 0.0, 1.0))


func _on_downloaded(result: int, code: int, _headers: PackedStringArray, _answer: PackedByteArray) -> void:
	_progress_timer.stop()
	if result != HTTPRequest.RESULT_SUCCESS or code != HTTPClient.RESPONSE_OK:
		_fail_download("result_%d_http_%d" % [result, code])
		return
	var attempt := _attempt
	var sha256 := await _hash_installer()
	# Given up meanwhile.
	if attempt != _attempt or state != State.DOWNLOADING:
		return
	if sha256 != _sha256:
		_fail_download("wrong_sha256")
		return
	_set_state(State.READY)


# A little each frame, so the app stays smooth.
func _hash_installer() -> String:
	var file := FileAccess.open(get_installer_path(), FileAccess.READ)
	if file == null:
		return ""
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	var attempt := _attempt
	while attempt == _attempt and state == State.DOWNLOADING and file.get_position() < file.get_length():
		hashing.update(file.get_buffer(CHUNK_BYTES))
		await get_tree().process_frame
	return hashing.finish().hex_encode()


func _fail_download(reason: String) -> void:
	print("[warn][App] update_failed version=%s reason=%s" % [version, reason])
	_clear_folder()
	_set_state(State.DOWNLOAD_FAILED)


func _stop_download() -> void:
	_progress_timer.stop()
	_downloader.cancel_request()
	_clear_folder()


# What cannot be deleted now, an installer still at work, is next time.
func _clear_folder() -> void:
	var folder := DirAccess.open(FOLDER) if DirAccess.dir_exists_absolute(FOLDER) else null
	if folder != null:
		for file_name: String in folder.get_files():
			folder.remove(file_name)


func _set_state(new_state: State) -> void:
	state = new_state
	changed.emit()


static func _name_installer(of_version: String) -> String:
	return "Falemag-Setup-%s.exe" % of_version
