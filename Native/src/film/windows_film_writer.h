#pragma once

#include <cstdint>
#include <memory>

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>

namespace godot {

// Writes an MP4 (H.264 and AAC) with Media Foundation, the encoders that
// come with Windows, so a player installs nothing. On other systems, and on
// a Windows without them (the N editions), is_available() is false.
// Each call returns "" or what went wrong.
class WindowsFilmWriter : public RefCounted {
	GDCLASS(WindowsFilmWriter, RefCounted)

public:
	static bool is_available();

	// The sound is 16-bit stereo at `sound_rate` (44100 or 48000). A
	// `video_quality` of 1 to 100 is held all through the film, at whatever
	// size that takes; 0, or an encoder without it, aims at the bit rate.
	String open(const String &p_path, int p_width, int p_height, int p_fps, int p_sound_rate, int p_video_bits_per_sec, int p_video_quality);
	// The next picture, as FilmTools::to_i420() makes it.
	String add_frame(const PackedByteArray &p_i420);
	String add_sound(const PackedByteArray &p_samples);
	// Finishes the file. Without it, letting go leaves a broken file.
	String close();

	WindowsFilmWriter();
	~WindowsFilmWriter();

protected:
	static void _bind_methods();

private:
	struct Session;
	std::unique_ptr<Session> session;
};

} // namespace godot
