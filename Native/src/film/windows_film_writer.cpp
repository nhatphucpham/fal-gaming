#include "windows_film_writer.h"

#include <godot_cpp/core/class_db.hpp>

#ifdef WINDOWS_ENABLED

#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>

// The GUIDs are compiled in, so no Media Foundation library is linked.
#include <initguid.h>

#include <codecapi.h>
#include <mfapi.h>
#include <mfidl.h>
#include <mfreadwrite.h>

#include <cstring>

namespace godot {

namespace {

// 192 kbit/s, one of the rates the AAC encoder takes.
constexpr UINT32 SOUND_BYTES_PER_SEC = 24000;
constexpr int SOUND_FRAME_BYTES = 4;
constexpr LONGLONG TICKS_PER_SEC = 10000000;

// Looked up when first asked for: linking them would keep the whole
// extension from loading on a Windows without Media Foundation.
struct MediaFoundation {
	decltype(&::MFStartup) startup = nullptr;
	decltype(&::MFShutdown) shutdown = nullptr;
	decltype(&::MFCreateAttributes) create_attributes = nullptr;
	decltype(&::MFCreateMediaType) create_media_type = nullptr;
	decltype(&::MFCreateMemoryBuffer) create_memory_buffer = nullptr;
	decltype(&::MFCreateSample) create_sample = nullptr;
	decltype(&::MFCreateSinkWriterFromURL) create_sink_writer = nullptr;
	bool is_complete = false;

	MediaFoundation() {
		const HMODULE platform = LoadLibraryExW(L"mfplat.dll", nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
		const HMODULE read_write = LoadLibraryExW(L"mfreadwrite.dll", nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
		is_complete = find(platform, "MFStartup", startup) && find(platform, "MFShutdown", shutdown) && find(platform, "MFCreateAttributes", create_attributes) && find(platform, "MFCreateMediaType", create_media_type) && find(platform, "MFCreateMemoryBuffer", create_memory_buffer) && find(platform, "MFCreateSample", create_sample) && find(read_write, "MFCreateSinkWriterFromURL", create_sink_writer);
	}

	template <typename T>
	static bool find(HMODULE p_library, const char *p_name, T &r_function) {
		r_function = p_library != nullptr ? reinterpret_cast<T>(reinterpret_cast<void *>(GetProcAddress(p_library, p_name))) : nullptr;
		return r_function != nullptr;
	}

	static const MediaFoundation &get() {
		static const MediaFoundation functions;
		return functions;
	}
};

// Owns one COM reference.
template <typename T>
class Held {
public:
	Held() = default;
	Held(const Held &) = delete;
	Held &operator=(const Held &) = delete;
	~Held() { reset(); }
	void reset() {
		if (object != nullptr) {
			object->Release();
			object = nullptr;
		}
	}
	T **receive() {
		reset();
		return &object;
	}
	T *get() const { return object; }
	T *operator->() const { return object; }

private:
	T *object = nullptr;
};

String describe(const char *p_step, HRESULT p_result) {
	return vformat("%s (0x%s)", p_step, String::num_uint64(uint32_t(p_result), 16));
}

} // namespace

struct WindowsFilmWriter::Session {
	Held<IMFSinkWriter> writer;
	DWORD video_stream = 0;
	DWORD sound_stream = 0;
	int fps = 0;
	int sound_rate = 0;
	int64_t frame_bytes = 0;
	int64_t frame_count = 0;
	int64_t sound_count = 0;
	bool is_started = false;

	~Session() {
		writer.reset();
		if (is_started) {
			MediaFoundation::get().shutdown();
		}
	}

	String add_video_stream(int p_width, int p_height, int p_bits_per_sec, int p_quality);
	String add_sound_stream();
	String write(DWORD p_stream, const PackedByteArray &p_bytes, LONGLONG p_start, LONGLONG p_end);
};

String WindowsFilmWriter::Session::add_video_stream(int p_width, int p_height, int p_bits_per_sec, int p_quality) {
	Held<IMFMediaType> encoded;
	Held<IMFMediaType> raw;
	for (Held<IMFMediaType> *type : { &encoded, &raw }) {
		HRESULT result = MediaFoundation::get().create_media_type(type->receive());
		if (FAILED(result)) {
			return describe("no video type", result);
		}
		IMFMediaType *made = type->get();
		made->SetGUID(MF_MT_MAJOR_TYPE, MFMediaType_Video);
		made->SetUINT32(MF_MT_INTERLACE_MODE, MFVideoInterlace_Progressive);
		made->SetUINT32(MF_MT_YUV_MATRIX, MFVideoTransferMatrix_BT709);
		made->SetUINT32(MF_MT_VIDEO_PRIMARIES, MFVideoPrimaries_BT709);
		made->SetUINT32(MF_MT_TRANSFER_FUNCTION, MFVideoTransFunc_709);
		made->SetUINT32(MF_MT_VIDEO_NOMINAL_RANGE, MFNominalRange_16_235);
		made->SetUINT64(MF_MT_FRAME_SIZE, (UINT64(p_width) << 32) | UINT32(p_height));
		made->SetUINT64(MF_MT_FRAME_RATE, (UINT64(fps) << 32) | 1);
		made->SetUINT64(MF_MT_PIXEL_ASPECT_RATIO, (UINT64(1) << 32) | 1);
	}
	encoded->SetGUID(MF_MT_SUBTYPE, MFVideoFormat_H264);
	encoded->SetUINT32(MF_MT_AVG_BITRATE, UINT32(p_bits_per_sec));
	encoded->SetUINT32(MF_MT_MPEG2_PROFILE, eAVEncH264VProfile_High);
	raw->SetGUID(MF_MT_SUBTYPE, MFVideoFormat_I420);
	raw->SetUINT32(MF_MT_DEFAULT_STRIDE, UINT32(p_width));
	HRESULT result = writer->AddStream(encoded.get(), &video_stream);
	if (FAILED(result)) {
		return describe("H.264 stream refused", result);
	}
	if (p_quality > 0) {
		// As good all through, however many bits a busy scene takes.
		Held<IMFAttributes> wishes;
		result = MediaFoundation::get().create_attributes(wishes.receive(), 3);
		if (FAILED(result)) {
			return describe("out of memory", result);
		}
		wishes->SetUINT32(CODECAPI_AVEncCommonRateControlMode, eAVEncCommonRateControlMode_Quality);
		wishes->SetUINT32(CODECAPI_AVEncCommonQuality, UINT32(p_quality));
		// Its most careful work. Asking for CABAC on top of this made files no
		// player could read.
		wishes->SetUINT32(CODECAPI_AVEncCommonQualityVsSpeed, 100);
		if (SUCCEEDED(writer->SetInputMediaType(video_stream, raw.get(), wishes.get()))) {
			return String();
		}
		// An encoder without that control gets the bit rate alone.
	}
	result = writer->SetInputMediaType(video_stream, raw.get(), nullptr);
	return FAILED(result) ? describe("no H.264 encoder for this size", result) : String();
}

String WindowsFilmWriter::Session::add_sound_stream() {
	Held<IMFMediaType> encoded;
	Held<IMFMediaType> raw;
	for (Held<IMFMediaType> *type : { &encoded, &raw }) {
		HRESULT result = MediaFoundation::get().create_media_type(type->receive());
		if (FAILED(result)) {
			return describe("no sound type", result);
		}
		IMFMediaType *made = type->get();
		made->SetGUID(MF_MT_MAJOR_TYPE, MFMediaType_Audio);
		made->SetUINT32(MF_MT_AUDIO_BITS_PER_SAMPLE, 16);
		made->SetUINT32(MF_MT_AUDIO_SAMPLES_PER_SECOND, UINT32(sound_rate));
		made->SetUINT32(MF_MT_AUDIO_NUM_CHANNELS, 2);
	}
	encoded->SetGUID(MF_MT_SUBTYPE, MFAudioFormat_AAC);
	encoded->SetUINT32(MF_MT_AUDIO_AVG_BYTES_PER_SECOND, SOUND_BYTES_PER_SEC);
	raw->SetGUID(MF_MT_SUBTYPE, MFAudioFormat_PCM);
	raw->SetUINT32(MF_MT_AUDIO_BLOCK_ALIGNMENT, SOUND_FRAME_BYTES);
	raw->SetUINT32(MF_MT_AUDIO_AVG_BYTES_PER_SECOND, UINT32(sound_rate) * SOUND_FRAME_BYTES);
	HRESULT result = writer->AddStream(encoded.get(), &sound_stream);
	if (FAILED(result)) {
		return describe("AAC stream refused", result);
	}
	result = writer->SetInputMediaType(sound_stream, raw.get(), nullptr);
	return FAILED(result) ? describe("no AAC encoder", result) : String();
}

String WindowsFilmWriter::Session::write(DWORD p_stream, const PackedByteArray &p_bytes, LONGLONG p_start, LONGLONG p_end) {
	const MediaFoundation &functions = MediaFoundation::get();
	const DWORD size = DWORD(p_bytes.size());
	Held<IMFMediaBuffer> buffer;
	HRESULT result = functions.create_memory_buffer(size, buffer.receive());
	if (FAILED(result)) {
		return describe("out of memory", result);
	}
	BYTE *target = nullptr;
	result = buffer->Lock(&target, nullptr, nullptr);
	if (FAILED(result)) {
		return describe("buffer locked", result);
	}
	std::memcpy(target, p_bytes.ptr(), size);
	buffer->Unlock();
	buffer->SetCurrentLength(size);
	Held<IMFSample> sample;
	result = functions.create_sample(sample.receive());
	if (FAILED(result)) {
		return describe("out of memory", result);
	}
	sample->AddBuffer(buffer.get());
	sample->SetSampleTime(p_start);
	sample->SetSampleDuration(p_end - p_start);
	result = writer->WriteSample(p_stream, sample.get());
	return FAILED(result) ? describe("the encoder stopped", result) : String();
}

bool WindowsFilmWriter::is_available() {
	return MediaFoundation::get().is_complete;
}

String WindowsFilmWriter::open(const String &p_path, int p_width, int p_height, int p_fps, int p_sound_rate, int p_video_bits_per_sec, int p_video_quality) {
	ERR_FAIL_COND_V_MSG(session != nullptr, "already open", "Film: this writer already has a film");
	ERR_FAIL_COND_V_MSG(p_width <= 0 || p_height <= 0 || p_width % 2 != 0 || p_height % 2 != 0 || p_fps <= 0 || p_sound_rate <= 0, "bad size", vformat("Film: cannot write %dx%d at %d fps", p_width, p_height, p_fps));
	const MediaFoundation &functions = MediaFoundation::get();
	if (!functions.is_complete) {
		return "Media Foundation is missing";
	}
	std::unique_ptr<Session> made = std::make_unique<Session>();
	made->fps = p_fps;
	made->sound_rate = p_sound_rate;
	made->frame_bytes = int64_t(p_width) * p_height * 3 / 2;
	HRESULT result = functions.startup(MF_VERSION, MFSTARTUP_LITE);
	if (FAILED(result)) {
		return describe("Media Foundation did not start", result);
	}
	made->is_started = true;
	result = functions.create_sink_writer(reinterpret_cast<LPCWSTR>(p_path.replace("/", "\\").utf16().get_data()), nullptr, nullptr, made->writer.receive());
	if (FAILED(result)) {
		return describe("cannot write the file", result);
	}
	String problem = made->add_video_stream(p_width, p_height, p_video_bits_per_sec, p_video_quality);
	if (problem.is_empty()) {
		problem = made->add_sound_stream();
	}
	if (!problem.is_empty()) {
		return problem;
	}
	result = made->writer->BeginWriting();
	if (FAILED(result)) {
		return describe("the encoder did not start", result);
	}
	session = std::move(made);
	return String();
}

String WindowsFilmWriter::add_frame(const PackedByteArray &p_i420) {
	ERR_FAIL_COND_V_MSG(session == nullptr, "not open", "Film: no film is open");
	ERR_FAIL_COND_V_MSG(p_i420.size() != session->frame_bytes, "bad picture", vformat("Film: a picture has %d bytes, not %d", p_i420.size(), session->frame_bytes));
	const int64_t frame = session->frame_count++;
	return session->write(session->video_stream, p_i420, frame * TICKS_PER_SEC / session->fps, (frame + 1) * TICKS_PER_SEC / session->fps);
}

String WindowsFilmWriter::add_sound(const PackedByteArray &p_samples) {
	ERR_FAIL_COND_V_MSG(session == nullptr, "not open", "Film: no film is open");
	if (p_samples.is_empty()) {
		return String();
	}
	const int64_t first = session->sound_count;
	session->sound_count += p_samples.size() / SOUND_FRAME_BYTES;
	return session->write(session->sound_stream, p_samples, first * TICKS_PER_SEC / session->sound_rate, session->sound_count * TICKS_PER_SEC / session->sound_rate);
}

String WindowsFilmWriter::close() {
	ERR_FAIL_COND_V_MSG(session == nullptr, "not open", "Film: no film is open");
	const HRESULT result = session->writer->Finalize();
	session.reset();
	return FAILED(result) ? describe("the file was not finished", result) : String();
}

#else

namespace godot {

struct WindowsFilmWriter::Session {};

bool WindowsFilmWriter::is_available() {
	return false;
}

String WindowsFilmWriter::open(const String &, int, int, int, int, int, int) {
	return "only on Windows";
}

String WindowsFilmWriter::add_frame(const PackedByteArray &) {
	return "only on Windows";
}

String WindowsFilmWriter::add_sound(const PackedByteArray &) {
	return "only on Windows";
}

String WindowsFilmWriter::close() {
	return "only on Windows";
}

#endif

WindowsFilmWriter::WindowsFilmWriter() = default;
WindowsFilmWriter::~WindowsFilmWriter() = default;

void WindowsFilmWriter::_bind_methods() {
	ClassDB::bind_static_method("WindowsFilmWriter", D_METHOD("is_available"), &WindowsFilmWriter::is_available);
	ClassDB::bind_method(D_METHOD("open", "path", "width", "height", "fps", "sound_rate", "video_bits_per_sec", "video_quality"), &WindowsFilmWriter::open);
	ClassDB::bind_method(D_METHOD("add_frame", "i420"), &WindowsFilmWriter::add_frame);
	ClassDB::bind_method(D_METHOD("add_sound", "samples"), &WindowsFilmWriter::add_sound);
	ClassDB::bind_method(D_METHOD("close"), &WindowsFilmWriter::close);
}

} // namespace godot
