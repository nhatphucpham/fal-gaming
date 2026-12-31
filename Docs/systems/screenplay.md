# Screenplay

## Purpose

Reads a screenplay, a plain Vietnamese text a writer types, into a cast and
a list of cues with a problem for every line it does not understand. It
knows words and voices, not pictures: the performance is
[Stage](stage.md)'s.

## Layer and files

- Layer: bridge.
- Code: `Systems/Screenplay/`. `ScreenplayParser` (lines and commands) with
  `ScreenplayTraits` (a character's traits) makes a `Screenplay` of
  `ScreenplayActor`s and `ScreenplayCue`s; `ScreenplayVocabulary` holds the
  words; `ScreenplayVoices` turns moods and tones into a `VoiceStyle`;
  `ScreenplayCasting` gathers the spoken lines from the `Voice` service;
  `ScreenplayShelf` lists, reads and saves scripts; `ScreenplayWriter` turns a
  cue or a character back into its line, and `ScreenplayDraft` changes a script
  by scenes and steps. `ScreenplayLineMemory` keeps what lines were read as,
  under one cast and vocabulary, since the studio reads the whole script again at
  every change: a line that is one cue is not read twice, except while somebody
  rides, when it depends on the lines before.
- Pages: `Scenes/Studio/` (see [Studio](studio.md)). `ScreenplayBuilder`
  writes a script by choosing, `StepForm`, `ActorForm` and `FilmForm` are its forms,
  `ChoiceSheet` one choice, `ScreenplayEditor` the keyboard.
- Depends on: [Voice](voice.md).

## The format

One thing per line. Capitals do not matter; `#` starts a comment.

```
Tên: Kẻ giữ cửa ải
Khung: dọc
Nhân vật Lan: nữ, kiếm, tóc dài đen, áo đỏ, giọng Mai Anh
Nhân vật Hùng: sói, khiên, to lớn, giọng Thái Sơn trầm

Cảnh: đèo núi, đêm, mưa
Nhạc: căng thẳng
Lan chạy vào từ trái
+ Hùng vào từ phải
Hùng (lạnh lùng): Đường này không đi được.
Lan chém Hùng
Hiệu ứng: sét ở Hùng
Chờ: 1.5
Lời dẫn: Không ai nhớ trận ấy.
```

| Line | Meaning |
| --- | --- |
| `Tên:` | The film's title, also on the poster |
| `Khung:` | `dọc` (9:16, the default), `ngang` (16:9), `vuông` |
| `Nhịp:` | How fast it is acted: `chậm`, `vừa` (the default), `nhanh` (`Screenplay.PACES`) |
| `Phụ đề: tắt` | No subtitles |
| `Hiệu ứng cảm xúc: tắt` | Moods bring no effects (anger mark, sweat, gloom...) by themselves |
| `Mở đầu:`, `Kết:` | A finished video before the first scene, and one after the last: a name of the vocabulary's `intros` or `outros` (`chung` for any film, `Người Nhà Thứ Mười chương 1`), or `không`. Settings of the film, not steps, wherever they are written; what they are is in [Stage](stage.md#intro-and-outro) |
| `Nhân vật <tên>:` | Gender, weapon (`kiếm`, `thương`, `khiên`, `thương khiên`, `khiên sau lưng`, `thương khiên sau lưng`, `cung`, `trượng`, `gậy`, `chổi`, `tay không`), race, build, a face of its own and the hair that goes with it (`mày kiếm`, `mắt phượng`), body (`võ sĩ`, `lực lưỡng`, `thư sinh`, `kiếm khách`, `mập`, `nghèo`, `gầy yếu`, `ăn xin`, `ông lão`, `bà lão`, `người già`, `bé gái`, `bé trai`, `trẻ con`), clothes (`mình trần` or `ở trần` for a grown man, the strong one unless another body is named, `võ phục`, `áo dài`, `áo ngắn`, `áo rách`, `áo vải thô`, `đồ hiện đại`; with `mập` also `tạp dề`, `áo gấm`, `cà sa`), a costume (`áo dài truyền thống`, `áo bà ba`, `áo tứ thân`, `áo nhật bình`, `hán phục`, `long bào`, `quan phục`, `áo tràng`, `võ phục đai đen`, `đồ dạ hành`, `áo sơ mi`, `áo vest`, `áo thun`, `áo hoodie`, `áo măng tô`, `váy liền`, `váy ngắn`, `đầm ngắn`, `đồng phục học sinh`, `áo blouse trắng`, `quân phục`, `đồ thể thao`; `ScreenplayDresses` says who cannot wear which), one thing worn on the face, in the hair, on the ears, round the neck and on the back (`accessories` in the vocabulary, such as `kính râm`, `trâm cài`, `khăn rằn đỏ`, `áo choàng vai`), what blows left on the face before the film (`marks`, such as `sẹo`, `sẹo ngang mắt`, `bầm mắt`), `khăn nho`, `khăn xếp`, `khăn mỏ quạ`, `quấn khăn`, `mũ phú hộ`, `chuỗi hạt`, `tóc`, `áo`, `da`, `mắt`, `mũ`, `râu`, `râu dài`, `giọng <tên giọng> <trầm/cao/chậm/nhanh/già>`; commas between, any order |
| `Nhân vật <tên>: con hổ` | An animal: `con ngựa`, `ngựa trắng`, `ngựa ô`, `con trâu`, `con bò`, `con heo`, `con hổ`, `bạch hổ`, `con mèo`, `con chó`, `chó mực`, `con sói`, `con cáo`, `cáo chín đuôi`, `gà trống`, `gà mái`, `con vịt`, `vịt trắng`, `con cò`. It takes a size and a voice, nothing people wear |
| `Nhân vật <tên>: nữ, kiếm, cưỡi ngựa trắng` | A rider; a spear when no weapon is named |
| `Cảnh:` | A new place, with a time of day, weather and a way in (`chuyển mờ`, the default, `cắt thẳng`, `chớp sáng`). `Cảnh (Gặp nhau): ...` gives it a name only the writer sees |
| `<tên> (<cảm xúc>): <lời>` | A spoken line; `hét` and `thì thầm` change the voice |
| `<tên> <hành động>` | An action, with a target ("chém Hùng"), a place ("ra bên trái") or a time ("trong 2 giây") when it takes one |
| `<tên> trúng mặt`, `trúng bụng`, `trúng lưng`, `bị đánh văng`, `trọng thương` | Right after `Lan chém Hùng`: how `Hùng` takes that blow. Alone: struck by something unseen |
| `<tên> sốc`, `bịt miệng`, `khuỵu xuống`, `đau khổ`, `ôm đầu`, `gào khóc` | Shock and grief; the last four go on until the next action. `(sốc)` and `(tuyệt vọng)` are moods of a line |
| `<tên> tỏ vẻ <cảm xúc>` | Only the face changes, without a word; also `tỏ ra`, `lộ vẻ`, `vẻ mặt`, `nét mặt`, `biểu cảm`. `Lan tỏ vẻ nghi ngờ Hùng` looks at him too. Not for animals |
| `<tên> <hành động> (<cảm xúc>)` | The face that goes with an action: `Lan ngồi xuống (buồn)`, `Lan chém Hùng (căm hận)` |
| `<tên> leo lên tượng`, `leo qua tường`, `chui xuống hầm`, `chui lên` | Climbs the nearest prop that can be climbed so; a prop (`leo lên dê đá`) or a place (`leo qua tường chỗ 60`) names another. Without one it stands there from the scene's beginning. `leo xuống` gets down from a statue |
| `<tên> lên ngựa <tên ngựa>`, `xuống ngựa` | Gets on a horse of the cast (without a name the first that is free, or one nobody has spoken of) and rides it until `xuống ngựa` or the next scene. A horse with a rider does nothing by itself |
| `<tên> đưa <món đồ> cho <tên>`, `giật lấy`, `nhặt lên`, `đặt xuống`, `cất vào áo`, `rút từ trong áo`, `gạt đổ`, `cạy`, `đóng cửa` | Does it to the thing named, `Lan nhặt lên quyển sách`, or without a name to what is in the hands or nearest. Walks up to a thing that stands elsewhere |
| `<tên> xé một tờ`, `gấp nhỏ`, `xé giấy` | Tears a leaf out, folds it to a note, or tears it to pieces. Without paper in the hands there is some |
| `<tên> nắm tay <tên>` | They stand hand in hand until one of them does something else |
| `<tên> cõng <tên>`, `đang cõng`, `thả xuống` | Takes somebody on the back and walks and talks with them there; `đang cõng` begins a scene so |
| `<tên> tụt dây`, `bám dây`, `cứa dây`, `bám đá leo`, `ôm chặt`, `được nâng lên lưng` | High up: the rope comes along, a rock or a beast's neck is a prop |
| `<tên> bị kéo lê`, `bị rễ quấn chân lôi đi`, with `chỗ <số>` | Dragged by the leg to that place |
| `<tên> quay sang trái`, `quay sang phải` | Looks to that side of the picture, also `xoay trái`, and goes on with what they do. They stay so, whoever speaks, until they go somewhere or turn to somebody. `quay ra trước`, `quay lưng` and `quay lại` turn them to us, away and to the side again |
| `<tên> đứng sẵn bên trái` | There since the scene began, without coming in |
| `chỗ -30` | After "đứng sẵn", "vào", "đi tới" and the like, and after a blow or "bị đánh văng" (where they strike from, where they land): an exact place, -110 (left) to 110 (right), 0 the middle. A figure is about 60 tall. The studio writes it when a character is dragged |
| `<tên> tung <chiêu> vào <tên>` | One of the five skills |
| `<tên> tung chưởng <hệ> vào <tên>`, `niệm phép <hệ> vào <tên>` | Force out of the palm, or down from the sky, made of `lửa`, `băng`, `sét`, `gió`, `nước`, `đất`, `độc`, `ánh sáng` or `bóng tối`; without one it is bare force. `tung hỏa chưởng` works too |
| `Hiệu ứng:` | An effect, `ở <tên>` or `ở bên trái`, `màu <màu>` and `trong <số> giây`: `Hiệu ứng: lửa màu xanh ở Lan trong 3 giây`. Eyes (`mắt quỷ`, `mắt lửa`...; back with `mắt thường`) and `tan thành tro` need a character |
| `Hiệu ứng: bầm mắt ở <tên>`, `<tên> bị bầm mắt` | A mark on the face (`marks`): `nổi bướu`, `u đầu`, `sưng má`, `bầm mắt`, `bầm má`, `in dấu tay`, `rách môi`, `chảy máu mũi`, `đầu chảy máu`, `rách má`, `trầy má`, `sẹo`, `sẹo ngang mắt`, `dán băng`; growths: `bướu sau tai` (with a grain like wood), `bướu thái dương` (as large as an orange, on the side we see) and `bướu thái dương trái` (on their own left, so out of sight when they look right). `<tên> rụng bướu` lets growths drop to the ground and leaves sore, creased skin. Marks add up and stay from scene to scene until `<tên> hết vết thương`; those of the cast line stay for good. A blow leaves none by itself |
| `Hiệu ứng: cháy nhà`, `cháy rừng`, `thủy triều dâng`, `lũ`, `sóng thần`, `động đất`, `núi sập` | A disaster for the whole place, also written `Thảm họa:`. `trong 6 giây` is how long until it is at its worst, `ở bên trái` where it comes from. It goes on until the scene ends or `Hiệu ứng: lắng xuống` (`lửa tắt`, `nước rút`), and makes the crowd run |
| `Hiệu ứng: rễ cây trồi lên` | A disaster too, and it kills: roots break out of the ground and take the grown people of the crowd one by one (children get away). A hollow tree stands there from the beginning, or where `Đạo cụ: Ông Rỗng chỗ -30` puts it. `Hiệu ứng: rễ quấn chết ở <tên>` kills one character, who falls and stays down |
| `Đám đông:` | Small people in the background, near and far: how many (up to 40), who (`dân làng`, `lính`, `trẻ con`, `người thành phố`) and what they do (`đi lại`, `đi ngang qua`, `đứng xem`, `chạy loạn`, `chạy trốn`, `tản đi`), each of which may be left out: `Đám đông: 20 dân làng đi lại`, later `Đám đông: chạy trốn` |
| `Đàn thú:` | The same for animals: any animal (`Đàn thú: 8 con nai gặm cỏ`, `12 con ngựa chạy trốn`) or a mixed herd (`thú rừng`, `hươu nai`, `gia súc`, `gia cầm`). `Đàn thú: 6 con cò bay qua` is a flock in the sky. People, a herd and a flock can be on stage together; without a name it means the animals that are there |
| `Đạo cụ:` | A thing of the prop store: `Đạo cụ: cây đàn chỗ -30` puts it on the ground, `... bình lưu ly trên ban thờ` on another one, `... cây đàn ở Lan` in her hands (`trên tay`, `trong lòng`, `sau lưng` say how). One that is there already moves; `thêm` puts one more, `cất` takes it away, `mở` and `đóng` open and shut what has a lid or a door. `màu <màu>` colours it. Gone when the scene changes. See [Props](props.md) |
| `Nhạc:`, `Âm thanh nền:`, `Âm thanh:` | Music, the sound of a place beside it (`mưa`, `gió`, `chợ`, `đêm khuya`...) and short sounds. The first two repeat, through scenes too, until `tắt` or another; `, nhỏ` or `, to` after it sets how loud. The user's own files are called by their names ([Audio](audio.md)) |
| `Máy quay:` | A shot (`toàn cảnh`, `trung cảnh`, `cận`, `cận mặt`, `cận mắt`, `bầu trời`, `giữ khung`) of a character, or `cận đạo cụ <đạo cụ>`, and in any order: from where (`từ trước mặt`, `sau lưng`, `góc chếch`, `trên cao`, `trên trời`, `dưới lên`), a move (`đẩy vào`, `kéo ra`, `lia trái`, `lia phải`, `ngước lên`, `hạ xuống`, `đi theo`, `lướt tới`, `cầm tay`), `trong <số> giây` for the move, `cắt thẳng`, `phóng 1.3` (times as close), `lệch 10 -5` (hundredths of the frame, right and down). It stays until the next one; `tự động` lets the engine film |
| `<tên> đi dọc đường`, `chạy dọc đường` | A long walk the camera goes along with, `sang trái` to the left. Written again after a `Máy quay:` line it goes on, seen from the new angle |
| `Chữ:` | A title card |
| `Lời dẫn:` | The narrator (Thiện Minh, or `(giọng ...)`) |
| `Chờ:` | Seconds of nothing |
| `+` before a line | Happens together with the line before it |
| `+1.5` before a line | Starts 1.5 seconds after the line before it does (no space after the `+`). The studio writes it when a step is dragged on the timeline |

`ScreenplayMounts` knows who rides whom by now: the parser asks it what
somebody can do, `StageTimeline` whom to show.

## Writing without the grammar

"Kịch bản" opens `ScreenplayBuilder`: the film, its cast, and its scenes in
the order they are shown, one of them open with its steps. Each step is a line
said, an action, narration, a sound, music, a background
sound, a camera move, an effect, a title
card or a pause. A form asks for its parts and a small stage above performs it.
Steps and scenes are moved with arrows, copied, removed, and undone. "Dạng chữ"
shows the text itself, to paste or copy a whole script.

The text is the only truth. `ScreenplayDraft` finds scenes and steps in the
lines and changes nothing but the lines asked for, so comments, blank lines
and mistakes stay. `ScreenplayWriter` keeps the writer's own word where it
still means the same. A line the parser does not understand is shown with
its problem and opens as text.

Scripts also come from templates and from JSON, written by hand or by an AI
agent: see [Screenplays for agents](screenplay_agents.md).

A camera line is read and written by `ScreenplayCameraWords`, so the parser,
the writer and the form agree on its parts.

## Data

`Data/Screenplay/vocabulary.tres` (`ScreenplayVocabulary`): one dictionary
per kind of word, from a phrase to a stable id (`"chém liên hoàn"` to
`act.combo`) or a colour. Several phrases may share an id; the first is the
one shown in messages.

Scripts are `.txt` files: samples in `res://Screenplays/` (exported through
`include_filter`), the writer's in `user://screenplays/`. A saved script
hides the sample of the same name.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `ScreenplayParser.parse(source: String) -> Screenplay` | static method | Never fails; what it did not understand is in `problems` ("Dòng 5: ...", in Vietnamese, for the writer) |
| `Screenplay.is_valid() -> bool` | method | No problems and at least one cue |
| `Screenplay.problem_lines` | member | The line of each problem |
| `ScreenplayWriter.write_cue(cue, original)`, `write_actor(actor, original)` | static methods | A line that reads back the same |
| `ScreenplayDraft.new(source)` | class | `scenes`, `problems`, `add_line`, `set_line`, `move_step`, `move_scene`, `copy_scene`, `set_actor` (renames everywhere), `undo`, signal `changed` |
| `ScreenplayCasting.pick_request(cue, service, buys := false)`, `list_unbought(screenplay, service)`, `count_characters(requests)` | static methods | An ElevenLabs line ([Voice](voice.md)) as it is when bought or to be bought, else read by its stand-in; those still to buy, and what they cost |
| `ScreenplayCasting.gather(screenplay, service, on_progress := Callable(), buys := false) -> Dictionary` | static coroutine | Cue to `AudioStream`; a line that cannot be voiced is missing. `on_progress(done, count)` is told while it waits |
| `ScreenplayShelf.list_files/read/save/make_new_name` | static methods | The scripts on this device |

## How to extend

- A synonym: a line in `vocabulary.tres`.
- An action, effect, place, weather or mood: the phrase and an id in
  `vocabulary.tres`, and what it looks like in the stage's table
  (see [Stage](stage.md)). `Tests/screenplay_test.gd` fails when an id has
  nothing behind it. Whatever makes a line depend on lines before it, other
  than the cast, must keep it out of the memory (`ScreenplayParser._recall_line`).
- A new action also goes into a group of `StudioChoices.ACTION_GROUPS`, an
  effect or mark into one of `EFFECT_GROUPS`, so that the form offers it (`Tests/screenplay_draft_test.gd` fails until it does).
- A command: an id in `commands` and a handler in `ScreenplayParser._commands`.
- A voice of the service: its name in `voices`, exactly as `GET /v1/voices`
  gives it, ending included (`Thảo Vy-emotions`): the service refuses a line in
  a voice it does not know. Any other name may be written by hand. An
  ElevenLabs voice also needs a stand-in in `ScreenplayVoices.STAND_INS`
  (`Tests/film_voices_test.gd` fails until it has one).
- Baked voices of a sample (needed on the web, which cannot reach the
  service): copy the line's file from `user://voice_cache/` to
  `Assets/Voice/` and import it with `compress/mode=0`, so that the mouth
  can follow it. Changing the line's text, voice or mood changes its key.

## Tests

`Tests/screenplay_test.gd`: every kind of line, problems and their line
numbers, the timeline, every word of the vocabulary, every shipped script,
saving, a performance of every action and effect, and the studio.

`Tests/screenplay_draft_test.gd`: every word written and read back, characters
too, scenes and steps moved, copied, removed and undone, a new name used
everywhere, every form, and a film written from nothing through the pages.

## Known limits

- Vietnamese only.
- A child (`bé gái`, `trẻ con`...) with a weapon, or told to fight, is a problem
  for the writer (`ScreenplayParser.VIOLENT_ACTIONS`).
- Animals and riders do only what `ScreenplayBeasts` lists; anything else is a
  problem for the writer ("Hổ là con vật nên không ...").
- No branches, variables or loops: a film is one line of time.
- In the forms a step is moved within its scene only; across scenes, on the
  timeline or as text.
- The web plays only baked voices; other lines move the mouth in silence.
