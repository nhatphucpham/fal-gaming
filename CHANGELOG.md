# Changelog

Changes a player or tester would notice, newest first. Add an entry under
`Unreleased` in the same pull request as the change (see
`Docs/conventions.md`, section 8).
Group entries under `Added`, `Changed`, `Fixed` or `Removed`.

## Unreleased

### Added

- Films: "Đạo cụ: mở cửa khóa" and "đóng cửa khóa": the bar with its lock comes off
  and leans on the wall, the two leaves swing inwards, and the other way round.
  Scripts that did so were refused before. The house round it is drawn anew: a tiled
  roof, barred windows, timber posts, old plaster on a stone footing.
- Films: 34 new actions for people of every body. With things: "Lan đưa quyển sách
  cho Hùng", "giật lấy", "nhặt lên", "đặt xuống", "cất vào áo", "rút từ trong áo",
  "gạt đổ", "cạy", "xé một tờ", "gấp nhỏ", "xé giấy"; the thing goes along with the
  hands. At a door: "gõ cửa", "đập cửa", "đóng cửa". "Lan nắm tay Hùng", "vạch lên
  bàn", "sờ thái dương". On a rope and up high: "tụt dây", "bám dây", "cứa dây",
  "bám đá leo", "ôm chặt", "nằm trên lưng". Hurt: "bị cắn vào chân", "bị kéo lê",
  "băng vết thương", "đi khập khiễng", "bò".
- Films: "Lộc cõng Khiêm": one takes the other on the back, walks and talks with
  them there, and "thả xuống" sets them down. "Duệ bị rễ quấn chân lôi đi": roots
  wind round the leg and drag him away.
- A new prop, "mảnh giấy": a leaf torn out of a book, which can be folded.

- Many props and sounds at once: drop any number of `.falasset`, MP3, OGG and WAV
  files on the window, or a zip file with them, or choose them together. Several
  props come to one page with a picture of each, and "Chốt cả" takes them all in;
  those that cannot be say why.
- What you took in stays after an update of the app, also when the new version has
  a prop or sound of the same name: yours is used. One that the new version cannot
  read is named on the page "Thêm đồ vật" or "Thêm nhạc, âm thanh".
- Films: thin smoke, "Hiệu ứng: khói mỏng ở Lan" (also "làn khói", "khói ngải",
  "khói hương"): a few pale threads that rise from what Lan holds, such as a bunch of
  moxa, and hide nobody. "Khói" stays the thick cloud it was.
- Films: people die, faint, are thirsty and are hungry, each in a way of their own,
  whatever their body and weapon. "Lan chết" (also "chết gục", "tắt thở", "qua
  đời", "hy sinh"): staggers, sinks down, falls on the back, and the hand reaches
  up once more. "Lan xỉu" ("ngất", "bất tỉnh"): turns dizzy and falls face down, still
  breathing. "Lan khát" ("khát nước", "khô cổ"): pants, wipes the brow, holds the
  throat and asks for water. "Lan đói" ("đói bụng"): rubs a belly that cramps.
- Films: blows can be seen on a face. 14 marks: a lump on the brow or the head,
  a swollen cheek, a black eye, a bruise, the print of a hand, a split lip, a
  bleeding nose or head, a cut, a scrape, two scars and a plaster. In a script
  "Hùng bị bầm mắt" or "Hiệu ứng: u đầu ở Hùng", in the library under "Vết trên
  mặt"; they stay for the rest of the film until "Hùng hết vết thương". Someone
  may also have them from the start: "Nhân vật Hùng: nam, sẹo".
  Growths too: "bướu sau tai", "bướu thái dương", "bướu thái dương trái", which
  drop to the ground with "Hùng rụng bướu" and leave red, creased skin.
- On Windows the studio says when a newer version is out: a yellow button at the top
  ("Có bản 0.4.0") opens a page with what is new, and "Cập nhật ngay" downloads it, closes
  the app, installs it and opens it again. "Cài đặt" shows the version and can look
  for a newer one at once. The first version with this still has to be installed by hand.
- Films: your own music and sounds. "Thêm nhạc, âm thanh" above the sounds of
  the library, or MP3, OGG and WAV files dropped on the window: give each a name
  and say whether it is music, a background sound or a short one. It is then in
  the library, in scripts ("Nhạc: đàn tranh") and in exported films, as loud as
  the app's own.
- Films: "Âm thanh nền", the sound of a place that goes on beside the music:
  rain, a storm, wind, a stream, the sea, night, a forest, a market, fire, a
  battle. In the library, the timeline, scripts ("Âm thanh nền: mưa, nhỏ") and
  JSON (`"ambience"`).
- An intro and an outro for every film: `"intro": "chung", "outro": "chung"`
  in JSON, "Mở đầu: chung" and "Kết: chung" in a script, or "chung" on the
  film's page. They name no story and no chapter, and there is one for each
  shape of film: wide, tall and square. `true` now means these; for those of
  "Người Nhà Thứ Mười", chapter 1, give the name. Not in the web and Android
  versions.
- Films: roots that kill. "Hiệu ứng: rễ cây trồi lên" makes roots break out of
  the ground all over the place and drag down the crowd one by one, before a
  hollow old tree with a red cloth round it; "Hiệu ứng: rễ quấn chết ở Lan"
  kills one character. The tree is in the prop store too: "Đạo cụ: Ông Rỗng".
- "Xuất phim" can make films in 4K and 2K, drawn as finely as the smaller ones,
  and at 60 frames a second, for smoother fights. On a computer only.
- Two leading characters among the samples, Hoài Nhân and Lạc Duyên, each with
  a face and hair of their own that stay the same in any clothes: "mày kiếm"
  (sword-shaped brows, steel-blue eyes, tied black hair with one grey lock)
  and "mắt phượng" (narrow rising amber eyes, thin brows, a high tail of dark
  red-brown hair). Any character can have them, in a script
  or on the page that changes one. New hairstyles: "tóc đuôi phượng" and "tóc
  sói". They are drawn finer than the others: taller, slimmer bodies, faces of
  their own from the front, half turned and in profile, hands with fingers, hair in
  strands, and collars that go round the neck in every costume.
- Films: a character can be turned to the left or right. "Hướng nhìn" in the
  panel on the right has "Trái", "Phải", "Trước" and "Sau", the tools over the
  picture a button that turns them round, and a script "Lan quay sang trái".
  They stay so, whoever speaks, until they go somewhere or turn to somebody.
- Films: an intro and an outro. A JSON script with `"intro"` and `"outro"` (a name,
  or `true`), or a script with "Mở đầu:" and "Kết:", plays a finished video with
  its voice before the first scene and after the last, in the studio and in the
  exported film. They are chosen on the film's page too. The first two are for
  "Người Nhà Thứ Mười", chapter 1. Not in the web and Android versions.
- Five voices of ElevenLabs, which act: "Thảo Vy-emotions" (a woman of 25, southern),
  "Thu Hà-emotions" (a woman of 48, northern), "Bà Thơm-emotions" (an old woman,
  northern), "Gia Huy-emotions" (a man of 32, northern) and "Ông Tư-emotions"
  (an old man, southern). They whisper, cry or shout as the line's mood says.
  They cost credits, so other voices read their lines until the words are final:
  then choose "Đọc thật" in "Xuất phim", which says how many characters it takes
  and how many the month has left. A line read once is kept. This needs the
  environment variable `VIENEU_STUDIO_KEY` on the computer.
- The library has a tab "Đồ vật" with every prop, which were at the end of
  "Hiệu ứng" before: those you added first, then what can be carried, then
  what stands in a place. "Thêm đồ vật" on top takes a prop from a file and
  lists those you added; a new one is shown there at once.
- Films: a character can hold out, play or hold up what they have, and lower
  it again: "Đạo cụ: đưa ra cuộn giấy ở Lan", "Đạo cụ: gảy cây đàn ở Hùng",
  "Đạo cụ: thu về cuộn giấy ở Lan".
- Films: people lie down on their back: "Lan nằm ngửa" (also "nằm", "nằm xuống",
  "nằm nghỉ"), and stay so until they get up. Only animals could before.
- 23 costumes for characters: Vietnamese ("áo dài truyền thống", "áo bà ba",
  "áo tứ thân", "áo nhật bình", "áo tràng"), of the court and of martial arts
  ("hán phục", "long bào", "quan phục", "võ phục đai đen", "đồ dạ hành") and of
  today ("áo sơ mi", "áo vest", "áo thun", "áo hoodie", "áo măng tô", "váy
  liền", "đồng phục học sinh", "áo blouse trắng", "quân phục", "đồ thể thao"). Children, the
  old, the stout and the poor wear them too. Two short ones are for grown women:
  "váy ngắn" is a pleated skirt with a blouse, "đầm ngắn" a dress in one piece.
  "Ở trần" is now for a grown man of any body.
- 15 hairstyles: braids, twin tails, curls, an afro, a side parting, a mohawk,
  coils, low and double buns, a palace style, a queue and more.
- An emperor's dress: "long bào" with dragons in rounds, a jade belt and the sea at
  its hem, and "mũ bình thiên" (also "mũ vua", "mũ miện") with strings of beads, which a man
  in that robe wears unasked.
- 8 more hats: baseball cap, knitted cap, straw hat, fedora, an official's hat, "nón
  quai thao", "khăn mấn" and a wreath of flowers.
- 17 things to wear: glasses, masks, hairpins, earrings, headphones, scarves,
  necklaces, a cape and more, each in a colour of your choice. All of these are
  on the page that changes a character and can be written in a script.

### Changed

- Films made by an agent are made in the background, on Windows without the small
  grey window. "Xuất phim" in the app shows such a film and how far it is, and can stop it.
- One film at a time on a computer, also with the app open twice: the second one is told
  which film is being made and goes on when it is done. Before, two could spoil each
  other's file.
- Closing the app or going back while a film is made asks first, "Quay tiếp" or
  "Dừng, bỏ phim". So does the window of a film made by a command, which now says what it is.
- Films: "chết" is no longer the quick fall of a fight, which "ngã" and "gục ngã"
  still are.
- Films: "hồi ức" (a memory) is drawn anew. Warm, faded colours in which people
  stay easy to tell apart, soft light at the rim instead of a white ring, drifting dust
  instead of square specks and scratches. It comes and goes through a wash of
  light.
- Exported films keep the same quality in busy scenes (fights, rain, fire) as in
  still ones, and colours no longer sit half a pixel off their outlines.
- Exported films move evenly: about once a second a character used to stand still
  for one picture.
- The glow round the sun and the moon is smooth, without rings.
- Films made with `Tools/render_screenplay.py` have the right colours in players
  that take every HD film to be BT.709.
- Films: a character who vanishes ("biến mất", "tan biến", "dịch chuyển", "tan
  thành tro", "hóa tro") does so without a sound. The picture is the same.
- Studio: after a change, or a jump to another moment, the picture is there
  three to four times as fast, and the app no longer stands still for up to
  half a second just before. Dragging along the ruler is as much smoother.
- Films: a scholar with a sword ("kiếm khách") stands lower on guard and draws
  into the cut, level and straight from the scabbard, with one hand round the
  waist. His sword is longer, his free hand stays closed and his critical
  blow is faster and stirs up wind and ink.
- Films: subtitles are about a fifth smaller, and the speaker's name is right
  above the words.
- People, animals and props are drawn with very fine outlines, a quarter as
  thick as before, close up as well as from afar. Shoulders, sleeves and round
  things are smoother in close-ups, the hems of old people's sleeves lie on the
  sleeve, and a little girl's ribbon hangs from her bun when she is half turned.
- Films: each of the thirteen props that can be held has its own way of being
  held, with real hands round it, from every side and from above. Whoever has
  a weapon or a cane holds it in the other hand. Whoever points or wipes their
  tears does so with a free hand, and who falls drops what they had.
- "mũ vương miện" is of gold with pearls, whatever the clothes are.
- Women's skirts seen from behind cover the seat when the woman sits.
- Films: an angry character goes red in the face, with one or two small veins,
  instead of breathing out white smoke or giving off heat.
- Making a video is faster on a computer with a graphics card: about two and a
  half times on the one tried, with the same picture.
- Films: people and animals in the background stand and walk all over the
  ground instead of in one row: the farther, the smaller, greyer and darker. The
  ground of every place reaches farther back for them, and what stands behind
  it is a little higher in the picture.
- "quỳ" and "quỳ xuống" go down on both knees, with a calm face. For one knee,
  as before, write "quỳ một gối" or "khuỵu một gối".
- The web page <https://nhatphucpham.github.io/fal-gaming/> is now the guide to
  writing screenplays as JSON, with every word the studio knows and the
  templates: give its link to an AI, then paste the answer into "Nhập JSON". The
  studio no longer runs there; use the Windows app.

### Removed

- The games ("Trò chơi": the auto battle, "Chiến Dịch" and the sandbox) are
  gone. The app is the film studio only, and smaller to download.

### Fixed

- Films: someone afraid no longer has a puff of smoke floating beside the head.
  The face goes purple from the brow down instead, with thin lines hanging from
  the hair, at times with a drop of sweat on the temple or shivers. From behind
  there are only shivers.
- Films: nobody is flat behind any more when seen from the side. The buttocks show
  under every dress, on every body, standing, walking and running; robes and skirts
  go round them and stay closed. Before, only the scholar's gown did a little.
- Films: who is carried on somebody's back lies close to it with the legs round the
  waist, and the bearer's arms hold the thighs. On an old man's bent back they used to
  squat high up in the air. The two no longer shake against each other.
- Films: actions that go on and on no longer jump each time they begin again: "cõng",
  "ôm chặt", "đói lả", "khát", "gào khóc", "đau khổ", "ăn" and a swordsman's guard.
- Films: whoever walks or runs out of the scene goes on looking where they go and is
  gone only once they are out of the picture. They used to turn back to the others
  for a moment, or run the last stretch backwards, and the camera went along, so that
  they vanished in the middle of it. The same for a walk with "biến mất" at its end.
- Films: stopping an export never touches another one, however alike their names;
  a film gets its name when it is done, and none is written over. Closing the app
  while a done film waits for its name keeps the film.

- Films on Windows: two windows can export the same screenplay at once; the second
  used to stop with "cannot write the file". A film that is done is no longer lost
  with "cannot name the film" when another program is reading it: the app tries
  again, then copies it. A failed export gives the reason instead of advising 720p.

- Films: scholars and swordsmen in a gown or tunic have a behind when seen from the
  side: standing, walking, bowing, kneeling, crawling and climbing. Sitting down it
  no longer swells at once, for everyone in a gown or skirt.

- Looking for a newer version of the app no longer fails with "Xem lại mạng" on a
  working network: it does not depend on GitHub's 60 answers an hour any more. When
  GitHub does refuse, the page says so with the code and offers the download page.
- Films made with `Tools/export_film.gd` (and so by an agent's `export_film`): people
  with a torch strike, sweep, guard and look around with it again instead of standing still.
- Films: a spear, cane or staff on the ground beside someone who lies down is seen
  in its whole length from the front and from behind.
- Films: who lies down with a shield no longer puts the arm and the weapon into the ground.
- Films: the body of a stout man no longer splits when he lies on the ground, and
  his belly is pressed flat when he lies on it.
- Films: close-ups of someone who lies on the ground show their head, no longer the
  hips, and a shot of several people keeps that head in the picture.
- Films: who sits down uses the table and the stool that stand there. A second
  table no longer appears in the first, none is added when somebody sits down
  again, two people share one, and coins, a coat or a lamp stay on it. A table
  and a stool are brought only where there are none.
- Films: things nobody holds look right from the front and from behind. What is
  farther away is hidden by the people before it, tables, mats, coats and
  footprints run into the picture, and trees, altars, statues, doors, walls and
  cellars, which used to vanish, stand beside the way with a front and a back.
- Films: a thing put at the edge of a table no longer hangs over it.
- Films: actions look right when filmed from the front. Hands come to the
  face, the chest and each other instead of hanging beside the body; people
  who sit, kneel, crouch or beg have thighs, knees and feet; who falls,
  faints, bows to the ground, wails or crouches is seen from a little above,
  so that back, hips and knees show; heads nod, shake and bow; a writer's desk
  and a tea table stand before whoever uses them; a drawn sword and a bow no
  longer vanish.
- Films: gowns and skirts cover the seat of whoever sits, begs or crouches;
  a scholar's ended at the belt. A knee no longer goes through the ground.
- Films: somebody who has turned to us keeps facing us while they laugh, cry,
  sit, eat, read or make another gesture, and no longer turns sideways first.
  Fights, climbs and gestures made to somebody else still go sideways. On the
  page of characters more actions can be seen from the front.
- Music goes on where it was after a pause or a jump in a film, where it used to
  start over.
- Props seen from the front: a scroll or a bunch of moxa that is handed over
  stands in the fist and no longer floats across the chest, the tray, the bowl
  of rice and the book are held by real hands, a folded coat lies on the palms,
  a vase no longer hides the chin and wide sleeves no longer hide what lies on
  the arms. From above, the forearms are under what they carry.
- Studio: in the panel on the right, the choice tapped is lit at once and a
  list closes once something is picked from it. Before, the old choice stayed
  lit as if the tap had done nothing.
- Studio: "dùng" and "thôi dùng" of a prop work with nobody chosen under "Ai
  cầm": whoever had the prop last is chosen, or somebody of the scene. Before,
  the step was refused.
- Studio: a step that needs a second choice is no longer refused before it can
  be made. "cận đạo cụ" takes the prop used last in the scene, an effect on
  somebody who did something last, and an action that does not suit the
  character chosen under "Ai" gives way to one that does.
- Films: seen half turned, people no longer jerk when they walk or run. Their
  feet keep up with the ground, the far arm stays on its side of the body, and
  the near foot stands a little lower than the far one.
- Studio: changing a film no longer freezes the app until the scene has been
  performed again. The script and the timeline change at once, the next change
  or play can follow immediately, and the picture catches up, several times
  sooner than before in a long scene.
- Films made with the app's window minimized no longer flash one wrong picture at
  every camera cut, with people and props out of place.
- Films: what a character changes from their back to their arms no longer flies
  past them, who walks in has their prop from the first step on, and a lute on
  the back leans away from the head instead of going through it. Who has turned
  their back to us prays so, and takes things from an altar in front of them.
- A woman's side lock hangs beside her face again instead of floating above her
  head.
- The web page no longer goes back to an older version for a while when two
  changes are merged shortly after one another.
- The studio takes much less memory, most of all in the browser: the forest,
  the library's pictures, the page for picking a character and films with
  crowds no longer fill it up and hold on to it. The forest also opens
  faster and is not painted again when the film is looked at elsewhere.
- A film opens at once instead of staying empty until all its voices have
  been fetched, which could take minutes.
- After its voices had come, and in a finished video, a blow no longer lands
  twice at the same moment.
- A character can be dragged in the middle of a blow or a fall, and the film
  stays there. Before, they walked to the place after it.
- Whoever reads holds the book in both hands, turned to their own eyes, and
  looks down at it. Before, it was pressed against the face.

### Added

- Films: people climb. "leo lên tượng" sits a child or a grown-up astride a
  stone elephant ("leo xuống" gets them down), "leo qua tường" goes over a
  wall, "chui xuống hầm" and "chui lên" down into a cellar and out of it. What
  is climbed is the nearest such prop; without one it stands there from the
  beginning of the scene.
- Films: "lên ngựa" and "xuống ngựa". Whoever gets on a horse rides it from
  then on; whoever gets down walks, and the horse waits.
- Films: three more props: "voi đá", "bức tường" and "cửa hầm".
- Props can be added without installing the app again: drop a `.falasset` file
  onto the window, or choose it with the button in the library's effects. One
  page shows the thing from every side, opened and in its colours, and in the
  hands of five people; "Chốt" keeps it, "Cần sửa" copies a note for whoever
  drew it. Computers only.
- "Đạo cụ: mở rương gỗ" and "đóng rương gỗ" open and shut a prop that has a lid
  or a door.
- Films: people sit down at a table ("ngồi vào bàn"), have a meal there with
  rice, dishes and chopsticks ("ăn cơm"), read a letter ("đọc thư", "đọc
  giấy") and drink tea. Reading and eating also work on a bench and on the
  knees, for every character; weapons are put aside meanwhile.
- Films: five more props: "bàn ăn", "ghế đẩu", "mâm cơm", "bát cơm" and
  "quyển sách".
- Films: twenty more places. Outdoors: "chợ quê", "phố cổ", "sân đình", "bãi
  biển", "ruộng bậc thang", "thác nước", "hồ sen", "núi tuyết", "sa mạc",
  "nghĩa địa", "tiên cảnh", "hang động", "núi lửa", "đầm lầy". Indoors: "trong
  nhà", "quán trọ", "thư phòng", "khuê phòng", "ngục tối", "lò rèn". Each one
  has every hour of the day and can be filmed from the side, along its road
  and from above.
- Films: props. "Đạo cụ: cây đàn ở Khiêm" puts a thing into someone's hands,
  "Đạo cụ: bình lưu ly trên ban thờ" on another one, "Đạo cụ: chiếu chỗ -30" on
  the ground; written again it goes to its new place, "thêm" puts one more and
  "cất" takes it away. The first nineteen: two lutes and one in its cloth, mat,
  glass vase and its shards, oil lamp, bowl of leaves, moxa, strings of coins,
  brocade coat, scroll, sealed letter, plumeria tree, stone goat, plinth, altar,
  locked door, wet footprints. "Máy quay: cận đạo cụ áo gấm" films one from
  near. The library has a shelf of them, and JSON has `prop`.
- Two places indoors: "trong đền" (the main hall of a temple) and "trong lều".
- Voices are made line by line from the first one, and each is in the film as
  soon as it is ready, also while the film plays. The "Thoại" track and the
  script show how many there are and which line is being made.
- Films: "tung chưởng" sends force out of the open palms to the opponent, in
  eight shapes by turns, and "niệm phép" calls something down from the sky in
  nine: a giant hand, a pillar of light, swords, lightning, a meteor and more.
  Both can be of an element ("tung chưởng lửa", "niệm phép sét", "tung hỏa
  chưởng"): fire, ice, lightning, wind, water, earth, poison, light or dark. A
  chant may name a skill instead ("niệm mưa lửa vào Hùng").
- Films: the light of a cut follows the blade instead of floating beside the
  figure.
- A film can be deleted on the first page with the bin on its picture, and
  brought back there until the page is left.
- Films can be shot from every side. "Máy quay: cận mắt Lan, từ trước mặt,
  đẩy vào, trong 3 giây" says how much is seen (now also "cận mặt", "cận mắt",
  "bầu trời"), from where ("bên cạnh", "góc chếch", "trước mặt", "sau lưng",
  "trên cao", "trên trời", "dưới lên") and how the camera moves ("đẩy vào",
  "kéo ra", "lia trái", "lia phải", "ngước lên", "hạ xuống", "đi theo", "lướt
  tới", "cầm tay"). "cắt thẳng", "phóng 1.3" and "lệch 10 -5" set the rest.
  JSON has a key for each, and so has the form of a camera step.
- From above ("từ trên cao", "từ trên trời") people, animals, birds and
  riders have drawings of their own: the crown of the head, the shoulders, the
  back.
- "đi dọc đường" and "chạy dọc đường": a long walk with the camera beside,
  behind, before or above, which goes on when only the shot changes.
- A template that shows every way to film: "Camera angles".
- Films: disasters that change the whole place: "cháy nhà", "thủy triều dâng",
  "lũ", "sóng thần", "động đất" and "núi sập", with sounds of their own. Water
  comes up around the people standing in it, houses burn, lean and fall, and
  "lắng xuống", "lửa tắt" or "nước rút" ends it.
- Films: crowds of small people who walk about, stop and look around in the
  background: "Đám đông: 20 dân làng đi lại", also soldiers, children and
  people of today. They run from a disaster by themselves.
- Films: a real forest ("rừng", "rừng già", "rừng rậm") with trees behind
  trees, light falling through the leaves, ferns and moss.
- The library has shelves for disasters and for crowds and herds, with pictures.
- Films: herds and flocks: "Đàn thú: 12 con thú rừng đi lại", "8 con nai gặm
  cỏ", "6 con cò bay qua", or any other animal. They wander, graze and run
  from a disaster, beside a crowd of people if you like.
- New animals, also as characters: stag ("hươu"), doe ("nai"), boar ("lợn
  rừng"), bear ("gấu"), brown and white rabbit ("thỏ").
- Films: "cháy rừng", a forest fire that spreads from one side and up the trees.
- "rừng" is now the forest; for bamboo write "rừng trúc" or "rừng tre".
- "động đất" is now the earthquake; for the cracked ground under one person
  write "nứt đất".
- Xưởng phim has a new layout. On the left a library with pictures: ready
  scenes, characters, places, effects and shots, words, sounds, and the script
  beside the film. Tap something to put it into the film, or drag it onto the
  picture or the timeline. On the right everything about what is chosen: a
  character's actions as pictures and their place, a line's words and feeling,
  the scene. On a phone the tabs are at the bottom and open over the timeline.
- Tap a character in the picture to choose them: turn them, give them a line,
  change their look, take them out of the scene. A step can be split, copied
  and removed. The picture can be zoomed.
- "Làm lại" (redo), beside undo.
- A first page with new films in any frame and your films with their pictures,
  the latest first. The film worked on last opens at the start.
- Xưởng phim: the timeline is worked on by hand. Drag its ruler to see any
  moment, zoom with the magnifiers or two fingers. Drag a line, action, effect,
  sound or pause to another moment, its right edge to make it longer or
  shorter, a scene between others, and anything off the timeline to remove it.
  Lines up to the ruler show the time it is held at. All of it is written into
  the script and can be undone.
- Scripts: "+1.5 Âm thanh: sấm" starts 1.5 seconds after the line before it
  does ("delay" in JSON).
- Xưởng phim: "Cài đặt", at the top, where the key of the voice service is
  pasted and tried at any time, not only when a line is silent.
- Xưởng phim: when lines are silent, the studio says why. A tap there opens
  "Cài đặt", where the key of the voice service is entered once per device,
  in the browser as in the installed version.
- Films: characters have 29 faces instead of 13, clearly different and
  drawn for every kind of person, young and old: also laughing, gentle, moved,
  proud, playful, hateful, disgusted, resolved, doubting, thinking, dazed,
  worried, panicking, shy, sorry and tired. A face now flows into the next.
- A face can change without a word: "Lan tỏ vẻ nghi ngờ", and go with an
  action: "Lan ngồi xuống (buồn)". Both are in the studio's forms, the
  character viewer ("Nét mặt") and JSON.
- Sadness and disappointment ("thất vọng", now a word too) no longer hang a
  cloud, rain or a dark halo over the head: only a few motes or a leaf fall.
- After a blow, given or taken, a character's earlier face comes back.
- Wolves and foxes no longer smile through every feeling: the lips hang, the
  mouth opens, fangs show.
- Films: blows that follow one another in a script are now one flowing fight
  instead of turns. A counter starts while the first blow is still being
  recovered from, both keep their weapons up between blows, and "né đòn" or
  "đỡ đòn" written after a blow comes in time for it: the blow misses or
  meets the guard.
- "Nhịp: chậm", "vừa" or "nhanh" sets how fast a whole film is acted, in a
  script and in the film's form ("Nhịp diễn"); "nhanh" is as it was before.
- Xưởng phim: on the page of characters, "Chỉnh đồ" changes clothes, hair,
  colours, body, weapon and voice and keeps them: in the film for its own
  cast, else under "Nhân vật của bạn" on this device. "Tạo mới" makes a new
  character, "Vào phim" puts the one shown into the open film. A tap on a name
  below the picture opens that character.
- Films: eleven ways to be struck, shocked or heartbroken, each with a face of
  its own, for every character: "trúng mặt", "trúng bụng", "trúng lưng", "bị
  đánh văng", "trọng thương", "sốc", "bịt miệng", "khuỵu xuống", "đau khổ",
  "ôm đầu", "gào khóc". Written right after a blow, the first five are how
  that blow is taken. "sốc" and "tuyệt vọng" are moods of a line too.
  Children are shocked and sad but never struck. "bị thương" now holds the
  wound on one knee instead of only flinching.
- Xưởng phim: "Xem nhân vật" (the person among the commands) shows any
  character, from the open film or a gallery of samples, doing whatever is
  tapped: every action, moods, skills and effects, repeated, slowed down, one
  after the other, with or without a sparring partner, and from the front or
  behind where drawn.
- Films: a new set of effects, drawn in ink and light, in five families: fire
  and smoke ("lửa trại", "lửa lan", "nổ"), magic ("vòng phép", "kết giới",
  "cầu phép", "ma khí", "hoa bay", "tan biến", "tan thành tro"), fighting
  ("va chạm", "ánh thép", "sóng xung kích", "bụi chân", "tóe nước"), the whole
  frame ("đường tập trung", "khung va đập", "mực loang", "lia nhanh", "hồi
  ức", "nguy hiểm") and feelings ("bực tức", "giật mình", "mồ hôi", "trái
  tim", "u ám"). The older effects and every weather are drawn anew.
- An effect can be given a colour ("Hiệu ứng: lửa màu xanh ở Lan"), in a
  script and in the form, which now lists effects by family.
- Films: a character's eyes change in the middle of a scene, with a close
  look into them: "mắt thú", "mắt quỷ", "mắt lửa", "mắt bát quái", "mắt hoa
  đào", "mắt phép", "mắt mất hồn", and "mắt thường" to change back.
- Whoever an effect happens to shows it in their face: hurt by a blow or
  fire, angry, frightened, happy, cold, and so do changed eyes. The other way
  round, an angry, frightened, surprised or sad line or action brings its
  effect by itself ("Hiệu ứng cảm xúc: tắt" turns that off).
- "Kiếm khí" is now thrown by drawing the sword ("Lan phóng kiếm khí Hùng",
  or "Hiệu ứng: kiếm khí ở Lan") and is across the stage in a blink.
- Every film effect and the draw cut now look like the preview page they were
  designed on: paler glows, steady rain, a finer dome, the rims of "hồi ức"
  and "nguy kịch", the blade's own trail. The page's names work in scripts.
- Two more weathers: "đom đóm" and "nắng xiên".
- Films: nineteen animals from the side: horses (brown, white, black),
  buffalo, cow, pig, tiger, white tiger, cat, two dogs, wolf, fox, the
  nine-tailed white fox, rooster, hen, two ducks and heron ("Nhân vật Hổ: con
  hổ"). They walk, run, call, fight, lie down, get hurt and can speak lines.
- Films: animals are heard, from real recordings: they neigh, moo, grunt,
  roar, meow, bark, howl, crow, cluck, quack and croak as their mouths open,
  snarl when they strike, cry out when hurt, and birds beat their wings.
  "Âm thanh:" knows them too ("hổ gầm", "ngựa hí", "gà gáy"...).
- Films: animals move at the pace their gaits were drawn for, and their
  outlines stay smooth in close-ups.
- Nine actions only animals do: "gầm" (or "hí", "sủa", "gáy"...), "gặm cỏ",
  "nằm", "rình", "chạy kiệu", "bay", "vỗ cánh", "chồm" and "vồ".
- Films: anyone can ride a brown, white or black horse ("cưỡi ngựa trắng") with
  their own body, clothes and weapon.
- Films: the strong man's spear "chí mạng" now calls up its tiger of flame.
- A Windows installer, in Vietnamese and without administrator rights; it
  installs over an older version and keeps scripts and settings.
- Xưởng phim: "Xuất phim" makes the video right in the app, 1080p or 720p,
  with voices, music and sounds, and smooth outlines. On Windows it lands in
  the Videos folder; in a browser (Chrome, Edge, Safari on iPhones from iOS
  16.4) it is saved or shared from the page. Nothing needs to be installed.
- Xưởng phim: "Mẫu" starts a film from one of six finished templates (duel,
  narrated tale, karma story, short dialogue, character introduction, story
  trailer). "Nhập JSON" takes a script as JSON or text, pasted or from a file,
  and says where each mistake is. "Cho agent" gives the script as JSON and
  an English guide with every word the engine knows, for ChatGPT, Claude and other AI
  agents; on a computer with the source they can also write, check and save
  scripts and export the video over MCP (`Tools/mcp_server.py`).
- Xưởng phim: drag a character on the picture, or from the names below it, to
  where they should stand; the script is written for you ("chỗ 25"). Drag the
  dots of the commands, the scenes or the timeline to put them at another side,
  and their edge to change their size; the studio remembers it. Undo takes a
  change back.
- The studio's picture has smooth outlines instead of jagged ones.
- A button beside the film's name changes its frame: tall 9:16, wide 16:9 or
  square. A new film starts in the frame of the one before.
- Xưởng phim is now laid out like a film studio: a timeline shows the whole
  film, its scenes and when people speak, act, and sounds play; tap a scene to
  go there. New controls: scene back and on, replay, sound, a large picture,
  and on a computer the keyboard (space, arrows). A wide window has the
  commands on the left and the list of scenes on the right. The studio is
  bright, with small type, and its tools are icons; rest the mouse on one to
  read what it does.
- "Phim của bạn" lists every film with its scenes and characters.
- Room for film export; its button says so until it is ready.
- A loading screen of our own, a film's countdown, in place of Godot's logo,
  also on the web page, and an app icon.
- Xưởng phim (studio), now the first screen: characters perform a script
  written in plain Vietnamese, with 75 actions, 11 moods, 20 effects, 5
  skills, 12 places, weather, camera, music, subtitles and voices whose
  words move the mouth. Pick a script, play it, edit it on the spot, and
  read what the studio did not understand, line by line. "Trò chơi" opens
  the games.
- Xưởng phim: "Kịch bản" writes a film by choosing instead of typing a
  grammar: characters, scenes in order, and in each scene its lines, actions
  between characters, narration, sounds, music, camera, effects, title cards
  and pauses. A small stage shows every step at once; steps and scenes move
  up and down, are copied, removed and undone; "Xem cảnh này" plays from that
  scene. "Dạng chữ" still opens the text, now with a button to copy it.
- Scripts can name a scene ("Cảnh (Gặp nhau): ..."), have someone "đứng sẵn"
  on a side, make music and sounds "nhỏ" or "to", and go to a scene by "cắt
  thẳng" or "chớp sáng".
- Films: side-view figures turned to stone look like stone, and someone who
  already stands in the next scene no longer vanishes when that scene begins
  the moment the last one ends.
- Films: women with a sword, with bare hands ("tay không") or in modern
  clothes ("đồ hiện đại") are played by a new side-view figure with bending
  knees, supple arms, moving hair and cloth, long, short or tied-up hair ("tóc
  ngắn", "tóc búi"). Its cuts, two-handed blows, critical chain, bow, roll, dodge,
  guard, walk, run and sprint are its own.
- Seven new things a script can ask for: "chí mạng", "bắn cung", "nhào lộn",
  "bứt tốc", "e thẹn", "quay ra trước" and modern clothes. Other characters
  understand them too, with the moves they have.
- Films: strong men ("võ sĩ", "đô vật", "lực lưỡng") are played by a side-view
  figure of their own, bare-chested ("mình trần") or in a wrapped coat ("võ
  phục"), with cropped, tied-up or shaved hair, headband ("băng trán"), beard
  and prayer beads ("chuỗi hạt"). They fight with fists, a sword or a spear,
  and so do the women: the spear thrusts, sweeps, guards and is thrown.
- Films: every other man is a side-view figure too: a scholar ("thư sinh") in a
  long gown with wide sleeves, or, when armed, a swordsman ("kiếm khách") in a
  tunic ("áo ngắn") with bracers and boots. Topknot, hair half up, high tail,
  scholar's cap ("khăn nho"), turban ("khăn xếp"), beard. He bows with joined
  hands, laughs behind his sleeve and flings it in anger.
- Films: children ("bé gái", "bé trai", "trẻ con") are side-view figures of
  their own, 60% as tall as a woman, with two buns, short hair with a flower, a
  tuft ("tóc trái đào") or a shaved head. They never hold a weapon or fight:
  the studio says so when a script asks for it.
- Ten new things a script can ask for: "vẫy tay", "vỗ tay", "nhảy chân sáo",
  "nhảy lò cò", "xoay vòng", "giận dỗi", "vấp ngã", "úp mặt đếm", "ngồi vẽ" and
  "thổi chong chóng". Grown-ups can do them too.
- Films: poor, weak men ("nghèo", "gầy yếu", "ăn xin") are played by a thin,
  bent side-view figure of their own with a limping walk, in rags ("áo rách")
  plain whole clothes ("áo vải thô"), a gown or a tunic, with a topknot, matted, long or no
  hair, headband and beard. They can hold a sword or a spear like the others.
- Nine new actions: "đói lả", "ho", "rét run", "xin ăn" (with a bowl), "ăn
  bánh", "ngồi bó gối" (stays seated), "van xin", "ngất xỉu", "cảm ơn".
  Everyone in a film understands them.
- Films: a swordsman ("kiếm khách") has cuts of his own: one hand on the sword
  and the other shaping the pose, two hands for the last blow; his "chí mạng"
  is a spinning leap whose cut hangs in the air as ink until the sword is home.
  His arm folds cleanly at the elbow and is stretched out in one-handed blows,
  with the blade a little above it, so neither elbow nor wrist looks limp.
- Films: a woman holds her sword as a hand does: fingers round a longer hilt
  with a pommel, both fists apart in two-handed blows, the hand on the hilt
  when she draws and sheathes. A sword or spear in one hand passes under the
  forearm, not through it, whoever holds it.
- Films: a strong man's "chí mạng" lifts stones, cracks the ground and ends
  with a fist of rock; steps, kicks and landings raise dust.
- Five more things a script can ask for: "đọc sách", "viết chữ", "phe phẩy
  quạt", "uống trà", "ngâm thơ". Whoever does them goes on until told otherwise.
- Films: stout men ("mập", "béo", "bụng phệ") are played by a side-view figure
  with a belly that bounces and trails behind his steps: an innkeeper ("tạp
  dề"), a rich man ("áo gấm", "mũ phú hộ"), a monk ("cà sa") or anyone in a
  coat, with headcloth ("quấn khăn"), short or long beard and any weapon.
- Films: old people ("ông lão", "bà lão", "người già") are side-view figures
  with bent backs and slow steps: he with a white topknot or shaved head,
  beard, turban ("khăn xếp") and cane, she with a bun or a kerchief ("khăn mỏ
  quạ"), both in a short or a long coat ("áo dài"). They take every weapon.
- Films: shield bearers are drawn anew, men and women: a round shield of
  planks beside a sword ("khiên") or a short spear ("thương khiên"), or on
  the back until a fight starts ("khiên sau lưng", "thương khiên sau lưng").
  They parry by swinging the shield outwards, then cut or thrust past it,
  guard behind it from every side, and push with it in their "chí mạng".
  Armour bulges over the chest, its shoulders are one with it; a woman
  soldier wears blue unless told otherwise, and any woman's long hair
  shows, tied, below an iron helmet.
- Films: shield bearers now move exactly as in the approved design: every
  cut, thrust, parry, step and stride. They also strike with the shield
  ("đập khiên"), thrust twice ("đâm"), take two blows in a row ("đỡ liên
  tiếp") and kneel behind the shield ("quỳ sau khiên"). Scholars and
  swordsmen walk with the step of their design too.
- A cane ("gậy") and a broom ("chổi") that anybody can carry, lean on and
  strike with.
- Eleven more things a script can ask for: "ngồi", "kể chuyện", "nhai trầu",
  "xâu kim", "ho", "đấm lưng", "gọi", "khấn", "vuốt râu", "mắng", "quét sân".
  Whoever sits stays on the bench through small gestures until told otherwise.
- Films: anybody can carry a torch ("đuốc", "cầm đuốc"), a short wand ("gậy
  phép") or a mage's staff ("trượng phép"), each with its own way to stand,
  walk, run, strike, guard, dodge and finish a fight. The torch burns, trails
  its flame and lights its bearer; the staff is taller than its owner and held
  in both hands but to slam it or to let light fly.
- More things a script can ask for: "rón rén", "dò đường", "soi đường",
  "châm lửa" (a brazier), "nện trượng", "quét trượng", "vẽ vòng phép". Whoever
  holds nothing fitting makes a similar gesture.
- `Tools/render_screenplay.py` films a script into an MP4 (upright, wide or
  square).
- Twelve sounds (sword, thunder, fire, gong, heartbeat...) and two pieces
  of music (sad, tense).
- Chiến Dịch: a world map ("Thế trận"). Six regions joined by roads, the
  five battles and the home camp; win a region to make it yours (green)
  and open the roads beyond it. Each turn the enemy says where it pushes
  next and what ignoring it costs: that region gets harder (up to three
  levels, +10% enemy hp and attack each, the later waves of the city
  defence too), or a city of yours with a
  market falls back to the enemy unless you defend it. A war horn sounds
  once when the enemy declares a push, not every time the map opens. When every region
  is yours, "Chiến dịch mới" starts again, every region harder.
- Chiến Dịch: fight a region by hand ("Thủ công", as before) or with
  "Auto", which plays it out with the auto battle: about a second of
  "Giao chiến…" with drums and two bars of who still stands, without
  freezing the phone, then the outcome. In Auto no one dies:
  the fallen are wounded and sit out the next battle; a win pays 1 supply
  (2 at Ải Vây), with no side goals, marks or bonds. A fortune-of-war roll
  shown on the result makes a hardened region a worse bet, not a sure
  loss. The region's card shows both choices and their trade-off.
- Chiến Dịch: markets in Bến Đò, Thành Cổ and Trạm Ngựa once they are
  yours, each with its own goods, prices and stock per turn: hire
  soldiers (they join the next muster; a hire is refused when every
  leader is full, so supplies never buy a soldier with no place to fight), heal the wounded (one row: the
  most-marked soldier first, with their face), buy a war drum or herb kit
  for one battle.
- Chiến Dịch: bonds (Duyên). Leaders who end their phases close together
  build a bond over battles; each level gives both +5% attack while they
  stand within two cells, shown on the muster, as a gold cord and rings
  on the map, in attack forecasts, and as a card with a line between the
  two when it levels up.

- Chiến Dịch: places on the map. Villages heal, give a recruit (militia
  or hunter) or can be looted for supplies (bad karma); the enemy burns
  the ones it reaches. Shrines charge a leader's skill, calm wavering
  soldiers or bless the squad. Camps give supplies when taken and rest
  the hurt nearby. Strongholds (keep, pass fort, watchtower) are taken by
  standing on them a phase or two with no enemy beside you; they give
  armor, sight and sometimes reinforcements. Each place is used once and
  cannot be taken back. Under fog you only know what you last saw.
- Chiến Dịch: five objectives: take the pass, hold the city against
  waves, escort the supply cart along its road (hold it or let it roll),
  break out of a siege by the map's exits, bring down an enemy general
  who flees when hurt. Each battle has side goals (no losses, every
  village spared, every camp, win by a round) that pay supplies.
- Chiến Dịch: three new maps: the city defense, the supply road and the
  broken ring. The campaign takes the five battles in turn.
- Chiến Dịch: supplies are kept in the roster; at the muster they hire a
  reserve soldier. Recruits from villages join the roster. The muster
  shows the objective, its side goals and the map's places, and the
  summary the goals met.
- Chiến Dịch: fog of war. Each side sees only around its units (further
  from hills, not through woods and hills); cells you saw stay dimmed,
  cells never seen stay dark. Enemies you do not see are not drawn and
  nothing they do out of sight is heard or shown, their intents are
  hidden, and a dimmed "?" token marks where you last saw one.
  Enemies in woods are hidden unless you stand next to them or a scout
  sees them. Walking into a hidden enemy stops you short: an ambush. A
  move that shows an enemy, or passes one in sight, cannot be taken back.
  The drag preview and strike forecasts never give away an enemy you do
  not see. The enemy plays by the same sight.
- Chiến Dịch: scouts (kite scouts, Liễu Mi) see further, see hidden
  units and read enemy intents nearby even at night.
- Chiến Dịch: weather (clear, rain, fog, wind) and times of day (day,
  dusk, night) from the scenario, shown on the muster and on the map with
  their icons; a tap says what they do, with the numbers (sight -1, range
  -1...) and which way the wind blows on the map. The weather may turn once, with a
  banner a round ahead. Night darkens the map except around camps,
  villages and leaders; a leader's light shows it from afar, in woods
  too.
- Chiến Dịch: soldiers out of their leader's sight are likelier to flee
  or betray, more so at night and in fog, and cannot be calmed until the
  leader sees them again; a mark on the edge of the map points at a
  wavering soldier you cannot see, and its card, the hint and a tip say
  to let its leader see it.
- Chiến Dịch: a second battle, "Đột kích đêm" (night raid): through the
  woods and over a ford to a lit enemy camp, in fog that turns to rain,
  with its own soldiers. The campaign alternates it with the river
  crossing.
- Films: archers, mages with a glowing staff, shield bearers, armour ("giáp"),
  helmets, hoods, crowns, cone and wizard's hats, men in modern clothes, strong,
  stout and poor women, small men, and the wolf, fox, demon, dragon, stone,
  wood and ghost peoples are now played by the side-view figures too. Any hat
  goes on anyone, children included.

### Changed

- Films: skills leave the caster's hand. "Tung mưa lửa" is thrown at the
  target now; the fire falls from the sky only when it is chanted.
- Films: "cận mặt" and "đặc tả" now show the face alone; "cận" and "cận cảnh"
  are the head and shoulders they were.
- Films are acted more slowly: moves play at three quarters of the speed they
  were drawn at, and each action is followed by a short rest before the next
  thing happens. Walking, running and what flies are as fast as before.
- Films: effects are calmer. Explosions, lightning, auras, blows and slashes
  are smaller and fainter, shake and flash less, and no longer hide the
  characters. Feelings that show by themselves are a breath, a drop of sweat
  or a few motes instead of comic signs, and come less often.
- Films: anger ("bực tức") no longer has the two puffs of steam beside the
  head, which looked like wings; the vein sits clear of the face.
- Films: an effect that is used again takes another shape: explosions,
  lightning, slashes, blows, sparks, auras, dust and the feelings each have
  three or more, in turn.
- Films: a sword leaves twelve kinds of light instead of one moon turned four
  ways: six for a plain cut, three for the end of a combo or a critical hit,
  three for a spear's thrust, in a colour that goes with the coat of whoever
  strikes.
- Films: blades and arrows wound in red ink, in five ways ("vết thương",
  "trúng kiếm"), fists and staves keep a dull hit, now in five ways too. Both
  land where the blow does: face, belly or back. "trọng thương" and the other
  ways to be struck show it also when nobody is seen to strike.
- Films: riders are the same side-view figures as everyone else, on a horse of
  their own; the camera leaves room for a horse, and figures are drawn faster.
- Films: a hand on a weapon shows what the view lets us see of it: from the
  side the back of the hand and the ends of the fingers, from the front the
  whole grip, from behind no fingers.
- Films: standing, walking, running and every move with a torch, a wand or a
  mage's staff now go exactly as in the approved drawing.
- Films: seen from the front or back, gowns, tunics and old people's coats
  hang from the sash instead of standing out beside it.
- Films: "gậy phép" now gives a short wand; the tall staff is "trượng phép".
- The studio has new colours, icons, switches and the Be Vietnam Pro font, made
  for Vietnamese. On a computer the window opens wide, 1280 x 720.
- Films: every side-view figure has a newly drawn head and neck, the same
  proportions from the side, three quarters, front and back; robes, girls' coats and
  old women's coats close round the legs; the far arm is slimmer when a
  figure turns; children have a visible neck and thinner legs.
- The auto battle's screens draw with far fewer draw calls (the unit
  preparation 661 to about 240, the title 54 to 33) for the same picture:
  lighter on phones and weak PCs, in the web build most of all.
- Chiến Dịch: "Chiến Dịch" opens the world map instead of the next battle's
  muster; you pick the region, and the summary's "Tiếp tục" goes back to
  the map. Rosters saved before load with a fresh map.
- Chiến Dịch: the river crossing is played with fog of war in clear
  daylight, and a third enemy leader, Lang Vương, holds its fort.

### Fixed

- Swords are put away, and drawn, with a natural arm: it passes before the
  body to the scabbard instead of folding its wrist back. Half turned or
  facing us the hand now gets to the hilt, the blade runs straight into the
  scabbard, the other hand holds its mouth, and a swordsman's fist stays
  closed until the sword is home. From above too: the hand used to stop
  before the belly while the hilt went to the hip on its own.
- Xưởng phim: characters are heard when they speak on the page of characters,
  which was always silent.
- The title on a film's poster no longer drops over the characters' legs when the
  picture changes size.
- Shop cards: a long unit name ("Trường Thương Vệ", "Phong Pháp Sư") no
  longer runs under the cost coin or off the card; it breaks into two
  lines.
- Chiến Dịch: a first-time tip no longer sits over your own units: it
  moves under the top bar when your squads stand on the map's bottom
  rows, glides away when the camera brings them under it, and the next
  tap anywhere lets it go. It keeps off the enemy's units too when it
  can.
- Chiến Dịch: a map opens on the middle of your leaders and never with a
  column of tokens cut in half at the screen's edge (the broken ring
  did); the broken ring points at its exits out of view, and a mark on
  the screen's edge slides off your leaders instead of covering one.
- Chiến Dịch: the map draws with far fewer draw calls (a unit token is
  one instead of 7 to 12) and fills the screen once a frame, so moves
  and enemy phases run smoother in the browser.
- Chiến Dịch: the supply cart can now be got through: it rolls past
  your own troops and past enemies beside the road, and only an enemy
  standing on the road stops it (it has more hp to take the hits). A tap
  on the cart shows the road left, how far it rolls after your turn or
  why it waits, and "Xe dừng" / "Xe đi"; the objective chip says "xe
  kẹt" when it will not roll.
- Chiến Dịch: the undo tip says a move that shows an enemy cannot be
  taken back.
- Chiến Dịch: the weather and time chip moves to the map's top-left
  corner; it covered the "whole map" button.
- Chiến Dịch: a leader that has walked all its points with no enemy in
  reach is no longer told to tap an enemy; the hint says Undo or Wait.
- Chiến Dịch: the objective shows through the fog and the night, and a
  gold flag on the edge of the map points at it while it is out of view;
  edge marks no longer tuck their pointer under the top bar.
- Chiến Dịch: Liễu Mi's wind trail is laid once a phase where she stops;
  moving her in short hops no longer leaves several wind zones that
  stacked into near-total protection from arrows.
- Chiến Dịch: a quick double tap on an enemy near the edge of the map now
  strikes it; the map no longer slides away under the second tap.
- Chiến Dịch: dragging the map with a finger that starts on one of your
  leaders pans the map instead of moving that leader; only the selected
  leader can be dragged to a cell.
- Chiến Dịch: words that rise over a soldier at the edge of the screen
  (an incident's name, a hit) are no longer cut off, and small ones such
  as "Đã yên" are now big enough to read on a phone.
- Sổ quân: two soldiers named for their marks never share a name any more
  ("Bảy Cầu", then "Bảy Cung Cầu" or "Bảy Giáo Cầu số 17"), and the 17th
  spearman's story no longer calls him the seventh.
- Sổ quân: named soldiers beyond the two who lead fight in their troop's
  squads instead of sitting out the battle.
- Sổ quân: the roster is saved whole or not at all, so closing the game
  mid-save cannot lose it; a roster this build cannot read is kept aside
  instead of being overwritten, and fallen soldiers who left no mark are
  forgotten after a while, so a long campaign's save stays small.

### Changed

- Chiến Dịch: when every leader has acted and none has a strike or a
  skill left, "Kết lượt" lights up (not at the start of a turn with no
  enemy in reach, so it never invites skipping a turn) and the hint says so, so one tap ends the phase instead of a
  "Chờ" for every leader that could only walk. The hints no longer ask
  you to tap a red-ringed enemy when there is none (after the attack, or
  with no enemy in reach).

- Chiến Dịch: a leader's turn stays open until you press "Chờ". It can
  move several times within its move points for the turn (the blue cells
  show what it can still reach, its card shows the points left), attack
  once before or after moving, also use its skill when charged, and
  change orders as often as you like. Its soldiers keep their own move
  points, so short hops gain them nothing, and they still strike once a
  turn: when the leader attacks or when it is done. "Hoàn tác" now steps
  back one move at a time, until you attack, cast, wait or change orders.
  Tapping an enemy walks up with the points left. The turn ends by itself
  only once every leader has waited or has nothing left to do. The enemy
  still moves and acts once per leader, so its stated intent holds.
- Chiến Dịch: the enemy defends the fort. Outnumbered, its leaders hold
  the fort and the cells before it on good ground and wait; they strike
  only where they are locally stronger, go for a leader that comes alone
  or hurt, and use their skills. A player who never gives a command now
  loses on time instead of winning half the time; a simple march-and-strike
  player wins about two battles in three. What an enemy leader says it
  will do now comes true about 85% of the time (57% before).

- Chiến Dịch is quicker to play: tap an empty cell to move a selected
  leader at once (Hoàn tác takes it back), drag a leader to see where its
  squad would stand, and tap an enemy to see the forecast, then tap it
  again to walk up and strike. The order row is always shown under a
  selected leader and changes the order in one tap. The turn ends by itself
  a moment after every leader is done ("Kết lượt" ends it early). A full
  turn of three leaders that move and attack took 16 taps and now takes 9.
- The Chiến Dịch map opens zoomed in on your leaders; drag to pan, pinch or
  use the whole-map button to see everything. Attacks between leaders and
  squads play on the map, faster, and the camera follows them; the close-up
  is kept for a fallen leader. Cards explain keywords and passives in
  words, and an enemy leader's card shows what it intends to do.
- Soldiers fight with sense: they pick fights they can win, back off when
  hurt, guard a wounded leader and stay near it. Soldiers that died to a
  counter-attack fell from about 1 in 9 attacks to about 1 in 100.
- The web version: a reload after an update loads the new build instead of
  an old cached one.

- Lighter on phones and weak PCs: the title and the preparation draw about
  30 frames a second instead of 60 while nothing moves (power saving, off
  during battles), the background, formation outlines and cutscene
  backdrops cost far less to draw (a full preparation went from about 930
  to 660 draw calls), and the bench and shop stop working while a battle
  is shown. Nothing looks different.
- The game and its sound pause while the browser tab or the app is in the
  background, and pick up where they were when it comes back (a desktop
  window that only loses focus keeps playing).
- For testers: every pull request reports the performance probe
  (`Tools/perf_probe.gd`), and CI fails a scene over its budget in
  `Docs/perf_budget.json`.
- Cavalry charges with sense: a rider charges only an enemy in its lane
  (its own column, else the nearest in a neighbouring column, stopping
  diagonally in front of it); with nobody in its lane it walks instead of
  running blind to the far edge. After the impact it turns to a fragile
  back-liner next to it rather than chopping at a shield. Dust bursts where
  a charge hits. Đột Trận no longer pulls the rider back when it is
  already in front of an enemy.
- Stage 1 has two enemies instead of three, and stages 5-8 are gentler:
  one 2-star enemy each, the rest 1-star.
- Saves from before this version (format 3) are not continued.

### Added

- Chiến Dịch: four one-line tips for a first battle, the first time you
  select a leader, move one, change an order and see a soldier waver.
  Each slides in with a sound, fades after a few seconds and is never
  shown again.
- Chiến Dịch, Biến cố và Sổ quân: soldiers now have their own minds. A
  few carry a hidden incident; when its moment comes the soldier wavers (a
  gold star or a red "!" over it, and the hint says to bring its leader
  close), and at the end of the phase it fires unless things calmed down:
  Cứu trợ (dashes to shield a falling leader), Đương đầu (holds alone,
  tougher), Bộc phát (rages after a comrade falls), Bất bình (ignores
  orders after being used as bait), Làm loạn (shoves and hurts its own
  squad), Tẩu thoát (runs off the map) and Phản (goes over to a strong
  enemy leader). Enemy soldiers can flee or come over to us too. Leaving
  soldiers as bait makes bad incidents likelier next battle; rescuing hurt
  soldiers makes good ones likelier. Each incident leaves a mark (Dấu).
- Sổ quân: every soldier of ours is a person with a face who stays between
  battles; the dead stay dead. "Điểm binh" fills the squads from the
  roster, most marked first. After each battle (or a retreat) a summary
  shows what became of each soldier and the marks it earned. A soldier
  with three marks gets a name ("Bảy Cầu") and a short biography, and from
  then on musters as a small leader of its own. A deserter or traitor with
  two marks comes back as an enemy leader the next time the river is
  crossed. "Sổ quân" opens the roster and each soldier's character sheet.
- Chiến Dịch: a turn-based tactics battle from the title. "Điểm binh" shows
  the objective, the terrains and both sides' leaders, and lets soldiers move
  between our leaders while there is room (a drag on a leader or a soldier
  scrolls the page); "Xuất quân" starts the river crossing. Tap a leader to see where it can go and whom it can hit, tap a
  cell to see where its soldiers will stand, tap an enemy for the exact
  forecast (hits, damage both ways, hp after, what changes them), and tap
  again or the button to confirm. Pick one of five orders for the squad,
  cast the leader's skill when its pips are full, wait or end the turn; a tap
  elsewhere undoes the selection. The enemy's intents show on the map during
  our turn. A leader's attack and every skill play a short side-view
  close-up (a tap skips it), each of the five skills with its own colours and
  shapes; its line says whom the skill hit, how many soldiers it
  strengthened (ours or the enemy's), or that it reached nobody. A tap
  under the top bar skips the step that plays; "Rút" stays above it and
  answers at any time, also while the enemy plays or a close-up runs; the
  top bar and the panel say "Lượt địch" as soon as the enemy's phase
  begins. An enemy's card reads "Ý đồ: hành quân" when its intent arrow
  marches and "đứng chờ" only when it stays. The hint says how to confirm
  a forecast or a skill, and a leader that has moved is no longer told to
  pick a blue cell. The
  battle ends with a victory or defeat banner and its reason.
- Voice: an optional `Voice` module can speak dialogue lines with the
  Falevon TTS service and keeps every line in a cache, so it is generated
  once. Nothing in the game speaks yet; `Scenes/Dev/voice_demo.tscn` tries
  it. Without a key or a connection the game shows the text only.
  Lines can be spoken faster, slower, higher, lower, louder or shouted,
  and inline tags (`[speed=1.3]`, `[cười]` ...) are hidden from the text
  shown; background fetches back off politely when the server is busy.
- Road encounters ("Dọc đường"): after the reward of stages 2, 4, 6, 8
  and 10 the army meets someone on a painted road (merchants, deserters,
  a wager, villagers, a stranger and more; eight in all, never one twice
  in a run) and you pick one of two cards: gold, supply, morale, a free
  unit, free shop refreshes, or a bet paid if you win the next battle. A
  card you cannot pay for is greyed out and shakes when touched. Gold won
  flies as coins to the gold chip, which counts up when they land (it
  never shows the gold early and drops back). Closing the game during an
  encounter brings it back, with a black market taken just before it.
- Win streak: from the 2nd win in a row +1 gold, from the 4th +2, shown as
  its own chip under the result with a coin sound.
- Reward "Kho báu": +5 gold. A win offers three rewards drawn from
  rest, hunt, black market and loot.
- `Tools/run_bot.gd --weak`: a new-player stand-in for balance runs.

- `Tools/build_and_test.bat` builds, imports and tests the project on
  Windows in one go, checking each step (Godot path and version, Python,
  SCons, the godot-cpp submodule, the compiler) and saying how to fix the
  first one that fails.
- `Tools/build_and_test.sh` does the same in Git Bash, MSYS2 or Linux.
- README: step-by-step Windows setup with PowerShell commands (Git,
  Python, Visual Studio Build Tools, Godot 4.7.2, clone, build, test).
- Kỳ Ngộ: every class and race family fills a Ngộ meter after each
  battle (+1 while active, +1 more after a loss, +2 for the family that
  dealt the most damage). When one is full, a cutscene plays before the
  rewards: the unit talks with the hermit Ẩn Sĩ, then you pick one of two
  cards, Hạ Mốc (the milestone needs one unit fewer) or Biến Dị (the
  milestone changes its effect). At most one per stage and four per run,
  each family once; it lasts the whole run, for your side only, and is
  saved. A family close to its Kỳ Ngộ shakes in the info row, and a changed
  milestone wears a gold seal.
- Cutscenes: painted backdrop, two figures, typed lines with a tap to
  finish or go on, "Bỏ qua" to skip (never past a choice), an ink wipe in
  and out and a gold flash on the choice. Before stage 12 Liễu Mi and Ba
  Khắc talk in their camp.
- The boss Cự Nham on stage 12, with six guards: drawn larger, with its
  name and a wide health bar at the top. Hóa Đá: the third skill your side
  casts within 3 s turns it to stone for 2 s, immune and still. From stage
  6 a "Trùm" badge opens its card with the hint "đừng tung chiêu dồn dập".
  Beating it crumbles it under confetti.
- Sound: 24 effects (taps, buying, merging, hits, skills, formations,
  Kỳ Ngộ, the boss, win and loss) and music for the preparation and the
  battle, faster with the battle speed. A mute button on the title and run
  screens; the choice is kept. On the web, sound starts after the first
  tap.
- "Cách chơi" on the title screen: four tips on buying, the board, skills
  and the boss.

- Synergies: the shape of the line-up is a weapon. Nghề (class milestones:
  2-4 different units of a class, e.g. 2 shields +20 armor, 4 shields block
  each one's first hit, 4 archers or spears pierce the enemy behind), Tộc
  (race milestones: humans raise formation levels and add damage per
  formation, wolf folk complete formations one unit short and gain Khí on
  kills; cost 4-5 count double), and twelve Trận đồ (formations) such as
  Tường Khiên, Mưa Tên (a volley every 4 s), Hộ Pháp, Mũi Giáo, Song Kiếm,
  Thương Che Cung, Phương Trận and Ngư Lân. Every milestone and formation
  is a Hợp Lực point; 3, 6, 9, 12 and 15 points give the team Khí, damage,
  max hp and attack speed. Enemies have them too.
- The info row under the board shows the Hợp Lực ring, the active
  formations and a "+N" that opens the full list (milestones like "Khiên
  2/4", formations with level and effect, formations one unit short,
  Hợp Lực tiers). Formations are outlined on the board in their colours, a
  new one runs a light around its outline and shows its name, a formation
  one unit short shows a dashed outline and a ghost marker, and the
  enemy's are outlined in red.
- Dragging a unit shows what the drop would make: outlines, chips and
  "9 → 10" on the ring. Shop cards that would reach a milestone or complete
  a formation carry a jade badge. The unit info panel lists the unit's
  milestones.
- "Ra trận" opens with a roll call (outlines flash, names stamp in); in
  battle "Chặn", "Phản", "Mất đà", "Gấp đôi" and split-hit lines show the
  procs, volleys rain arrows, and a formation that loses a member shatters.

- Skills. Every unit fills a thin blue Khí bar under its health bar by
  attacking (+10) and being hit (+5); when it is full and glowing, the unit
  winds up, lights the cells it aims at in its class colour, shows the
  skill's name and casts for half a second. Shield "Trấn Thủ" taunts nearby
  enemies and takes 40% less damage, sword "Hoành Tảo" sweeps the three
  cells in front, spear "Xuyên Tâm" thrusts down the column and breaks
  armor, cavalry "Đột Trận" charges again into the most crowded column,
  archer "Tiễn Vũ" rains arrows on it and mage "Pháp Trận" blasts a cross.
  Skills grow with stars (150% at 2, 250% at 3), and at 3 stars each adds a
  Hậu chiêu: a push when the taunt ends, a second sweep, the whole column,
  a second charge, 8 arrows, a 3x3 square. Each skill has its own effect
  and the board shakes a little when it lands.
- Passives: Bàn Thạch (shield, Khí when blocking an arrow), Phản Kiếm
  (sword, strikes back every third melee hit), Nghênh Chiến (spear, hits a
  charging enemy first), Đà Ngựa (cavalry, harder charges from further),
  Ngắm Kỹ (archer, every fourth shot is a critical hit). A small icon
  blinks when one fires; critical hits show gold numbers with "!".
- Small icons beside the health bar show taunt, guard, armor break and
  stun.
- The unit info panel shows the skill and passive with a one-line
  description, and the Khí during a battle.

- A run of 12 stages, from a new title screen with "Ván mới", "Chơi tiếp"
  (when a run is saved), "Bàn thử" and the preparation time (60 s, 90 s or
  unlimited). Each stage starts with a preparation: buy units from a shop of
  five cards (higher costs glow), keep them on a bench of six, place them on
  your half of the board by tap or drag, swap, sell by dropping on the shop,
  refresh the shop, buy supply and spend it to level up for more units on
  the board. Three copies of a unit merge into 2 and then 3 stars (legends:
  two copies, at most 2 stars and two on the board), with a flight and a
  burst of confetti. The enemy line-up of the stage waits dimmed on the top
  half. "Ra trận", or the end of the timer, starts the battle on the same
  board; the banner shows the gold, supply or morale won or lost, then pick
  one of three rewards (two after a loss): rest, hunt or the black market.
  Morale at 0 ends the run; winning stage 12, "Đại Trận Lạc Hồng", wins it.
  The run is saved after every change in the preparation, at the end of
  each battle and after every reward. The end screen shows the result,
  the stages cleared and your army.
- The preparation timer pauses when the game window or browser tab is not
  in front.
- `Tools/run_bot.gd`, a balance bot that plays whole runs and prints the
  win rate of each stage.
- A first playable screen, the sandbox, laid out for a phone held upright
  (desktop windows work too): a roster of every unit, the 7 x 8 board with the
  enemy line-up shown dimmed on the top half, and the buttons "Ra trận",
  "Đổi địch" (three enemy line-ups) and "Xóa bàn". Place up to 8 units by
  tapping a card and then cells, or by dragging; tap or drag a placed unit to
  move or swap it, drag it off the board to remove it. A long press or right
  click shows a unit's stats. A second finger, or the app losing focus or
  pausing, cancels a drag and puts the unit back. Every button is at least
  88 px tall in the base size.
- The battle plays on the board: units walk, charge, swing, shoot arrows and
  cast bolts, hit units flash with damage numbers (gold for counters), the
  fallen fall over, and the winners cheer before a "Thắng trận" or
  "Thua trận" banner with "Xếp lại", which returns to setup with your
  line-up. A timer, health bars per side and a x1/x2/x4 speed button.
- Units are drawn as paper-cut figures by class and race, with cost colours.
- Vietnamese player text through `Locale/strings.csv`.
- Headless battle core for testers: six classes, 25 demo units and the
  battle rules as data under `Data/`, and `Tests/battle_test.gd`, which
  prints the length of a sample 8v8 battle.
- Coding conventions for extensible, traceable code, the system doc template,
  this changelog, a pull request checklist and a CI check that code changes
  come with docs.

### Changed

- Units are drawn as jointed chibi figures with class gear (plumed,
  iron and feathered helmets, war hat, hood, wizard hat; sword, shield,
  spear, bow and quiver, staff, lance on a horse). Your units are seen
  three-quarters from behind facing up the board, enemies from the front
  facing down; wolf folk have fur, ears and a muzzle. Legs stay straight
  and close: units run with the stride toward and away from you, step into
  slashes, thrusts and shots aimed at the enemy, wind up and release
  skills with a glow, flinch when hit (shields brace), fall and stay down,
  cheer with a hop, breathe and blink while idle (plumes, scarves and
  pennants sway), and freeze in place when turned to stone. Every pose
  follows the battle speed and keeps up with the units' moves at a low
  frame rate.
- Every button keeps at least 24 px from the top and bottom of the
  screen.
- The preparation time setting reads "Xếp quân: 60 s".
- Stages 4-12 field formations and milestones you can read in the
  preparation; stages 9-12 were retuned for synergies.
- Stages 7 to 12 each have one 2-star enemy fewer (now 1-star), to keep
  the run winnable with skills.
- The game is now portrait (720 x 1280 base size); in a landscape window the
  game column stays centred.
- The game opens on the title screen; the sandbox is reached from "Bàn thử"
  and has a "Về" button back.
- In the run, hp bars show only during a battle, not while units wait.
- During a battle the countdown badge shows the battle's time limit with a
  steel ring, a crossed-swords mark and no red pulse, so it no longer looks
  like the preparation timer.

### Fixed

- Chiến Dịch: your phase starts with one of your leaders on screen; the
  camera no longer stays where the enemy's last move (or your drag) left
  it, with none of your troops in sight.
- Chiến Dịch: retreating while the enemy moves no longer lets its moves,
  hits and sounds go on behind the after-battle summary.
- Chiến Dịch menus on a phone: the muster, the roster, the character sheet
  and the summary no longer use text smaller than the rest of the game; a
  terrain's effects wrap instead of being cut, soldier chips show a short
  troop name ("Giáo", "Cung") that fits, under the face rather than over it, and roster rows are tall enough
  to tap.
- Chiến Dịch on a phone: the bottom panel's text is bigger (no smaller
  than the rest of the game) and is never cut with "…": a long card line
  wraps, the wavering line always shows whole, and the hint fits the top
  bar. While only a good incident stirs, the hint says to leave the
  soldier be instead of calling its leader over.
- A named soldier's biography no longer repeats a sentence when two of its
  marks came alike from two battles: each line says which battle.
- Chiến Dịch: archers and kite scouts no longer walk up next to an enemy
  (where they cannot shoot and get cut down) to take a shot or to keep
  their place beside an engaged leader.
- Chiến Dịch: a wavering soldier now really hesitates, as its card says:
  it no longer strikes in the phase it wavers.
- The end screen's portraits cut the unit off at the panel's edge, so its
  legs no longer run behind the star pips.
- Bosses and the sage no longer redraw 10 times a second while idle, and a
  unit that glides or hops right after a knockback is no longer left tilted.
- A hit that lands after a unit turned to stone (an arrow in flight) no
  longer flashes the statue white or makes the boss flinch; a strike
  released just as the stone comes no longer plays after the thaw, and the
  thaw no longer jumps the pose; a knockback or a walk cut short by the
  stone no longer leans or runs in place after the thaw; a boss stunned
  as it drops in still appears.
- When the battle ends, a unit still casting no longer strikes into the
  air before cheering, and its feet glow goes off.
- The web build had no sound at all: the Music and Sfx buses were added
  at run time, which is silent in the browser. They now come from
  `default_bus_layout.tres`.
- Sound on iPhone: the web build is no longer silenced by the ring/silent
  switch, and the audio is resumed on every tap.
- A hit a shield's "Chặn" blocks is no longer damage taken: the shield
  gains no Khí and no on-hit passive fires (the attacker still gains its
  Khí).
- The drag preview shows what the drop really does: a shop card that
  completes a merge previews the board after the merge (also over a taken
  cell), and a third legend previews as refused.
- With two copies of one formation, the one that loses a member is the one
  whose outline shatters.
- Formation data can no longer give max hp, front-rank range or an attack
  shape (they could not be taken back when the formation breaks), reach the
  whole side, or put two slots on one cell.

- "Ra trận" did nothing from the second stage on, on phone-sized screens:
  the hidden battle panel took the press.
- In the run, a drag that starts between two bench slots no longer picks up
  (and can no longer sell) a unit on the board.
- The sell zone and the reward cards ignore a cancelled touch, and the sell
  zone sells only when the press ends on it.
- The run save is deleted as soon as the run is won or lost, so closing the
  game at the result banner no longer lets "Chơi tiếp" replay that battle.
- A damaged or edited run save (wrong types, impossible values, two units
  on one place, too many units on the board) is ignored with one warning
  instead of loading a broken run or raising script errors.
- The run flow test no longer overwrites a run saved on the same machine.
- Closing the game after a battle that does not end the run no longer
  replays it: "Chơi tiếp" opens that battle's reward cards with its morale,
  gold and supply already counted. Refreshes, purchases, sales, moves and
  level-ups are saved at once, so reloading cannot undo a refresh. A game
  closed during a battle still resumes in that stage's preparation. Saves
  from earlier builds are no longer used.
- A press held 0.4 s or longer on a reward card or the sell zone now chooses
  or sells, and so does a finger that slides within the sell zone before
  lifting.
- A save that cannot be used is deleted when "Chơi tiếp" fails, so the title
  no longer keeps offering "Chơi tiếp" for it.
