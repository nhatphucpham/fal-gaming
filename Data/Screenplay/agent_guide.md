# Viết kịch bản cho Xưởng phim Falemag

Tài liệu này dành cho AI agent. Bạn viết một tệp JSON, Xưởng phim đọc tệp đó
rồi cho nhân vật 2D diễn, nói và đánh nhau thành phim ngắn.

## Trả về cái gì

Chỉ trả về JSON, không kèm lời giải thích, để người dùng dán thẳng vào Xưởng
phim (nút **Nhập JSON**). Nếu bạn có công cụ MCP của Falemag thì gọi
`check_screenplay` cho đến khi hết lỗi, rồi `save_screenplay`.

```json
{{example}}
```

## Các phần

- `title`, `frame` (`dọc` cho TikTok và Reels, `ngang` cho YouTube, `vuông`),
  `subtitles` (mặc định bật).
- `cast`: mỗi nhân vật có `name`, `traits` và `voice`. `traits` là các mẩu
  ngắn, không cần thứ tự: giới tính, dáng người, vũ khí, chủng tộc, kiểu áo,
  `tóc <kiểu> <màu>`, `áo <màu>`, `mũ <loại>`, `da <màu>`, `mắt <màu>`, râu.
- `scenes`: các cảnh theo thứ tự chiếu. Mỗi cảnh có `place`, nên có `time`, có
  thể có `weather`, `transition`, `name` (chỉ người viết thấy) và `steps`.
- `steps`: các bước diễn ra lần lượt. Mỗi bước có đúng một mục chính:

| Mục chính | Đi kèm được | Nghĩa |
| --- | --- | --- |
| `say` | `who` (bắt buộc), `mood`, `voice` | Nhân vật nói |
| `act` | `who` (bắt buộc), `target`, `spot`, `seconds`, `skill` | Nhân vật làm |
| `narrate` | `mood`, `voice` | Lời người dẫn chuyện |
| `music`, `sound` | `level` | Nhạc nền (`tắt` để dừng), tiếng động |
| `camera` | `target`, `spot`, `seconds` | Góc máy |
| `effect` | `target`, `spot`, `seconds` | Hiệu ứng hình |
| `card` | | Chữ lớn giữa màn hình |
| `wait` | | Số giây không có gì xảy ra |
| `note` | | Ghi chú, không hiện trong phim |
| `line` | | Một dòng kịch bản dạng chữ, khi JSON chưa có mục phù hợp |

`"together": true` cho bước diễn ra cùng lúc với bước ngay trước nó.

## Quy tắc

- Chỉ dùng từ có trong danh mục bên dưới. Từ khác sẽ báo lỗi. Có thể ghi mã
  (`act.attack`) thay cho chữ.
- `who` và `target` phải đúng tên trong `cast`.
- Tung chiêu: `"act": "tung chiêu"`, `"skill": "mưa lửa"`, `"target": "..."`.
- Trẻ con không cầm vũ khí và không đánh nhau.
- Tạp dề, áo gấm, cà sa chỉ dành cho nam `mập`. Đồ hiện đại chỉ dành cho người
  lớn dáng thon.
- Mỗi cảnh bắt đầu với sân khấu trống. Cho nhân vật `vào`, hoặc `đứng sẵn` nếu
  họ đã ở đó từ đầu.
- Hai đến ba nhân vật một cảnh là dễ xem nhất.

## Viết cho hay

- Mỗi câu thoại dưới 15 từ, nói như người thật. Một câu mất khoảng 1 giây cho
  mỗi 13 chữ cái.
- Video ngắn 30 đến 60 giây: 2 đến 4 cảnh, 8 đến 14 câu thoại và lời dẫn.
- Mở bằng một tình huống ngay ở 3 giây đầu. Kết bằng một câu đáng nhớ.
- Xen hành động giữa các câu thoại, đổi góc máy ở câu quan trọng, và cho
  người nghe phản ứng (`suy nghĩ`, `lắc đầu`, `khóc`).
- Đòn đánh trước, hiệu ứng `together` với đòn. `né đòn` cũng cần `together` với
  đòn của đối phương.

## Danh mục từ

Chữ đứng đầu là cách nói chính, trong ngoặc là cách nói khác cùng nghĩa.

{{words}}
