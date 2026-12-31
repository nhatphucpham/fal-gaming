class_name UpdateSheet
extends StudioSheet
## The page of a newer version: whether there is one, what is new in it, the
## download and the change to it. The work is AppUpdater's, and goes on when
## the page is left; only while it is open does the app close by itself to be
## replaced.
## [codeblock]
## add_child(UpdateSheet.new(updater))
## [/codeblock]

const BYTES_PER_MB: float = 1e6

var _updater: AppUpdater
var _status: Label
var _bar: ProgressBar


func _init(updater: AppUpdater) -> void:
	super("STUDIO_UPDATE")
	_updater = updater


func _ready() -> void:
	_updater.changed.connect(_on_changed)
	_updater.progressed.connect(_show_progress)
	if not _updater.has_update():
		_updater.check()
	_show_state()


func _on_changed() -> void:
	if _updater.state != AppUpdater.State.READY or not _updater.install():
		_show_state()


func _show_state() -> void:
	StudioKit.empty(body)
	StudioKit.empty(foot)
	match _updater.state:
		AppUpdater.State.CHECKING:
			_add_words(tr("STUDIO_UPDATE_CHECKING"), &"Label")
		AppUpdater.State.LATEST:
			_add_words(tr("STUDIO_UPDATE_LATEST_FORMAT") % _updater.installed_version, &"Label")
		AppUpdater.State.CHECK_FAILED:
			var code := _updater.failed_check_code
			_add_words(tr("STUDIO_UPDATE_CHECK_FAILED") if code == 0 else tr("STUDIO_UPDATE_CHECK_REFUSED_FORMAT") % code, &"ProblemLabel")
			_add_main_button(&"replay", "STUDIO_EXPORT_AGAIN", _updater.check)
			_add_page_button()
		AppUpdater.State.FOUND:
			_show_offer("STUDIO_UPDATE_START", _updater.download)
		AppUpdater.State.DOWNLOADING:
			_show_download()
		AppUpdater.State.DOWNLOAD_FAILED:
			_add_words(tr("STUDIO_UPDATE_FAILED_FORMAT") % _updater.version, &"ProblemLabel")
			_add_main_button(&"replay", "STUDIO_EXPORT_AGAIN", _updater.download)
			_add_page_button()
		AppUpdater.State.READY:
			_show_offer("STUDIO_UPDATE_INSTALL", _updater.install)


func _show_offer(button_text: String, action: Callable) -> void:
	_show_version()
	_add_main_button(&"import", button_text, action)


func _show_version() -> void:
	_add_words(tr("STUDIO_UPDATE_FOUND_FORMAT") % _updater.version, &"TitleLabel")
	_add_words(tr("STUDIO_UPDATE_ABOUT_FORMAT") % [_updater.installed_version, roundi(_updater.size_bytes / BYTES_PER_MB)], &"DimLabel")
	if _updater.news != "":
		_add_words(_updater.news, &"Label")
	_add_words(tr("STUDIO_UPDATE_HOW"), &"DimLabel")


func _show_download() -> void:
	_show_version()
	_status = StudioKit.make_label("", &"Label", true)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_child(_status)
	_bar = StudioKit.make_bar(StudioTheme.PICTURE)
	foot.add_child(_bar)
	foot.add_child(StudioKit.make_button("STUDIO_EXPORT_CANCEL", _updater.cancel_download))
	_show_progress(0.0)


func _show_progress(share: float) -> void:
	_bar.value = share
	_status.text = tr("STUDIO_UPDATE_DOWNLOADING_FORMAT") % int(share * 100.0)


func _add_words(text: String, style: StringName) -> void:
	body.add_child(StudioKit.make_label(text, style, true))


func _add_main_button(icon_id: StringName, text: String, action: Callable) -> void:
	var button := StudioKit.make_icon_text_button(icon_id, text, action)
	button.theme_type_variation = &"PrimaryButton"
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_child(button)


func _add_page_button() -> void:
	foot.add_child(StudioKit.make_button("STUDIO_UPDATE_PAGE", OS.shell_open.bind(AppUpdater.PAGE_URL)))
