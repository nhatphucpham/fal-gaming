// Makes a video file in the browser: H.264 pictures from WebCodecs, sound as
// AAC, else Opus, else (iPhones before iOS 26, which encode no sound) plain
// PCM in a .mov, written into an MP4 here. WebFilmEncoder puts this into the
// page as `window.falemagFilm`. Every failure lands in `problem`.
window.falemagFilm = (function () {
	'use strict';

	const VIDEO = 0;
	const SOUND = 1;
	const SOUND_BITS_PER_SEC = 192000;
	const KEY_FRAME_SEC = 2;
	const MICROSEC = 1000000;
	const PCM_FRAME_BYTES = 4;
	// Encoded bytes gathered before they become a Blob, which a browser may
	// move out of memory.
	const BLOB_BYTES = 8 << 20;
	// Movie times, in the header.
	const MOVIE_SCALE = 1000;

	let film = null;

	// --- MP4 boxes ---

	function join(parts) {
		let size = 0;
		parts.forEach((part) => { size += part.length; });
		const bytes = new Uint8Array(size);
		let at = 0;
		parts.forEach((part) => { bytes.set(part, at); at += part.length; });
		return bytes;
	}
	function u8() { return Uint8Array.from(arguments); }
	function u16(value) { return u8((value >> 8) & 255, value & 255); }
	function u32(value) { return u8((value >>> 24) & 255, (value >>> 16) & 255, (value >>> 8) & 255, value & 255); }
	function text(value) { return Uint8Array.from(value, (letter) => letter.charCodeAt(0)); }
	function table(values) {
		const bytes = new Uint8Array(values.length * 4);
		const view = new DataView(bytes.buffer);
		values.forEach((value, index) => { view.setInt32(index * 4, value); });
		return bytes;
	}
	function box(type, ...parts) {
		const body = join(parts);
		return join([u32(body.length + 8), text(type), body]);
	}
	function fullBox(type, version, flags, ...parts) { return box(type, u32((version << 24) | flags), ...parts); }
	const MATRIX = table([0x10000, 0, 0, 0, 0x10000, 0, 0, 0, 0x40000000]);

	// [count, value] for every run of equal values.
	function runs(values) {
		const found = [];
		values.forEach((value) => {
			const last = found.length - 2;
			if (last >= 0 && found[last + 1] === value) {
				found[last] += 1;
			} else {
				found.push(1, value);
			}
		});
		return found;
	}

	function describeVideo() {
		const track = film.tracks[VIDEO];
		// BT.709 all through.
		const colour = [u16(1), u16(1), u16(1)];
		return box('avc1', new Uint8Array(6), u16(1), new Uint8Array(16), u16(film.width), u16(film.height), u32(0x480000), u32(0x480000), u32(0), u16(1),
			new Uint8Array(32), u16(24), u16(0xffff), box('avcC', track.setup),
			film.soundKind === 'pcm' ? box('colr', text('nclc'), ...colour) : box('colr', text('nclx'), ...colour, u8(0)));
	}

	function describeSound() {
		const track = film.tracks[SOUND];
		const start = [new Uint8Array(6), u16(1), new Uint8Array(8), u16(2), u16(16), u32(0), u32(film.soundRate * 65536)];
		if (film.soundKind === 'pcm') {
			return box('sowt', ...start);
		}
		if (film.soundKind === 'opus') {
			// Opus's own header ("OpusHead"...) with its numbers turned round.
			const head = track.setup && track.setup.length >= 19 ? new DataView(track.setup.buffer, track.setup.byteOffset) : null;
			const skip = head ? head.getUint16(10, true) : 312;
			return box('Opus', ...start, box('dOps', u8(0, 2), u16(skip), u32(film.soundRate), u16(0), u8(0)));
		}
		// AAC-LC, 48 kHz, stereo, should the encoder not describe itself.
		const setup = track.setup || u8(0x11, 0x90);
		const tag = (id, ...parts) => { const body = join(parts); return join([u8(id, 0x80, 0x80, 0x80, body.length), body]); };
		return box('mp4a', ...start, fullBox('esds', 0, 0, tag(3, u16(1), u8(0),
			tag(4, u8(0x40, 0x15, 0, 0, 0), u32(SOUND_BITS_PER_SEC), u32(SOUND_BITS_PER_SEC), tag(5, setup)), tag(6, u8(2)))));
	}

	// Where each chunk (samples of one track in a row) begins, from the start
	// of the media data.
	function describeSamples(index, dataStart) {
		const track = film.tracks[index];
		const isPcm = index === SOUND && film.soundKind === 'pcm';
		const perChunk = [];
		track.chunks.forEach((chunk, number) => {
			if (number === 0 || chunk.count !== track.chunks[number - 1].count) {
				perChunk.push(number + 1, chunk.count, 1);
			}
		});
		const boxes = [
			fullBox('stsd', 0, 0, u32(1), index === VIDEO ? describeVideo() : describeSound()),
			isPcm ? fullBox('stts', 0, 0, table([1, track.length, 1])) : (function () {
				const times = runs(track.lengths);
				return fullBox('stts', 0, 0, u32(times.length / 2), table(times));
			}()),
			fullBox('stsc', 0, 0, u32(perChunk.length / 3), table(perChunk)),
			isPcm ? fullBox('stsz', 0, 0, table([PCM_FRAME_BYTES, track.length])) : fullBox('stsz', 0, 0, u32(0), u32(track.sizes.length), table(track.sizes)),
			fullBox('stco', 0, 0, u32(track.chunks.length), table(track.chunks.map((chunk) => chunk.at + dataStart))),
		];
		if (index === VIDEO) {
			boxes.push(fullBox('stss', 0, 0, u32(track.keys.length), table(track.keys)));
			// Only an encoder that looks ahead shows pictures out of order.
			if (track.shifts.some((shift) => shift !== 0)) {
				const shifts = runs(track.shifts);
				boxes.push(fullBox('ctts', 1, 0, u32(shifts.length / 2), table(shifts)));
			}
		}
		return box('stbl', ...boxes);
	}

	function describeTrack(index, dataStart) {
		const track = film.tracks[index];
		const seconds = track.length / track.scale;
		const isVideo = index === VIDEO;
		return box('trak',
			fullBox('tkhd', 0, 3, u32(0), u32(0), u32(index + 1), u32(0), u32(Math.round(seconds * MOVIE_SCALE)), new Uint8Array(8), u16(0), u16(0), u16(isVideo ? 0 : 0x100), u16(0),
				MATRIX, u32(isVideo ? film.width * 65536 : 0), u32(isVideo ? film.height * 65536 : 0)),
			box('mdia',
				fullBox('mdhd', 0, 0, u32(0), u32(0), u32(track.scale), u32(track.length), u16(0x55c4), u16(0)),
				fullBox('hdlr', 0, 0, film.soundKind === 'pcm' ? text('mhlr') : u32(0), text(isVideo ? 'vide' : 'soun'), new Uint8Array(12), u8(0)),
				box('minf', isVideo ? fullBox('vmhd', 0, 1, new Uint8Array(8)) : fullBox('smhd', 0, 0, new Uint8Array(4)),
					film.soundKind === 'pcm' ? fullBox('hdlr', 0, 0, text('dhlr'), text('url '), new Uint8Array(12), u8(0)) : u8(),
					box('dinf', fullBox('dref', 0, 0, u32(1), fullBox('url ', 0, 1))),
					describeSamples(index, dataStart))));
	}

	function describeMovie(dataStart) {
		const seconds = Math.max(...film.tracks.map((track) => track.length / track.scale));
		return box('moov',
			fullBox('mvhd', 0, 0, u32(0), u32(0), u32(MOVIE_SCALE), u32(Math.round(seconds * MOVIE_SCALE)), u32(0x10000), u16(0x100), new Uint8Array(10), MATRIX, new Uint8Array(24), u32(film.tracks.length + 1)),
			...film.tracks.map((_track, index) => describeTrack(index, dataStart)));
	}

	// The header first, so the film can start before all of it is there.
	function assemble() {
		const isMov = film.soundKind === 'pcm';
		const kind = isMov ? box('ftyp', text('qt  '), u32(0x200), text('qt  ')) : box('ftyp', text('isom'), u32(0x200), text('isom'), text('iso2'), text('avc1'), text('mp41'));
		const headSize = kind.length + describeMovie(0).length + 8;
		const mime = isMov ? 'video/quicktime' : 'video/mp4';
		flush();
		const parts = [kind, describeMovie(headSize), u32(film.size + 8), text('mdat')].concat(film.blobs);
		return new File(parts, film.name + (isMov ? '.mov' : '.mp4'), { type: mime });
	}

	// --- Encoded pieces, in the order they come ---

	function flush() {
		if (film.loose.length > 0) {
			film.blobs.push(new Blob(film.loose));
			film.loose = [];
			film.looseSize = 0;
		}
	}

	function append(index, bytes, count) {
		const track = film.tracks[index];
		if (film.lastTrack === index) {
			track.chunks[track.chunks.length - 1].count += count;
		} else {
			track.chunks.push({ at: film.size, count: count });
		}
		film.lastTrack = index;
		film.size += bytes.length;
		film.loose.push(bytes);
		film.looseSize += bytes.length;
		if (film.looseSize >= BLOB_BYTES) {
			flush();
		}
	}

	function copyOf(chunk) {
		const bytes = new Uint8Array(chunk.byteLength);
		chunk.copyTo(bytes);
		return bytes;
	}

	function bytesOf(buffer) {
		return ArrayBuffer.isView(buffer) ? new Uint8Array(buffer.buffer, buffer.byteOffset, buffer.byteLength).slice() : new Uint8Array(buffer).slice();
	}

	function onVideo(chunk, details) {
		const track = film.tracks[VIDEO];
		const config = details && details.decoderConfig;
		if (config && config.description && !track.setup) {
			track.setup = bytesOf(config.description);
		}
		track.numbers.push(Math.round(chunk.timestamp * film.fps / MICROSEC));
		track.sizes.push(chunk.byteLength);
		if (chunk.type === 'key') {
			track.keys.push(track.sizes.length);
		}
		append(VIDEO, copyOf(chunk), 1);
	}

	function onSound(chunk, details) {
		const track = film.tracks[SOUND];
		const config = details && details.decoderConfig;
		if (config && config.description && !track.setup) {
			track.setup = bytesOf(config.description);
		}
		// AAC packs 1024 samples; Opus says how long a packet is.
		const length = film.soundKind === 'aac' ? 1024 : Math.round((chunk.duration || 20000) * film.soundRate / MICROSEC);
		track.sizes.push(chunk.byteLength);
		track.lengths.push(length);
		track.length += length;
		append(SOUND, copyOf(chunk), 1);
	}

	// When each picture shows, once all are there: an encoder may leave one
	// out (the one before then stays longer) or give them out of order.
	function timeVideo() {
		const track = film.tracks[VIDEO];
		const inOrder = track.numbers.slice().sort((a, b) => a - b);
		track.lengths = inOrder.map((number, index) => (index + 1 < inOrder.length ? inOrder[index + 1] : film.frameCount) - number);
		track.shifts = track.numbers.map((number, index) => number - inOrder[index]);
		track.length = film.frameCount - inOrder[0];
	}

	// --- Encoders ---

	function newTrack(scale) {
		return { scale: scale, length: 0, setup: null, chunks: [], sizes: [], lengths: [], keys: [], numbers: [], shifts: [] };
	}

	function fail(problem) {
		if (api.problem === '') {
			api.problem = String((problem && problem.message) || problem || 'unknown');
		}
		api.state = 'failed';
		close();
	}

	function close() {
		if (!film) {
			return;
		}
		[film.video, film.sound].forEach((encoder) => {
			if (encoder && encoder.state !== 'closed') {
				encoder.close();
			}
		});
		if (film.lock) {
			film.lock.release().catch(() => {});
			film.lock = null;
		}
	}

	async function pickVideo(size) {
		// High, then Main and Baseline, at the lowest level that has room.
		const isLarge = film.width * film.height > 1920 * 1088 || film.fps > 30;
		const level = isLarge ? '33' : '28';
		for (const profile of ['6400', '4d00', '42e0']) {
			const config = { codec: 'avc1.' + profile + level, width: film.width, height: film.height, bitrate: size, framerate: film.fps, avc: { format: 'avc' } };
			if ((await VideoEncoder.isConfigSupported(config)).supported) {
				return config;
			}
		}
		return null;
	}

	async function pickSound() {
		if (typeof AudioEncoder !== 'undefined') {
			for (const [kind, codec] of [['aac', 'mp4a.40.2'], ['opus', 'opus']]) {
				const config = { codec: codec, sampleRate: film.soundRate, numberOfChannels: 2, bitrate: SOUND_BITS_PER_SEC };
				if ((await AudioEncoder.isConfigSupported(config)).supported) {
					return [kind, config];
				}
			}
		}
		return ['pcm', null];
	}

	async function prepare(mine, videoBits) {
		const video = await pickVideo(videoBits);
		const sound = await pickSound();
		if (film !== mine) {
			return;
		}
		if (!video) {
			throw new Error('no H.264 encoder');
		}
		film.video = new VideoEncoder({ output: (chunk, details) => { if (film === mine) { onVideo(chunk, details); } }, error: (error) => { if (film === mine) { fail(error); } } });
		film.video.configure(video);
		film.soundKind = sound[0];
		if (sound[1]) {
			film.sound = new AudioEncoder({ output: (chunk, details) => { if (film === mine) { onSound(chunk, details); } }, error: (error) => { if (film === mine) { fail(error); } } });
			film.sound.configure(sound[1]);
		}
		// A screen that goes dark would stop the page, and the film with it.
		if (navigator.wakeLock) {
			navigator.wakeLock.request('screen').then((lock) => {
				if (film === mine && api.state !== 'done') { film.lock = lock; } else { lock.release(); }
			}).catch(() => {});
		}
		api.state = 'filming';
	}

	const api = {
		// 'idle', 'starting', 'filming', 'finishing', 'done' or 'failed'.
		state: 'idle',
		problem: '',
		file: null,

		start: function (name, width, height, fps, soundRate, videoBits) {
			api.cancel();
			api.state = 'starting';
			film = {
				name: name, width: width, height: height, fps: fps, soundRate: soundRate, soundKind: '', video: null, sound: null, lock: null,
				tracks: [newTrack(fps), newTrack(soundRate)], lastTrack: -1, size: 0, blobs: [], loose: [], looseSize: 0, frameCount: 0, soundCount: 0,
			};
			const mine = film;
			prepare(mine, videoBits).catch((error) => { if (film === mine) { fail(error); } });
		},

		getBacklog: function () {
			return film && film.video ? film.video.encodeQueueSize : 0;
		},

		// `bytes`: an I420 picture. Copied before this returns.
		addFrame: function (bytes) {
			if (api.state !== 'filming') {
				return;
			}
			try {
				const number = film.frameCount;
				const at = (index) => Math.round(index * MICROSEC / film.fps);
				const picture = new VideoFrame(bytes, {
					format: 'I420', codedWidth: film.width, codedHeight: film.height, timestamp: at(number), duration: at(number + 1) - at(number),
					colorSpace: { primaries: 'bt709', transfer: 'bt709', matrix: 'bt709', fullRange: false },
				});
				film.video.encode(picture, { keyFrame: number % (film.fps * KEY_FRAME_SEC) === 0 });
				picture.close();
				film.frameCount += 1;
			} catch (error) {
				fail(error);
			}
		},

		// `bytes`: 16-bit stereo samples. Copied before this returns.
		addSound: function (bytes) {
			if (api.state !== 'filming') {
				return;
			}
			try {
				const count = bytes.length / PCM_FRAME_BYTES;
				if (film.soundKind === 'pcm') {
					film.tracks[SOUND].length += count;
					append(SOUND, bytes.slice(), count);
				} else {
					const data = new AudioData({ format: 's16', sampleRate: film.soundRate, numberOfFrames: count, numberOfChannels: 2, timestamp: Math.round(film.soundCount * MICROSEC / film.soundRate), data: bytes });
					film.sound.encode(data);
					data.close();
				}
				film.soundCount += count;
			} catch (error) {
				fail(error);
			}
		},

		finish: function () {
			if (api.state !== 'filming') {
				return;
			}
			api.state = 'finishing';
			const mine = film;
			Promise.all([film.video.flush(), film.sound ? film.sound.flush() : null]).then(() => {
				if (film !== mine || api.state !== 'finishing') {
					return;
				}
				if (film.tracks[VIDEO].sizes.length === 0 || !film.tracks[VIDEO].setup) {
					throw new Error('the encoder gave no pictures');
				}
				timeVideo();
				api.file = assemble();
				close();
				film = null;
				api.state = 'done';
			}).catch((error) => { if (film === mine) { fail(error); } });
		},

		cancel: function () {
			close();
			film = null;
			api.file = null;
			api.problem = '';
			api.state = 'idle';
		},

		// The phone's own sheet, with "Save Video"; else a download.
		share: function () {
			const file = api.file;
			if (!file) {
				return;
			}
			if (!navigator.canShare || !navigator.canShare({ files: [file] })) {
				api.download();
				return;
			}
			navigator.share({ files: [file] }).catch((error) => {
				if (error.name !== 'AbortError') {
					api.download();
				}
			});
		},

		download: function () {
			if (!api.file) {
				return;
			}
			const link = document.createElement('a');
			link.href = URL.createObjectURL(api.file);
			link.download = api.file.name;
			document.body.appendChild(link);
			link.click();
			link.remove();
			// Safari reads the file after the click.
			setTimeout(() => { URL.revokeObjectURL(link.href); }, 60000);
		},
	};
	return api;
}());
