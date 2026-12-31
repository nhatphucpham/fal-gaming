class_name FilmTurn
extends RefCounted
## The turn to film: one film at a time on the whole computer, whichever app
## or command makes it. Who films holds a port of this computer, which the
## system frees even after a crash, and says there which film it is, how far
## it is, and hears when it should stop. It answers from a thread, since a
## picture of a film may take a second.
## [codeblock]
## var turn := FilmTurn.take("Phim")   # null: FilmTurn.look() says why
## turn.tell(0.5)
## turn.release()
## [/codeblock]

const HOST: String = "127.0.0.1"
const MARK: String = "falemag_film"
const STOP: String = "stop"
const REST_MSEC: int = 50
const POLL_MSEC: int = 5
## A film answers at once; another program at this port may never.
const ANSWER_MSEC: int = 3000
const GOODBYE_MSEC: int = 1000

## Tests use another one.
static var port: int = 47613

var _title: String
var _share: float = 0.0
var _is_stop_asked: bool = false
var _is_over: bool = false
var _server := TCPServer.new()
var _thread: Thread
var _mutex := Mutex.new()


## The turn for this film, or null while another one is being made. When the
## port cannot be had for another reason it films all the same.
static func take(title: String) -> FilmTurn:
	var turn := FilmTurn.new()
	turn._title = title
	var is_held := turn._server.listen(port, HOST) == OK
	if not is_held:
		if not look().is_empty():
			return null
		# The other film may have ended just now.
		is_held = turn._server.listen(port, HOST) == OK
	if is_held:
		turn._thread = Thread.new()
		turn._thread.start(turn._serve)
	else:
		push_warning("Film: port %d is taken by another program, so a second film would not be noticed" % port)
	return turn


## The film being made on this computer: `title` and `share`, from 0 to 1.
## Empty when there is none.
static func look() -> Dictionary:
	# Windows takes seconds to say that nobody is at a port; trying to hold it
	# tells at once.
	var probe := TCPServer.new()
	if probe.listen(port, HOST) == OK:
		probe.stop()
		return {}
	return _ask("")


## Has the film being made stop, wherever it is made.
static func ask_to_stop() -> void:
	_ask(STOP)


## How far the film is, from 0 to 1.
func tell(share: float) -> void:
	_mutex.lock()
	_share = share
	_mutex.unlock()


func is_stop_asked() -> bool:
	_mutex.lock()
	var is_asked := _is_stop_asked
	_mutex.unlock()
	return is_asked


## Lets the next film begin.
func release() -> void:
	_mutex.lock()
	_is_over = true
	_mutex.unlock()
	if _thread != null:
		_thread.wait_to_finish()
		_thread = null
	_server.stop()


func _serve() -> void:
	while true:
		_mutex.lock()
		var is_over := _is_over
		_mutex.unlock()
		if is_over:
			return
		if _server.is_connection_available():
			_answer(_server.take_connection())
		else:
			OS.delay_msec(REST_MSEC)


func _answer(peer: StreamPeerTCP) -> void:
	_mutex.lock()
	var said := JSON.stringify({MARK: {"title": _title, "share": _share}}) + "\n"
	_mutex.unlock()
	peer.put_data(said.to_utf8_buffer())
	# The other side closes first: closed from here, the port would stay
	# taken for minutes after the film.
	var heard := _read(peer, GOODBYE_MSEC)
	if heard == STOP:
		_mutex.lock()
		_is_stop_asked = true
		_mutex.unlock()
	peer.disconnect_from_host()


static func _ask(word: String) -> Dictionary:
	var peer := StreamPeerTCP.new()
	if peer.connect_to_host(HOST, port) != OK:
		return {}
	var json := JSON.new()
	# Another program may say anything.
	if json.parse(_read(peer, ANSWER_MSEC)) != OK or not json.data is Dictionary or not (json.data as Dictionary).get(MARK) is Dictionary:
		return {}
	if word != "":
		peer.put_data((word + "\n").to_utf8_buffer())
	peer.disconnect_from_host()
	return json.data[MARK]


# One line, without its end; empty when none comes in time.
static func _read(peer: StreamPeerTCP, most_msec: int) -> String:
	var bytes := PackedByteArray()
	var deadline := Time.get_ticks_msec() + most_msec
	while Time.get_ticks_msec() < deadline:
		peer.poll()
		if peer.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			while peer.get_available_bytes() > 0:
				var byte := peer.get_u8()
				if byte == 0x0a:
					return bytes.get_string_from_utf8()
				bytes.append(byte)
		elif peer.get_status() != StreamPeerTCP.STATUS_CONNECTING:
			break
		OS.delay_msec(POLL_MSEC)
	return ""
