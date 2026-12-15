# Hướng dẫn sử dụng trên iOS / iPadOS (Liquid Glass UI — PWA & File `.ipa`)

Ứng dụng **Mariner's Draft & Trim** hiện hỗ trợ **2 hình thức đầy đủ cho iPhone & iPad**, cùng sử dụng chung giao diện **Liquid Glass (iOS 26 style)** hỗ trợ cả **Day Maritime Glass** và **Night Bridge Dark Glass**:

1. **Web App / Offline PWA** tại thư mục `docs/` (không cần cài đặt phức tạp, chia sẻ 1 đường link cho bất kỳ ai).
2. **Ứng dụng iOS / iPadOS native (`.ipa`)** tại thư mục `ios/` — tự động biên dịch bằng Xcode trên `macos-latest` qua **GitHub Actions**.

---

## 1. Giao diện Liquid Glass (iOS 26)

- **Floating Liquid Glass Dock:** thanh điều hướng dạng viên thuốc kính nổi phía dưới với thấu kính highlight cho tab đang chọn và vùng an toàn chuẩn cho Home Indicator.
- **Kính mờ quang học (`backdrop-filter: blur() saturate()`):** áp dụng đồng bộ trên Header, Cards, Segmented Controls, Drawer, Modal, Sticky Deductibles Bar và các ô nhập liệu.
- **Day & Night Bridge Mode:** nền khí quyển hàng hải ban ngày dịu mắt và nền xanh thẫm buồng lái ban đêm (giữ nguyên độ tương phản số liệu sắc nét).
- **Tối ưu iOS / iPadOS:** chống Safari tự động zoom (`16px` input), tự bật bàn phím số `decimal` (và bàn phím có dấu `-` cho các ô âm/dương như LCG, LCF, Sag, Constant), bố cục rộng cho iPad (`≥ 820px`), xuất **PDF A4 offline** + **JSON** qua iOS Share Sheet và **AirPrint**.

---

## 2. Cách 1: Dùng ngay qua trình duyệt Safari / PWA Offline (Khuyên dùng cho mọi người)

- Mở đường dẫn trên **Safari** (iPhone hoặc iPad — **không cần tài khoản GitHub**):
  `https://minhthuc10.github.io/Cargo-Trimming/`
- Bấm **Share (`⎋`) → Add to Home Screen → Add**.
- Mở biểu tượng từ Màn hình chính để chạy toàn màn hình và dùng **100% offline ngoài biển**.

---

## 3. Cách 2: Tải & cài đặt file `.ipa` (Build bằng GitHub Actions)

### Tải bản phát hành hoặc Build file `DraftTrim-iOS-unsigned.ipa` bằng GitHub Actions
- **Cách nhanh nhất:** Vào mục **Releases** trên GitHub và tải trực tiếp `DraftTrim-iOS-unsigned.ipa` từ phiên bản mới nhất (ví dụ `v4.0`), được tạo tự động bởi workflow **Build & Release (Android APK + iOS IPA)**.
- **Build thủ công khi cần:**
  1. Vào tab **Actions** trên GitHub → chọn workflow **Build & Release (Android APK + iOS IPA)** (hoặc **Build iOS IPA (Unsigned)**) → bấm **Run workflow**.
  2. Mở lần chạy mới nhất (màu xanh ✓) → kéo xuống mục **Artifacts** → tải **`DraftTrim-iOS-unsigned-ipa`** (giải nén sẽ được file `DraftTrim-iOS-unsigned.ipa`).

### Tính năng Native có trong bản `.ipa` (`ios/DraftTrim/`)
- **Hybrid Native Liquid Glass Shell (SwiftUI iOS 26+ / tương thích iOS 16.0+):**
  - Thanh điều hướng trên cùng (**Top Floating Liquid Glass Bar**), thanh tab nổi phía dưới (**Floating Liquid Glass Dock** + nút chuyển nhanh Module), **Native Navigation Sheet**, và **Toast** được dựng bằng SwiftUI native dùng `GlassEffectContainer`, `.glassEffect(.regular.interactive(), in: ...)` và `.glassEffectID` morphing trên iOS 26+ (tự động fallback `.ultraThinMaterial` trên iOS 16–18).
  - Tắt lớp WebGL2 giả lập trong `WKWebView` khi chạy bằng `.ipa` để giảm tải GPU/RAM/pin, giữ toàn bộ nội dung trượt mượt phía dưới lớp kính quang học thật của hệ thống.
  - Biên dịch mặc định trên runner **`macos-26`** (Xcode 26 / iOS 26 SDK) qua GitHub Actions.
- Cầu nối native 2 chiều `iosBridge` ↔ `window.__IOS_NATIVE__`:
  - Đồng bộ tức thời Module (`Survey` / `Trimming` / `Loadable`), Tab, màn hình `Edit Vessel` / `Vessel Management`, tên tàu, bộ đếm Saved Surveys & Fleet và chế độ *Night Bridge Mode*.
  - Mở thẳng **iOS Share Sheet** (`UIActivityViewController`) cho file PDF A4 & JSON (tương thích cả iPad popover, tách thư mục tạm theo UUID an toàn cho AirDrop/Files).
  - In trực tiếp qua **AirPrint** (`UIPrintInteractionController`).
  - Phản hồi rung nhẹ (`UIImpactFeedbackGenerator`) & sao chép trực tiếp vào Clipboard hệ thống.

### Cách cài file `.ipa` unsigned lên iPhone / iPad
Vì iOS yêu cầu chữ ký ứng dụng trước khi cài `.ipa`, bạn có thể dùng một trong các công cụ sau:
- **Sideloadly** (Windows / macOS) hoặc **AltStore / SideStore**: ký bằng Apple ID miễn phí (cần làm mới mỗi 7 ngày).
- **TrollStore** (nếu máy hỗ trợ) hoặc chứng chỉ doanh nghiệp / chứng chỉ cá nhân (**ESign / Feather / Apple Developer $99/năm**): cài vĩnh viễn không cần làm mới 7 ngày.

---

## 4. Đồng bộ mã nguồn khi chỉnh sửa sau này

Nguồn chuẩn là `web/src/app-template.html` (cùng giao diện Liquid Glass tại `web/src/`). Mỗi khi chỉnh sửa xong, chạy:

```bash
npm --prefix web ci && npm --prefix web run typecheck && npm --prefix web run build
python3 scripts/build_liquid_glass.py
```

Lệnh này tự động kiểm tra TypeScript, biên dịch bundle Liquid Glass và đồng bộ đồng thời:
- `app/src/main/assets/index.html` (Android APK)
- `docs/index.html` (Web PWA)
- `ios/DraftTrim/Web/index.html` (Native iOS `.ipa`)
- `draft-survey-cargo-trimming.html` (HTML độc lập)
