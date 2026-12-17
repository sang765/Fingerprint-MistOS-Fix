# Fingerprint Home Fix (fog / MistOS)

[English](README.md) | Tiếng Việt

KernelSU-Next module cho Redmi 10C (codename `fog`) trên MistOS, sửa lỗi chạm nhầm cảm biến vân tay sau khi đã mở khóa làm điện thoại trở về màn hình chính như bấm nút Home.

## Nguyên nhân

Trên kernel `4.19` của fog (bản greenforce/KSUN_SUSFS), driver vân tay Silead (`drivers/input/fingerprint/silead/silead_fp.c`) tạo một input device tên `fp-keys` và với thao tác chạm/nhấn đúp/nhấn giữ lại gửi mã phím `KEY_HOMEPAGE` (172):

```c
{ NAV_KEY_CLICK,     KEY_HOMEPAGE },
{ NAV_KEY_DCLICK,    KEY_HOMEPAGE },
{ NAV_KEY_LONGPRESS, KEY_HOMEPAGE },
```

MistOS chỉ copy các file keylayout `uinput-fpc.kl`, `uinput-goodix.kl`, `uinput-silead.kl` (đều đang bị comment hết) mà **thiếu `fp-keys.kl`**. Vì không tìm thấy keylayout riêng cho thiết bị `fp-keys`, Android InputReader rơi về `Generic.kl`, trong đó có dòng `key 172 HOME`. Kết quả là phím 172 từ cảm biến vân tay bị hiểu thành `KEYCODE_HOME`; khi điện thoại đã mở khóa, chạm nhầm vào cảm biến sẽ về launcher.

## Cách module xử lý

Module cung cấp keylayout riêng cho cảm biến vân tay, ánh xạ các mã phím navigation của cảm biến (`HOME`, `HOMEPAGE`, `MENU`, `BACK`, các phím mũi tên, `CAMERA`) sang `UNKNOWN`. Android nhận `AKEYCODE_UNKNOWN` và bỏ qua, không còn sinh sự kiện Home.

Việc **mở khóa bằng vân tay không bị ảnh hưởng**: xác thực vân tay đi qua biometric HAL/sensor, không đi qua input device `fp-keys`. Chỉ hành vi giả lập phím Home của cảm biến bị vô hiệu hóa.

Module có 2 cơ chế, cùng trỏ tới một bộ keylayout:

1. `system/usr/keylayout/*.kl` — dùng khi metamodule thực sự mount `/system`.
2. `post-fs-data.sh` copy sang `/data/system/devices/keylayout/` — Android InputReader cũng đọc keylayout người dùng ở đây. **Đây là đường dẫn giúp module hoạt động trên máy đã thử nghiệm.**

Trên Redmi 10C / MistOS đã thử, `meta-overlayfs` có `mount: false` nên `/system/usr/keylayout/fp-keys.kl` **không** được tạo — điều này bình thường. Module chạy hoàn toàn qua `/data/system/devices/keylayout/fp-keys.kl`. Kiểm tra:

```sh
dumpsys input | grep -A8 "1: fp-keys" | grep KeyLayoutFile
# KeyLayoutFile: /data/system/devices/keylayout/fp-keys.kl
```

## Yêu cầu

- Redmi 10C (`fog`) chạy MistOS / kernel có driver vân tay Silead tạo input device `fp-keys` (hoặc `uinput-silead`).
- Đã root bằng KernelSU-Next.
- Nếu dùng module dạng mount `/system`, cần metamodule như `meta-overlayfs`.

## Cài đặt

1. Build hoặc tải file zip từ mục Releases.
2. Mở KernelSU-Next Manager → Modules → nút **+** → chọn file zip.
3. **Khởi động lại máy** — KernelSU-Next trước tiên xếp module vào `/data/adb/modules_update`; module chỉ được kích hoạt ở lần boot tiếp theo.
4. Mở khóa bằng vân tay như bình thường, sau đó chạm thử vào cảm biến khi đang ở màn hình chính — điện thoại không còn nhảy về Home.

> **Quan trọng:** sau khi flash, nội dung module chỉ nằm trong `modules_update`. Cần reboot để `post-fs-data.sh` chạy và copy keylayout. Nếu không reboot, cảm biến vẫn hoạt động như nút Home.

### Áp dụng lại không cần cài lại

Nếu bản copy keylayout bị mất, chạy **action** của module trong KernelSU Manager (Modules → module → Action), hoặc trong shell:

```sh
sh /data/adb/modules/fog_fingerprint_navfix/action.sh
```

Lệnh này copy lại keylayout sang `/data/system/devices/keylayout/`. **Sau đó phải reboot để InputReader nạp lại** — việc copy không tự áp dụng ngay cho thiết bị đã được cấu hình.

## Tự build

```sh
./build.sh
```

File zip được tạo ở thư mục gốc repo. Chỉ các file cần thiết (`module.prop`, `customize.sh`, `post-fs-data.sh`, `uninstall.sh`, `system/`) được đóng gói.

## Gỡ cài đặt

Gỡ module trong KernelSU-Next Manager rồi reboot. `uninstall.sh` sẽ xóa các bản copy trong `/data/system/devices/keylayout/`. Nếu bạn chỉ tắt module (disable) mà không gỡ, bản copy fallback vẫn còn cho tới khi bị xóa; hãy gỡ hẳn để khôi phục hành vi gốc.

## Kiểm tra sau khi cài

```sh
# File keylayout đã được mount / copy
cat /system/usr/keylayout/fp-keys.kl
cat /data/system/devices/keylayout/fp-keys.kl

# Kiểm tra keylayout đang dùng cho thiết bị fp-keys
dumpsys input | grep -A3 -B3 "fp-keys"
```

Trong output `dumpsys input`, thiết bị `fp-keys` phải hiển thị `KeyLayoutFile: /data/system/devices/keylayout/fp-keys.kl` (thay vì `/system/usr/keylayout/Generic.kl`). Lưu ý `getevent` vẫn sẽ hiện sự kiện `KEY_HOMEPAGE` từ kernel — điều đó bình thường; Android đã ánh xạ sang `UNKNOWN` và bỏ qua.

## Xung đột

Tắt/gỡ module cũ nào cũng cung cấp keylayout cho `fp-keys` (ví dụ module "Ignore fp-keys taps" / `fp_nokey`). Hai keylayout cho cùng một thiết bị sẽ xung đột; chỉ giữ module này được bật.

## Giấy phép

MIT
