# Audio

## Purpose

The app's sound: short effects by id, one music loop at a time and beside it
one sound of a place (rain, a market), the user's own sound files, and a mute
switch saved in the settings. It only plays: presentation code calls it
on events, and nothing ever waits for a sound.

## Layer and files

- Layer: presentation (an autoload service).
- Code: `Systems/Audio/audio.gd` (`AudioService`, autoload `Audio`),
  `sound.gd` (`Sound`, static calls), `sound_loop.gd` (`SoundLoop`,
  one bus's loop and the fade to the next), `own_sounds.gd` (`OwnSounds`),
  `sound_data.gd`, `sound_bank.gd`;
  `Tools/make_sfx.gd` (the generator).
- Data: `Data/Audio/sounds.tres` (`SoundBank`), `Assets/Sfx/*.wav`,
  `Assets/Ambience/*.ogg`; the user's files in `user://sounds/`.
- Depends on: `AppSettings` (mute in `user://settings.json`).

## Data

`SoundData`: `id` (`coin`, `music_prep`), `stream`, `volume_db` (-40..6),
`is_music`. The bank has the [stage](stage.md)'s 33 effects (blows, magic,
drums, weather, `coin`, `win`, `lose`, ..., and for its disasters
`fire_crackle`, `earth_rumble`, `water_roar`, `wave_wash` and `wave_crash`,
which swell and fade so that one can follow another), 22 recorded animal
sounds (below), 4 music loops (`music_prep`, `music_battle`, `music_sad`,
`music_tense`) and 10 sounds of places (`amb_rain`, `amb_market`, ...).

All but the sounds of places are 16-bit mono 22050 Hz WAVs, and all but the animals are made by `Tools/make_sfx.gd` from code
(tones, noise, envelopes; effects end with a 6 ms fade, everything is
normalised to -1.9 dBFS). The music loops are 4 s WAVs with a `smpl` loop
chunk, which Godot's importer turns into a forward loop. Sizes: effects
2.2 MB in all, music 1.2 MB. OGG would be smaller but Godot cannot
write it, so the loops are WAV. The files are tracked with Git LFS.

### Recorded animals

Cut, cleaned of noise and levelled from recordings in the public domain
(CC0), so films may use them without a credit; 1.1 MB in all. Their volumes
are in `RECORDED` in `Tools/make_sfx.gd`; [Beasts](beasts.md) says when each
is heard.

| Sounds | Recording |
| --- | --- |
| `horse_neigh`, `tiger_roar`, `wolf_howl` | archive.org `SSE_Library_ANIMALS` (USC, Sunset Editorial) |
| `horse_snort` | archive.org `Red_Library_Animals_Horses_1`, R13-04 |
| `cow_moo`, `buffalo_moo`, `tiger_snarl`, `cat_meow` | archive.org `GOLD_TAPE_12_Animals`, G12-16, G12-16, G12-45, G12-36 |
| `pig_grunt`, `pig_squeal` | archive.org `Red_Library_Animals_Farm`, R01-56, R01-69 |
| `dog_bark`, `dog_snarl`, `dog_whimper` | archive.org `Red_Library_Animals_Dogs`, R01-52, R01-17, R01-13 |
| `rooster_crow`, `hen_cluck`, `hen_squawk`, `duck_quack`, `wing_flap` | archive.org `Red_Library_Animals_Birds`, R01-73, R01-58, R05-05, R30-32, R21-40b |
| `cat_hiss` | archive.org `Designers-Choice-Collection-Animals` (Nicholas A. Judy), CU_Hiss |
| `fox_bark`, `fox_scream`, `heron_croak` | iNaturalist sounds 839122, 1714462, 1977690 |

`tiger_roar` is a lion and `buffalo_moo` the cow played slower: no free
recording of the real ones was found.

### Sounds of places

Loops of 14 to 54 seconds, mono 44.1 kHz Vorbis, -24 dBFS on average, the
end faded into the beginning; 2.8 MB in all. All are cut from recordings on
archive.org in the public domain (CC0). Their volumes are in `AMBIENCES` in
`Tools/make_sfx.gd`.

| Sound | Recording |
| --- | --- |
| `amb_rain`, `amb_storm` | `Red_Library_Nature_Rain`, R30-25, R10-04 |
| `amb_wind` | `SSE_Library_WIND`, "Jim Cook's wind" |
| `amb_stream`, `amb_sea` | `SSE_Library_WATER`, "Gentle river or stream flowing", "Medium surf on a flat beach" |
| `amb_night`, `amb_market` | `Red_Library_Ambience_3`, R28-19 (swamp), R29-36 (a market in Mongolia, with Chinese voices) |
| `amb_forest`, `amb_battle` | `SSE_Library_AMBIENCE`, "Jungle background 1", "Hand to hand battle with yelling and armor" |
| `amb_fire` | `SSE_Library_FIRE`, "Fire burning in cornfield" |

### The user's own files

`OwnSounds` keeps MP3, OGG (Vorbis) and WAV files, up to 200 MB each, in
`user://sounds/<music|ambience|sound>/<name>.<ext>`. The file's name is what a
script calls it by, its id `own.<kind>.<name without marks>`. Each is played as
loud as the app's own of that kind (`LOUDNESS_DB`), measured in 24 places when
it is first played (0.2 s for a song of five minutes). `load_all()` puts the
names into the vocabulary, so the parser, the forms, the library and the MCP
tools know them; it has to run before a script is read, as `Scenes/main.gd`
and the tools do. A name with punctuation, one that is taken, or one the
grammar would read as something else ("mưa 5 giây") is refused. A script
taken to another computer needs the file there too. Files may come in a zip file
(`AssetFiles`, see [Props from files](prop_packs.md)). After an update of the
app, a name the user gave goes before one the new version brings; a file it cannot
use stays on the disk, and `SoundSheet` says why (`OwnSounds.left_out`).

## Behaviour

- Buses `Music` (-10 dB), `Ambience` (-12 dB) and `Sfx` (-3 dB) are created under Master if the
  project has none. Effects use a pool of 8 players;
  `Music` and `Ambience` have a `SoundLoop` each.
- A loop starts at the second it is asked to, so a film played from its middle
  has its music where it would be; the one before it fades out.
- The same id plays again only after 40 ms, and at most 4 voices of one id
  at once; a full pool reuses the oldest voice.
- An unknown id warns once ("Audio: unknown sound id") and plays nothing.
- Web: nothing plays until `unlock()` (the studio calls it on its first
  tap), then the requested music starts. The web export uses Sample
  playback (`audio/general/default_playback_type.web=1`).
- With no sound device (headless runs, CI) nothing is started.
- Mute mutes the Master bus, stops what plays and is saved; the
  studio's transport has the switch.
- While the app is hidden, `AppLifecycle` calls `set_suspended(true)`: the
  Master bus goes silent, every player pauses where it is and nothing new
  starts. `set_suspended(false)` resumes them and gives the bus back the
  player's own mute. This autoload always processes, so the tree's pause
  alone would not silence it (see [App lifecycle](app_lifecycle.md)).
- While `film` is set (one step of a [film export](film_export.md)), what is
  played goes into that film's sound track and not to the speakers.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `Sound.play(id, extra_db := 0.0)` | static | Plays an effect (nothing without the service). |
| `Sound.play_music(id, extra_db := 0.0)` | static | Starts a loop; `&""` stops it. |
| `Sound.play_loop(bus, id, extra_db := 0.0, from_sec := 0.0, fade_sec := 0.0, rise_sec := 0.0)` | static | The same for either bus of `AudioService.LOOP_DB`, from `from_sec` into it; `fade_sec` for the one before to go, `rise_sec` to come. |
| `OwnSounds.load_all()`, `list_entries()`, `keep(kind, name, path)`, `remove(id)` | static | The user's files. `keep` returns what is wrong, in Vietnamese; `remove` moves the file to the system's bin. |
| `Sound.toggle_muted() -> bool`, `Sound.is_muted()`, `Sound.unlock()`, `Sound.is_unlocked()` | static | |
| `AudioService.count_voices(id)`, `get_music_id()`, `get_loop_id(bus)`, `set_bank(bank)`, `set_muted(muted)` | methods | For tests. |
| `AudioService.clock_msec` | property | The milliseconds the cooldown is measured in (`Time.get_ticks_msec`); the test holds it still. |

Presentation code calls `Sound`, not `Audio`: scripts run with `--script`
(the tests) do not know autoload names when they compile.

## How to extend

Add a recipe to `EFFECTS` or `MUSIC` in `Tools/make_sfx.gd` (or an alias to
`ALIASES`) and run it (see [build.md](../build.md)); it rewrites the WAVs
and the bank, aliases included. A recorded WAV
goes in `Assets/Sfx/` and into `RECORDED` with its volume; note its source
and licence above. The loop
of a place is an OGG in `Assets/Ambience/`, imported with `loop` on, with its
volume in `AMBIENCES`, and a word in `ambiences` of
`Data/Screenplay/vocabulary.tres`.

## Tests

`Tests/audio_test.gd`: the bank, looping music, an unknown id
warning once, the cooldown and voice limit (on a clock the test holds, so
a loaded machine cannot break it), the web lock, mute saved and
read back (to a test settings file), two loops at once and their fades.
`Tests/own_sounds_test.gd`: names, files that are none, a restart, a film with
an own song after a jump and as a sound track, the page that takes files in. Nobody has listened to the sounds; the
generator's output was checked by header, length, peak and silence only,
and the recorded ones by spectrogram.

## Known limits

- All but the animals and the places are synthesised placeholders.
- M4A, AAC and FLAC cannot be read; convert them to MP3 first.
- Only one sound of a place at a time.

## iPhone

Safari mutes Web Audio while the iPhone's ring/silent switch is on silent,
and only lets an audio context start from a `touchend` or `click`. The Web
export preset's `html/head_include` holds a small script that:

- sets `navigator.audioSession.type = 'playback'` (Safari 16.4 and later),
  so the app is heard like a video is;
- on older iPhones without that API, loops a silent `<audio>` element from
  the first tap, which moves the page to the playback category too;
- resumes every audio context that is not running on each `touchend`,
  `click` and `keydown` (also after an interruption such as a phone call),
  and plays the silent `<audio>` again if it is paused while the page is
  visible;
- on `visibilitychange` to hidden suspends every audio context it tracks
  and pauses the silent `<audio>`, and resumes both when the page shows
  again; a resume the browser refuses there is retried by the next tap,
  for the contexts and the silent `<audio>` alike.

The speaker button is the mute. None of this has been checked on a
real iPhone from the build machine; it was checked that Chromium still
plays.

## Buses come from the layout file

`default_bus_layout.tres` defines Music, Ambience and Sfx. Do not add buses at run
time for anything that must be heard on the web: with Sample playback a bus
added by `AudioServer.add_bus()` is silent in the browser (the first web
build had no sound at all for this reason). `_ensure_bus()` remains only as
a fallback for runs without the layout. To check a web build, measure the
signal at the audio destination in a browser; counting started sounds is
not enough.
