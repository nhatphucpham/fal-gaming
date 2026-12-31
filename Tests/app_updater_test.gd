extends SceneTree

# Headless test of AppUpdater and its page, against a small server in this
# process: versions compare by number, an older or equal release is no update,
# a newer one is offered in the studio's header, an installer that is not what
# the release says is refused, a download can be given up, a good one is ready
# to install, and a check that fails keeps what was found.

const MAX_WAIT_FRAMES: int = 2000


# Answers each request with what `answers` has for its path; a path without
# an answer is 404, and one in `held` is never finished.
class Server extends Node:
	var answers: Dictionary[String, PackedByteArray] = {}
	var held: Dictionary[String, bool] = {}
	var _listener := TCPServer.new()
	var _peers: Array[StreamPeerTCP] = []
	var _held_peers: Array[StreamPeerTCP] = []
	var _unsent: Dictionary[StreamPeerTCP, PackedByteArray] = {}

	func listen() -> String:
		for port: int in range(18600, 18700):
			if _listener.listen(port, "127.0.0.1") == OK:
				return "http://127.0.0.1:%d" % port
		return ""

	func _process(_delta: float) -> void:
		if _listener.is_connection_available():
			_peers.append(_listener.take_connection())
		for peer: StreamPeerTCP in _peers.duplicate():
			peer.poll()
			if peer.get_available_bytes() == 0:
				continue
			var path := peer.get_utf8_string(peer.get_available_bytes()).get_slice(" ", 1)
			var body: PackedByteArray = answers.get(path, PackedByteArray())
			var length := body.size() * (2 if held.has(path) else 1)
			peer.put_data(("HTTP/1.1 %s\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % ["200 OK" if answers.has(path) else "404 Not Found", length]).to_utf8_buffer())
			_unsent[peer] = body
			_peers.erase(peer)
			if held.has(path):
				_held_peers.append(peer)
		for peer: StreamPeerTCP in _unsent.keys():
			_send_some(peer)

	# Only what fits now: the app reads in this same thread, so waiting for it
	# to take the whole installer would never end.
	func _send_some(peer: StreamPeerTCP) -> void:
		peer.poll()
		var sent := peer.put_partial_data(_unsent[peer]) if peer.get_status() == StreamPeerTCP.STATUS_CONNECTED else [FAILED, 0]
		_unsent[peer] = _unsent[peer].slice(sent[1])
		if sent[0] != OK or _unsent[peer].is_empty():
			_unsent.erase(peer)


var _server := Server.new()
var _address: String = ""
var _installer := PackedByteArray()


func _initialize() -> void:
	await process_frame
	root.add_child(_server)
	_address = _server.listen()
	_installer.resize(3 << 20)
	_installer.fill(7)
	_server.answers["/get/Falemag-Setup-0.10.0.exe"] = _installer
	var ok := _address != ""
	var checks: Array[Callable] = [_check_versions, _check_news, _check_no_update, _check_download, _check_refusals, _check_cancel, _check_studio]
	for check: Callable in checks:
		if ok and not await check.call():
			push_error("App updater test failed in %s" % check.get_method())
			ok = false
	if ok:
		print("App updater test passed")
	quit(0 if ok else 1)


func _check_versions() -> bool:
	var ok := _expect(AppUpdater.is_newer("0.10.0", "0.9.9"), "0.10.0 is newer than 0.9.9")
	ok = _expect(not AppUpdater.is_newer("0.3.1", "0.3.1"), "a version is not newer than itself") and ok
	ok = _expect(not AppUpdater.is_newer("0.3.9", "1.0.0"), "0.3.9 is older than 1.0.0") and ok
	for text: String in ["", "1.2", "1.2.x", "1.2.-3", "1.2.3/../x"]:
		ok = _expect(not AppUpdater.is_version(text), "'%s' is no version" % text) and ok
	var updater := AppUpdater.new()
	ok = _expect(not updater.is_supported, "a build without a version cannot be updated") and ok
	updater.free()
	return ok


func _check_news() -> bool:
	var text := "%s\r\n\r\n- Một\r\n- Hai\r\n\r\n## Cài\r\n- Ba" % AppUpdater.NEWS_HEADING
	return _expect(AppUpdater.read_news(text) == "• Một\n• Hai", "only what is new should be read") \
			and _expect(AppUpdater.read_news("## Cài\n- Ba") == "", "a release may say nothing new")


func _check_no_update() -> bool:
	var updater := _make_updater()
	_publish("0.9.0")
	await _check_now(updater)
	var ok := _expect(updater.state == AppUpdater.State.LATEST and not updater.has_update(), "the same version is no update")
	_publish("0.8.12")
	await _check_now(updater)
	ok = _expect(updater.state == AppUpdater.State.LATEST, "an older version is no update") and ok
	_server.answers.erase("/latest")
	await _check_now(updater)
	ok = _expect(updater.state == AppUpdater.State.CHECK_FAILED and updater.failed_check_code == 404, "a refusal is a failed check and keeps its code") and ok
	updater.latest_url = "http://127.0.0.1:1/latest"
	await _check_now(updater)
	ok = _expect(updater.state == AppUpdater.State.CHECK_FAILED and updater.failed_check_code == 0, "no answer is a failed check without a code") and ok
	updater.queue_free()
	return ok


func _check_download() -> bool:
	var updater := _make_updater()
	_publish("0.10.0")
	await _check_now(updater)
	var ok := _expect(updater.state == AppUpdater.State.FOUND and updater.version == "0.10.0" and updater.news == "• Mới", "a newer version should be found")
	_server.answers.erase("/latest")
	await _check_now(updater)
	ok = _expect(updater.state == AppUpdater.State.FOUND, "a failed check should keep what was found") and ok
	ok = _expect(not updater.install(), "nothing is installed before it is here") and ok
	updater.download()
	await _wait_while(updater, AppUpdater.State.DOWNLOADING)
	ok = _expect(updater.state == AppUpdater.State.READY, "the installer should be ready") and ok
	ok = _expect(FileAccess.get_file_as_bytes(updater.get_installer_path()) == _installer, "the installer should be whole") and ok
	updater.queue_free()
	return ok


func _check_refusals() -> bool:
	var updater := _make_updater()
	_publish("0.10.0", "0".repeat(64))
	await _check_now(updater)
	updater.download()
	await _wait_while(updater, AppUpdater.State.DOWNLOADING)
	var ok := _expect(updater.state == AppUpdater.State.DOWNLOAD_FAILED and updater.has_update(), "another file than the release's should be refused")
	ok = _expect(not FileAccess.file_exists(updater.get_installer_path()), "a refused installer should be deleted") and ok
	updater.queue_free()
	updater = _make_updater()
	updater.downloads_url = "https://elsewhere.example/"
	await _check_now(updater)
	ok = _expect(updater.state == AppUpdater.State.CHECK_FAILED and not updater.has_update(), "an installer from elsewhere should not be offered") and ok
	updater.queue_free()
	return ok


func _check_cancel() -> bool:
	var updater := _make_updater()
	_publish("0.10.0")
	await _check_now(updater)
	_server.held["/get/Falemag-Setup-0.10.0.exe"] = true
	updater.download()
	for i: int in 30:
		await process_frame
	var ok := _expect(updater.state == AppUpdater.State.DOWNLOADING, "half an installer is not ready")
	updater.cancel_download()
	ok = _expect(updater.state == AppUpdater.State.FOUND and not FileAccess.file_exists(updater.get_installer_path()), "giving up should leave nothing") and ok
	_server.held.clear()
	updater.download()
	await _wait_while(updater, AppUpdater.State.DOWNLOADING)
	ok = _expect(updater.state == AppUpdater.State.READY, "it should download after giving up") and ok
	updater.queue_free()
	return ok


# The header offers it, and its page follows the download.
func _check_studio() -> bool:
	var studio := StudioScreen.new()
	studio.size = Vector2(1280, 720)
	root.add_child(studio)
	await process_frame
	var updater: AppUpdater = studio.get(&"_updater")
	var button: PressButton = studio.get(&"_update_button")
	var ok := _expect(not button.visible, "nothing is offered before a check")
	_set_up(updater)
	_publish("0.10.0")
	await _check_now(updater)
	ok = _expect(button.is_visible_in_tree() and button.text.contains("0.10.0"), "the header should offer the version") and ok
	studio.open_settings()
	var settings: SettingsSheet = _find_sheet(studio, func(child: Node) -> bool: return child is SettingsSheet)
	settings.update_requested.emit()
	var sheet: UpdateSheet = _find_sheet(studio, func(child: Node) -> bool: return child is UpdateSheet)
	ok = _expect(sheet != null and _read(sheet.body).contains("0.10.0") and _read(sheet.body).contains("Mới"), "the page should say what is new") and ok
	_server.held["/get/Falemag-Setup-0.10.0.exe"] = true
	updater.download()
	ok = _expect(sheet.foot.get_children().any(func(child: Node) -> bool: return child is ProgressBar), "the page should show the download") and ok
	for i: int in 60:
		await process_frame
	sheet.close()
	updater.cancel_download()
	ok = _expect(button.visible, "it should stay on offer") and ok
	studio.queue_free()
	await process_frame
	return ok


func _find_sheet(studio: StudioScreen, is_wanted: Callable) -> StudioSheet:
	var found := studio.get_children().filter(is_wanted)
	return found[0] if not found.is_empty() else null


func _read(parent: Node) -> String:
	var texts: PackedStringArray = []
	for label: Node in parent.find_children("*", "Label", true, false):
		texts.append((label as Label).text)
	return "\n".join(texts)


func _make_updater() -> AppUpdater:
	var updater := AppUpdater.new()
	root.add_child(updater)
	_set_up(updater)
	return updater


func _set_up(updater: AppUpdater) -> void:
	updater.is_supported = true
	updater.installed_version = "0.9.0"
	updater.latest_url = _address + "/latest"
	updater.downloads_url = _address + "/get/"


func _publish(version: String, sha256: String = "") -> void:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(_installer)
	var name := "Falemag-Setup-%s.exe" % version
	_server.answers["/latest"] = JSON.stringify({
		"tag_name": "v" + version, "body": AppUpdater.NEWS_HEADING + "\n- Mới\n",
		"assets": [{"name": "SHA256SUMS.txt"}, {
			"name": name, "size": _installer.size(), "browser_download_url": _address + "/get/" + name,
			"digest": "sha256:" + (sha256 if sha256 != "" else hashing.finish().hex_encode()),
		}],
	}).to_utf8_buffer()


func _check_now(updater: AppUpdater) -> void:
	updater.check()
	await _wait_while(updater, AppUpdater.State.CHECKING)


func _wait_while(updater: AppUpdater, state: AppUpdater.State) -> void:
	for i: int in MAX_WAIT_FRAMES:
		if updater.state != state:
			return
		await process_frame


func _expect(is_right: bool, what: String) -> bool:
	if not is_right:
		push_error("App updater: %s" % what)
	return is_right
