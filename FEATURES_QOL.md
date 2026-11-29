# Tính năng thêm và QoL

Phần mở rộng trên bản tối thiểu (`RULES_BASIC.md`). Mỗi mục ghi rõ nó thay luật nào của bản tối thiểu.

## 1. Đã chốt

- F1. Thắng khi đối phương hết nước đi: tới lượt một phe mà phe đó còn quân nhưng không có nước hợp lệ nào thì phe kia thắng. Thay W4.
- F2. Gợi ý nước đi: sau khi người chơi chọn quân, chương trình hiện các ô quân đó đi được.
- F3. Thông báo lỗi cụ thể: mỗi loại lỗi nhập có một thông báo riêng. Thay O4.
- F4. Hiện số quân còn lại của hai phe.
- F5. Bắt buộc ăn: phe tới lượt có nước ăn thì phải ăn, không được đi thường. Thay M3.
- F6. Gợi ý chọn quân khi bị bắt buộc ăn: lượt nào có nước ăn thì chương trình hiện các quân ăn được trước khi hỏi ô xuất phát. Lượt không có nước ăn thì hỏi như bản tối thiểu.
- F7. Xin hòa và đầu hàng. Thay W3.
- F8. Bảng số ô: `print_board` in thêm một bảng số ô bên phải bàn cờ, trên cùng dòng. Bàn bên trái giữ nguyên O1. Bảng số chỉ phụ thuộc vị trí (B4), không đọc `board` và không lưu trong `.data`. Mở rộng O1.

```
- r - r - r - r      -  1  -  2  -  3  -  4
r - r - r - r -      5  -  6  -  7  -  8  -
- r - r - r - r      -  9  - 10  - 11  - 12
0 - 0 - 0 - 0 -     13  - 14  - 15  - 16  -
- 0 - 0 - 0 - 0      - 17  - 18  - 19  - 20
b - b - b - b -     21  - 22  - 23  - 24  -
- b - b - b - b      - 25  - 26  - 27  - 28
b - b - b - b -     29  - 30  - 31  - 32  -
```

## 2. F5 - Bắt buộc ăn

- F5.1. Đầu lượt, nếu phe tới lượt có ít nhất một quân ăn được thì nước đi của lượt đó phải là nước ăn. Nước đi thường bị từ chối, kể cả khi đi bằng quân khác.
- F5.2. Có nhiều nước ăn (nhiều quân hoặc nhiều hướng) thì người chơi tự chọn.
- F5.3. Không bắt chọn chuỗi ăn dài nhất. Chuỗi ăn vẫn theo CH1-CH4.
- F5.4. Hàm mới `side_can_capture()`: trả 1 nếu phe tới lượt có quân ăn được. Duyệt n = 1..32, mỗi ô gọi `check_side` rồi `can_capture_any`, gặp quân đầu tiên ăn được thì trả 1.
- F5.5. Biến mới `must_cap` trong `.data`. `play_turn` gọi `side_can_capture` trước khi hỏi nước đi và ghi kết quả vào `must_cap`.
- F5.6. `is_legal`, nhánh hiệu lẻ (nước đi thường): `must_cap` = 1 thì trả 0. Nhánh hiệu chẵn và phần chuỗi ăn không đổi.

## 3. F6 - Gợi ý quân phải ăn

- F6.1. Lượt nào `must_cap` = 1, ngay sau dòng lượt (O2) in một dòng liệt kê số ô của các quân ăn được, theo thứ tự tăng dần: `Capture possible. You must start from: 22 26`
- F6.2. Dòng này chỉ in một lần ở đầu lượt. Nhập sai thì hỏi lại theo V3, không in lại danh sách.
- F6.3. Hàm mới `print_capturers()`, `play_turn` chỉ gọi khi `must_cap` = 1: in phần đầu câu, duyệt n = 1..32 với cùng hai phép kiểm tra của F5.4, ô nào đạt thì in một dấu cách rồi n, cuối cùng in xuống dòng. Tách riêng khỏi `side_can_capture` để hàm kiểm tra không in gì.

## 4. F2 - Gợi ý nước đi

- F2.1. Ô xuất phát s được kiểm tra ngay khi vừa nhập: phải là quân của phe đang đi và quân đó phải có ít nhất một nước hợp lệ. Sai thì in lỗi rồi hỏi lại s. Thay V1.
- F2.2. Sau khi s hợp lệ, in danh sách các ô quân đó tới được, theo thứ tự tăng dần, rồi mới hỏi ô đích: `Possible moves: 17 18`
- F2.3. Khi `must_cap` = 1, danh sách chỉ gồm ô đáp của nước ăn (hệ quả của F5.6).
- F2.4. Ô đích t sai (E1 hoặc E5): in lỗi rồi quay lại hỏi ô xuất phát (giữ V3). Đây cũng là cách đổi quân đã chọn.
- F2.5. Giữa chuỗi ăn, sau `Chaining possible.` cũng in dòng `Possible moves:` của quân đang nhảy. Nhập sai ô đáp thì in lỗi rồi hỏi lại ô đáp (giữ V5), không in lại danh sách.
- F2.6. Hàm mới `has_move(s)`: trả 1 nếu có t trong 1..32 mà `is_legal(s, t)` = 1. Dùng cho F2.1 và F1.
- F2.7. Hàm mới `print_moves(s)`: in `Possible moves:`, duyệt t = 1..32, ô nào `is_legal(s, t)` = 1 thì in một dấu cách rồi t, cuối cùng in xuống dòng. Dùng chung cho lượt thường và chuỗi ăn: trong chuỗi `must_cap` luôn bằng 1 (đã ăn được thì đầu lượt có nước ăn), nên `is_legal` chỉ nhận nước ăn.
- F2.8. Vì vậy `ask_chain_landing` bỏ bước kiểm tra chẵn lẻ của bản tối thiểu, chỉ còn kiểm tra theo F3.3.

## 5. F1 - Thắng khi đối phương hết nước đi

- F1.1. Đầu mỗi lượt, trước khi in dòng lượt, nếu phe tới lượt không có nước hợp lệ nào thì in `Black has no valid move.` hoặc `Red has no valid move.`, in O7 cho phe kia, rồi kết thúc ván. Dòng lượt (O2) không được in.
- F1.2. Thắng do hết quân (W1) giữ nguyên: in O7 ngay sau cú ăn cuối, không có dòng giải thích.
- F1.3. Hàm mới `side_has_move()`: `must_cap` = 1 thì trả 1. Ngược lại duyệt n = 1..32, ô nào `check_side` đạt thì gọi `has_move`, gặp quân đầu tiên có nước thì trả 1.
- F1.4. Thứ tự đầu `play_turn`: tính `must_cap` (F5.5), gọi `side_has_move` (F1.1), rồi mới in dòng lượt, dòng F6.1 và hỏi nước đi.

## 6. F3 - Thông báo lỗi cụ thể

- F3.1. Năm loại lỗi, thay hoàn toàn O4:
  - E1. Số nhập ngoài 1..32 (ở ô xuất phát hoặc ô đích): `Square must be from 1 to 32.` Riêng số 0 ở ô xuất phát không phải lỗi, nó mở menu (F7.2).
  - E2. Ô xuất phát trống hoặc có quân đối phương: `That square does not have your piece.`
  - E3. `must_cap` = 1, ô xuất phát có quân mình nhưng quân đó không ăn được: `That piece cannot capture. Choose one from the list.`
  - E4. `must_cap` = 0, ô xuất phát có quân mình nhưng quân đó không có nước nào: `That piece has no valid move.`
  - E5. Ô đích không nằm trong danh sách F2.2: `That piece cannot move there.`
- F3.2. Thứ tự kiểm tra ô xuất phát: `sq_to_idx` trả 0 thì E1; `check_side` trượt thì E2; `has_move` trả 0 thì E3 nếu `must_cap` = 1, E4 nếu `must_cap` = 0.
- F3.3. Thứ tự kiểm tra ô đích: `sq_to_idx` trả 0 thì E1; `is_legal` trả 0 thì E5.
- F3.4. `is_legal` vẫn trả 0/1, không cần mã lỗi: loại lỗi được xác định bởi bước kiểm tra nào trượt.
- F3.5. I2 giữ nguyên: nhập thứ không phải số nguyên ở bất kỳ lời nhắc nào, kể cả menu và các câu hỏi của F7, thì MARS dừng chương trình.

## 7. F7 - Xin hòa và đầu hàng

- F7.1. Đầu ván, sau bàn cờ đầu tiên, in một lần: `Enter 0 at the starting square for options.`
- F7.2. Nhập 0 ở lời nhắc ô xuất phát thì mở menu, không báo E1:

```
1. Offer a draw
2. Resign
3. Back to game
Choose: 
```

- F7.3. Menu chỉ mở được ở lời nhắc ô xuất phát. Số 0 ở ô đích, kể cả giữa chuỗi ăn, vẫn là E1.
- F7.4. `ask_square` trả thêm số gốc người chơi nhập qua `$v1`, để `ask_move` phân biệt số 0 với các số ngoài khoảng khác.
- F7.5. Chọn 1 trong menu: in `Black offers a draw. Red, accept? (1 = yes, 0 = no): ` (hoặc đổi vai hai phe) và đọc một số. Nhập 1 là đồng ý, mọi số khác là từ chối.
- F7.6. Đồng ý: in `Draw!` rồi kết thúc ván.
- F7.7. Từ chối: in `Draw declined.` rồi quay lại lời nhắc ô xuất phát của phe đã đề nghị. Không giới hạn số lần đề nghị.
- F7.8. Chọn 2 trong menu: in `Resign? (1 = yes, 0 = no): ` và đọc một số. Nhập 1: in `Black resigns.` hoặc `Red resigns.`, in O7 cho phe kia, rồi kết thúc ván. Mọi số khác: quay lại lời nhắc ô xuất phát.
- F7.9. Chọn 3 hoặc bất kỳ số nào khác 1 và 2: quay lại lời nhắc ô xuất phát, không in gì thêm.
- F7.10. Hàm mới `options_menu()`: in menu, xử lý lựa chọn, trả 1 nếu ván kết thúc. `ask_move` gọi nó khi số gốc ở ô xuất phát là 0. Ván kết thúc thì `ask_move` trả `$v0` = 0 (idx 0 không bao giờ là ô xuất phát hợp lệ) và `play_turn` trả 1.

## 8. F4 và F8 - Phần in của `print_board`

- F4.1. Ngay dưới bàn cờ, `print_board` in một dòng số quân còn lại, lấy từ `cnt_b` và `cnt_r`: `Black: 12  Red: 11`
- F8.1. Mỗi hàng: 8 ký hiệu của bàn theo O1, 4 dấu cách, rồi 8 ô của bảng số. Mỗi ô của bảng số gồm một dấu cách và nội dung căn phải trong 2 cột: ô sáng là `-`, ô tối là số ô.
- F8.2. Số ô lấy từ một biến đếm chạy 1..32 trong lúc in, tăng sau mỗi ô tối. Ô (r, c) là ô tối khi r + c lẻ (B2).

## 9. Trình tự một lượt

Thay mục 12 của `RULES_BASIC.md`.

`main`:

1. Gọi `print_board`.
2. In dòng hướng dẫn F7.1.
3. Lặp `play_turn` cho tới khi nó trả 1, rồi kết thúc chương trình.

`play_turn`, trả 1 nếu ván kết thúc:

1. `must_cap` = `side_can_capture()`.
2. `side_has_move()` trả 0: in dòng F1.1, in O7 cho phe kia, trả 1.
3. In O2. Nếu `must_cap` = 1 thì gọi `print_capturers`.
4. Gọi `ask_move` lấy s và t. s = 0 (ván kết thúc qua menu): trả 1.
5. Hiệu t - s lẻ (nước đi thường): `do_step`, đổi lượt, `print_board`, trả 0.
6. Hiệu chẵn (nước ăn): gọi `play_captures(s, t)`. Nó trả 1 thì trả 1. Ngược lại đổi lượt, trả 0.

`ask_move`, trả s và t, hoặc s = 0 nếu ván kết thúc qua menu:

1. In `Enter starting square: `, đọc n.
2. n = 0: gọi `options_menu`. Nó trả 1 thì trả s = 0. Ngược lại về bước 1.
3. Kiểm tra ô xuất phát theo F3.2. Sai: in lỗi, về bước 1.
4. Gọi `print_moves(s)`.
5. In `Enter landing square: `, đọc t.
6. Kiểm tra ô đích theo F3.3. Sai: in lỗi, về bước 1.
7. Trả s và t.

`play_captures(s, t)`, trả 1 nếu ván kết thúc:

1. `do_capture(s, t)`, in O5, `print_board`.
2. Đối phương hết quân: in O7, trả 1.
3. `can_capture_any(t)` trả 0: trả 0.
4. In O6, gọi `print_moves(t)`, đặt s = t, gọi `ask_chain_landing(s)` lấy t mới, về bước 1.

`ask_chain_landing(s)`, trả t:

1. In `Enter landing square: `, đọc t.
2. Kiểm tra ô đích theo F3.3. Sai: in lỗi, về bước 1.
3. Trả t.

Ví dụ. Black có pawn ở ô 21 và 22, Red có pawn ở ô 10 và 18, ô 6 và 15 trống, và chỉ quân 22 ăn được. Tới lượt Black, người chơi chọn nhầm quân 21 trước:

```
Black's turn.
Capture possible. You must start from: 22
Enter starting square: 21
That piece cannot capture. Choose one from the list.
Enter starting square: 22
Possible moves: 15
Enter landing square: 15
Captured Red's piece.
<bàn cờ>
Chaining possible.
Possible moves: 6
Enter landing square: 6
Captured Red's piece.
<bàn cờ>
Red's turn.
```

`<bàn cờ>` là toàn bộ phần in của `print_board`: 8 hàng theo F8.1 và dòng số quân F4.1.

## 10. Tổng hợp hàm

Hàm mới:

| Hàm | Vào | Ra | Mục |
|---|---|---|---|
| `side_can_capture` | - | 1 nếu phe tới lượt có quân ăn được | F5.4 |
| `print_capturers` | - | in dòng F6.1 | F6.3 |
| `has_move` | idx s | 1 nếu quân ở s có nước hợp lệ | F2.6 |
| `print_moves` | idx s | in dòng `Possible moves:` | F2.7 |
| `side_has_move` | - | 1 nếu phe tới lượt có nước hợp lệ | F1.3 |
| `options_menu` | - | 1 nếu ván kết thúc | F7.10 |

Hàm cũ bị sửa:

| Hàm | Sửa gì | Mục |
|---|---|---|
| `print_board` | thêm bảng số mỗi hàng và dòng số quân | F8.1, F8.2, F4.1 |
| `is_legal` | nhánh nước đi thường trả 0 khi `must_cap` = 1 | F5.6 |
| `ask_square` | trả thêm số gốc qua `$v1` | F7.4 |
| `ask_move` | luồng mới theo mục 9 | F2, F3, F7 |
| `ask_chain_landing` | bỏ kiểm tra chẵn lẻ, in lỗi theo F3.3 | F2.8, F3.3 |
| `play_captures` | gọi `print_moves` sau O6 | F2.5 |
| `play_turn` | ba bước đầu mới theo mục 9 | F1.4, F5.5, F6.3 |
| `main` | in dòng hướng dẫn F7.1 | F7.1 |

Hàm giữ nguyên: `sq_to_idx`, `check_side`, `check_dir`, `move_piece`, `try_promote`, `remove_piece`, `can_capture`, `can_capture_any`, `do_step`, `do_capture`.
