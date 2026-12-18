# Thiết kế: Tham số hóa toàn bộ control SakugaFX (31 controls)

- Ngày: 2026-12-19
- Trạng thái: chờ duyệt
- Phạm vi: package `sakuga_vfx` (repo gốc) + `example/`

## Ý định & lý do

Package `sakuga_vfx` hiện chứa 31 widget **demo** (`Sk*Demo`) sinh ra chỉ để
chạy gallery: không có callback chức năng (`SkButtonDemo` nối `onTap: () {}`),
lời thoại gallery (`Said`) là tham số **bắt buộc**, FX choreography cứng với
tham số của gallery, và nhiều demo tự giữ state mà app không điều khiển được.
Kết quả: không thể dùng chúng trong một app thật.

Mục tiêu: biến **đủ 31 control** thành widget thật, Flutter-idiomatic
(`SkButton(onPressed: ...)`, `SkToggle(value, onChanged)`, ...), FX choreography
chuyển vào trong widget và tắt được, demo gallery trở thành **lớp mỏng** bên
trên. Building blocks giữ nguyên vai trò nền tảng: `SkChrome`, `Sk` (palette),
`SkPill`, `SkControl`, `CheckIcon`, `ImpactFrame`, `KatakanaView`, `Squashy`,
`SakugaFX`.

## Goals

1. Mỗi `Sk*Demo` có widget thật tương ứng (`SkButton`, `SkCheckbox`, ...) với
   API idiomatic: action control nhận callback chức năng; stateful control
   nhận `value` + `onChanged` (controlled, kiểu Material).
2. FX choreography (burst, katakana `fx.sfx('don')`, smoke rings, glints...)
   sống trong widget thật, không còn trong demo; mỗi widget có công tắc
   `fx` (on/off, mặc định on).
3. Lời thoại (`Said`) rút hoàn toàn khỏi widget thật — đó là narration của
   gallery. Demo tự narrate bằng cách bọc semantic callbacks của widget thật.
4. `Sk*Demo` trở thành wrapper mỏng trong `example/lib/demos/` — gallery giữ
   nguyên hình ảnh, tiếng thoại và hành vi hiện tại.
5. Barrel `lib/sakuga_vfx.dart` chỉ export public API thật (không có class
   nào mang chữ "Demo").
6. Package test: smoke test cho từng widget thật (build + callback bắn đúng),
   đặt `fx: false` trong test.

## Non-goals

- **Không** làm mức FX trung gian (full/reduced/off) — chỉ on/off. Reduced cần
  định nghĩa choreography riêng ×31 control; có thể thêm sau nếu thật sự cần.
- **Không** làm hệ thống theme (ThemeData/InheritedWidget injection). Màu lấy
  từ constants `Sk` — thẩm mỹ ink/paper là bản sắc của package.
- **Không** đổi bất kỳ hình ảnh/hành vi nào của gallery sau refactor.
- **Không** giữ alias tương thích tên `Sk*Demo` trong package (v0.1.0, chưa
  publish, consumer duy nhất là example).

## Anti-goals (thất bại dù chạy được)

- App thật phải import class có chữ "Demo".
- FX hoặc lời thoại quấn vào logic callback của widget thật.
- Gallery trông khác hoặc mất tiếng thoại sau refactor.

## Constraints

- Chỉ phụ thuộc Flutter SDK (giữ nguyên — không thêm package).
- `SakugaFX.instance` (singleton) + `SakugaFXHost` (overlay toàn cục) giữ
  nguyên cơ chế; widget thật bắn FX qua nó như demo đang làm.
- Fonts Nunito/Inter bundle từ pubspec của package (đang đúng — giữ nguyên).
- SDK ^3.13.5, `flutter_lints` 6, không đổi.
- Hiệu năng: tickers chạy liên tục nên test phải dùng `pump` hữu hạn
  (pattern của `example/test/gallery_smoke_test.dart`), không `pumpAndSettle`.

## Các hướng đã xem xét

- **A. Tách widget thật, demo thành lớp mỏng (CHỌN).** Mỗi control: widget
  thật sở hữu hình ảnh + squash + FX + state; demo chỉ truyền tham số gallery
  (nhãn, thoại). Hướng duy nhất cho API sạch và app dùng được thật.
- **B. Tham số hóa tại chỗ `Sk*Demo`.** Từ chối: app thật phải dùng class có
  chữ "Demo", FX + thoại vẫn dính vào logic, API không thể ổn định.
- **C. Adapter bọc ngoài, không đụng demo.** Bất khả thi: `SkButtonDemo`
  không có điểm nào nhận `onPressed` — muốn thêm là phải sửa chính demo,
  khi đó đã là hướng A/B.

## Quyết định đã chốt

1. **Vị trí file.** Widget thật: một control một file tại `lib/controls/`
   (phẳng: `lib/controls/button.dart` chứa `SkButton`, ...). Thư mục `v1/`,
   `v2/` giải thể — đó là cách nhóm của gallery, không phải của API. Demo
   chuyển sang `example/lib/demos/`. (`lib/src/` bị loại để tránh dời cả
   `fx/`, `theme.dart`, `widgets/` — churn không mang giá trị lúc này.)
2. **API pattern.**
   - Action control: `onPressed`/semantic callback (`SkButton(onPressed)`).
   - Stateful control: `value` + `onChanged` controlled
     (`SkToggle(value, onChanged)`, `SkSlider(value, onChanged)`,
     `SkStepper(value, onChanged, min, max)`, `SkRating(value, onChanged)`).
   - Text control nhận optional `controller` + `onChanged`/`onSubmitted`
     như `TextField` (`SkInput`, `SkComposer`).
   - Widget sở hữu animation nội bộ (squash, ticker) — app không đụng.
3. **FX switch.** `bool fx = true` trên mỗi widget; `false` = không bắn gì
   vào `SakugaFX` (nhưng squash/press animation vẫn chạy — đó là phần cốt
   lõi của cảm giác). Demo luôn `fx: true`.
4. **Thoại.** Widget thật không biết `Said`. Demo narrate qua semantic
   callbacks (`onPressed` → `said('Clicked')`, `onDropped` →
   `said('Dropped: ...')`).
5. **Thứ tự chạy (batch).**
   - Batch 1 (chốt pattern): tái lập `example/` + barrel + tách test (đúng
     trạng thái đã green trước đó), rồi `SkButton`, `SkToggle`, `SkSlider`.
   - Batch 2: 8 control v1 còn lại (checkbox, input, progress, radio, rating,
     tabs, toast, tooltip).
   - Batch 3–5: 19 control v2 (theo nhóm phức tạp: đơn giản trước — copy,
     segmented, stepper...; phức tạp sau — command, dialog, swipe_deck,
     sortable, dropzone).
   - Mỗi batch kết thúc bằng `flutter analyze` + `flutter test` xanh ở cả
     package và example; gallery widget test phải vẫn pass.
6. **Exports.** `controls/v1.dart` / `v2.dart` giải thể; barrel export từng
   file control thật + `theme.dart`, `widgets/chrome.dart`, `fx/*` như hiện
   tại.
7. **Tách `shared.dart`** (call từ builder check, theo Goal 3/5):
   `SkControl` + `CheckIcon` thành API công khai qua barrel; `Said` +
   `starPath` chuyển về phía demo — widget thật không import `Said`.
8. **Nhịp chuyển demo** (call từ builder check): mỗi batch chuyển luôn demo
   của control đó thành wrapper mỏng và cập nhật gallery ngay trong batch —
   không dồn thành pass cuối; mọi trạng thái trung gian đều analyze+test xanh.
## Layout repo (đã chốt — 2026-12-19)

Working tree đã bị reset về commit `init` trước phiên tham số hóa, làm mất
phần chuẩn hóa package chưa từng được commit. Quyết định của chủ project:
**(a) tái lập package + example** đúng cấu trúc đã validate trước đó, rồi
tham số hóa theo thiết kế này. Việc tái lập là bước mở đầu của Batch 1
(Decision 5); phương án single-app bị loại. Bài học rút ra: mọi batch phải
kết thúc bằng một commit để không mất việc lần nữa.

## Trường hợp đặc biệt builder phải xử lý theo pattern

- **Toast / Dialog / Command palette** — imperative (hiện/đóng theo lệnh):
  widget + helper tĩnh hoặc controller (`SkToast.show(...)`,
  `SkDialogController`), không ép vào value/onChanged.
- **Dropzone / Swipe deck / Sortable / Pull refresh / OTP / Hold button** —
  callback sự kiện: `onDropped(file)`, `onSwipe(dir, card)`,
  `onReorder(old, new)`, `onRefresh`, `onCompleted(code)`.
- **Agent status / Progress** — app-driven state
  (`SkAgentStatus.state`, `SkProgress.value`).
- **Rating (v1) vs Star rating (v2)** — kiểm tra khác biệt thực tế; nếu trùng
  chức năng, giữ một widget + tham số style, hủy cái kia (ghi rõ khi làm).

## Còn lại cho builder

- Tên tham số và giá trị mặc định chi tiết của từng control — đề xuất theo
  pattern của Batch 1, không cần hỏi lại.
- Đối chiếu số đếm: 30 file control export (11 v1 + 19 v2) vs 31 card trên
  gallery — xác định card nào là phép đếm thêm khi làm.
- Chia tách import trong `gallery_page.dart` (example) sau khi demo chuyển.

## Rủi ro đã biết

- Demo giữ state phức tạp (dial overdrive, agent_status cycle timer) — API
  controlled phải xác định rõ ai sở hữu state; khi mơ hồ thì widget sở hữu
  animation, app sở hữu giá trị.
- FX tọa độ theo `fx.at(context, ...)` — chuyển vào widget thật không đổi
  cơ chế này, chỉ đổi chỗ gọi.
