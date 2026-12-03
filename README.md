# SKey

Bộ gõ **Telex** tối giản cho macOS. Làm đúng một việc: gõ tiếng Việt kiểu Telex, xuất **Unicode dựng sẵn**, gõ song ngữ Việt/Anh khi viết code, không bao giờ tự sửa chữ sau lưng bạn.

- Không gõ tắt, không bảng mã khác, không tự cập nhật.
- **Không có code kết nối mạng, không ghi lại phím gõ.**
- Icon **Vi/En** trên menu bar, phím tắt chuyển mặc định **⌥ Space**.

## Cài đặt (người dùng)

### Bằng Homebrew
```bash
brew install --cask SLyHuy/tap/skey
```

### Tải trực tiếp
SKey được phát hành **không kèm chứng chỉ Apple** (chữ ký ad-hoc), nên lần đầu cần vài bước:

1. Tải `SKey-x.y.z.dmg` (hoặc bản `.zip`) tại [trang Releases](https://github.com/SLyHuy/SKey/releases/latest). Muốn kiểm tra file thì chạy `shasum -a 256 SKey-x.y.z.dmg` và so với file `SKey-x.y.z.sha256`.
2. Mở file DMG (hoặc giải nén file zip), kéo **SKey.app** vào **Applications**.
3. Mở SKey. macOS sẽ chặn vì "không xác minh được nhà phát triển":
   vào **System Settings → Privacy & Security**, kéo xuống, bấm **Open Anyway**.
   Hoặc chạy lệnh sau trong Terminal:
   ```bash
   xattr -dr com.apple.quarantine /Applications/SKey.app
   ```
4. SKey hiện màn hình **Cài đặt SKey**: bấm **Mở cài đặt Accessibility**, bật **SKey**. SKey tự hoạt động, không cần mở lại.
5. Cũng trong màn hình đó, làm theo các mục còn dấu ⚠︎. Mỗi mục tự chuyển sang ✓ khi bạn chỉnh xong. Tất cả nằm trong **System Settings → Keyboard → Text Input → Edit…**:
   - Tắt **Correct spelling automatically**, **Capitalize words automatically**, **Show inline predictive text**.
   - Chỉ giữ **ABC**, xoá Simple Telex (bộ gõ tiếng Việt của macOS).
   - Nếu phím chuyển Vi/En của SKey trùng phím tắt đổi input source của macOS, tắt phím tắt đó trong **Keyboard Shortcuts… → Input Sources**.

   Mở lại màn hình này bất cứ lúc nào bằng menu SKey → **Hướng dẫn cài đặt…**

### Khi cập nhật phiên bản mới
Với bản ký ad-hoc, macOS coi mỗi bản build là một app khác nên **quyền Accessibility cũ không còn hiệu lực**, dù trong danh sách vẫn thấy SKey đang bật. Khi SKey hiện lại cửa sổ xin quyền, bấm **Làm mới quyền** rồi bật lại SKey. Làm tay cũng được: chọn SKey trong danh sách, bấm **−**, rồi thêm lại.

## Cách dùng

| Việc | Cách làm |
|---|---|
| Chuyển Vi/En | Phím tắt (mặc định ⌥ Space), hoặc menu **Gõ tiếng Việt** |
| Đổi phím tắt | Menu → **Phím tắt chuyển Vi/En**: ⌥ Space, ⌃ Space, ⌃ ⇧, ⌥ ⇧ |
| Luôn tiếng Anh trong một app | Mở app đó, rồi menu → **Luôn tiếng Anh trong <App>**. Mặc định đã có Spotlight và các terminal |
| Kiểu đặt dấu | Menu → **Kiểu đặt dấu**: kiểu cũ (hòa, thúy) hoặc kiểu mới (hoà, thuý) |

### Quy tắc Telex
`s f r x j` là sắc, huyền, hỏi, ngã, nặng; `z` xoá dấu. `aa ee oo` ra â ê ô; `aw ow uw` ra ă ơ ư; `uow` ra ươ; `w` đứng riêng (không có nguyên âm trước) **giữ nguyên là w**, khác Unikey, để gõ code nhanh hơn; `dd` ra đ.
Dấu gõ muộn cũng được, kể cả sau phụ âm cuối: `tieengs`, `tieesng`, `hienej` (hiện), `tiengse` (tiếng), `nguoiwf` (người), `dodongj` (động).

### Sửa dấu cho từ đã gõ
- **Bằng ⌫**: gõ `taan`, bấm cách, ⌫ để lùi về "tân", gõ `j` ra "tận". Thêm hoặc đổi dấu, đổi `d` thành `đ` (`dang ⌫ d` → đang) đều được. SKey nhớ 21 ký tự gần nhất, nên lùi qua dấu câu, vài khoảng trắng hay một từ ngắn vẫn sửa được. Chạy ở mọi app.
- **Bằng chuột hoặc phím mũi tên**: đặt con trỏ ngay **cuối** từ cần sửa rồi gõ phím dấu. SKey đọc tối đa 14 ký tự trước con trỏ qua Accessibility. Tính năng này chỉ chạy ở những app cho phép đọc chữ (hầu hết app macOS, trình duyệt); con trỏ nằm giữa từ thì SKey không động vào. Tắt được trong menu → Tuỳ chọn.
- Chỉ sửa được từ có tối đa **7 chữ cái**, độ dài tối đa của một từ tiếng Việt ("nghiêng"). Từ dài hơn là tiếng Anh, không có gì để sửa.

## Quyền riêng tư & bảo mật
Bộ gõ nhìn thấy mọi phím bạn gõ, nên SKey được thiết kế để giữ và đọc ít nhất có thể:

- **Không kết nối mạng.** Không có dòng code mạng nào, bản build không liên kết thư viện mạng. Không tự cập nhật, không thống kê.
- **Không ghi lại phím gõ.** Không ghi file, không ghi log, không dùng clipboard. Dữ liệu duy nhất lưu trên đĩa là các tuỳ chọn trong menu.
- **Bộ nhớ tạm tối đa 21 ký tự** (từ đang gõ không tính), chỉ nằm trong RAM, để sửa dấu bằng ⌫. Bị xoá ngay khi bạn click chuột, bấm phím mũi tên, dùng phím tắt hoặc chuyển app.
- **Đọc tối đa 14 ký tự trước con trỏ** qua Accessibility, chỉ một lần, sau khi bạn di chuyển con trỏ và gõ một phím dấu. Không đọc gì sau con trỏ ngoài việc kiểm tra ký tự liền sau có phải chữ cái hay không. Tắt được trong menu → Tuỳ chọn. Ngoài ra, SKey chỉ đọc bundle ID của cửa sổ đang nhận focus (không đọc chữ) để nhận diện các khung nổi như Spotlight.
- **Ô mật khẩu:** khi bạn gõ mật khẩu, macOS bật chế độ nhập an toàn (Secure Input) và không chuyển phím tới SKey, nên SKey không thấy phím và không đọc ô đó.
- **Quyền cần có:** chỉ Accessibility (để nhận phím và gửi chữ có dấu). App không xin thêm entitlement nào. Nút "Làm mới quyền" chạy `tccutil reset Accessibility com.huyly.skey`, chỉ xoá quyền của chính SKey.
- **Mã nguồn mở, không phụ thuộc thư viện ngoài:** mọi thứ SKey làm đều nằm trong repo này để bạn kiểm tra.
- **Báo lỗ hổng bảo mật:** báo riêng qua GitHub, không mở Issue công khai. Xem [SECURITY.md](SECURITY.md).

### Gõ song ngữ (viết code, comment)
- **Không tự sửa lỗi gõ tiếng Việt.** Gõ nhầm chữ (ví dụ `taank` ra "tânk") vẫn giữ nguyên để bạn bấm ⌫ sửa lại ("tân", rồi gõ `j` ra "tận") thay vì tự đổi sau lưng.
- **Tự nhận diện chuỗi không thể là tiếng Việt** để không bị thêm dấu (hoặc tự khôi phục phím gốc ngay khi phát hiện dấu hiệu chắc chắn):
  - Từ vi phạm cấu trúc âm tiết tiếng Việt (`class`, `function`, `return`, `window`, `string`, `pyspark`, `physics`…).
  - Từ CamelCase, PascalCase, tên riêng pha hoa/thường và từ viết tắt ghép chữ (`useState`, `isEmpty`, `AirPods`, `MongoDB`, `URLSession`, `AWSLambda`…).
  - Địa chỉ email, tên miền, URL, đường dẫn, tên file, định danh và toán tử code (`user@gmail.com`, `google.com`, `https://docs.google.com/forms`, `/var/log`, `main.rs`, `user_name`, `console.log`, `std::sort`, `ptr->next`, `$USER`, `--no-verify`, `user=test`, `0xbeef`, `base64`…).
  - Các cách viết tiếng Việt có dấu câu quen thuộc vẫn hoạt động bình thường: `có/không`, `cà-phê`, `500.000đ`, `@Tuấn`, `#việt`, `_chào_`, `console.log("Xin chào")`.
- Với từ tiếng Anh đơn lẻ trùng quy tắc dấu tiếng Việt, **gõ lặp phím dấu** để bỏ dấu ngay, như Unikey: `consst` → const, `usser` → user, `serrver` → server, `dataa` → data, `iff` → if, `tesst` → test, `passs` → pass, `errror` → error. Gõ lặp có hiệu lực ngay: `nex` ra nẽ, gõ thêm `x` ra nex.

## Phát triển

Yêu cầu: macOS 14 trở lên, Xcode 16 trở lên, [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
xcodegen generate            # tạo SKey.xcodeproj từ project.yml
open SKey.xcodeproj          # chạy scheme SKey → app "SKey Dev"
cd Packages/SKeyEngine && swift test   # test engine Telex
```

**Ký bản dev bằng chứng chỉ miễn phí**, để giữ quyền Accessibility qua các lần build:
1. Xcode → Settings → Accounts → thêm Apple ID (Personal Team).
2. Tạo file cấu hình local từ file mẫu:
   ```bash
   cp Config/Local.xcconfig.example Config/Local.xcconfig
   ```
   rồi điền Team ID vào `Config/Local.xcconfig`.

Bản dev dùng bundle id `com.huyly.skey.dev` (tên **SKey Dev**), tách biệt với bản release `com.huyly.skey`, nên quyền của hai bản không đè lên nhau. Không có `Local.xcconfig` thì bản dev ký ad-hoc và phải cấp lại quyền sau mỗi lần build.

**Đóng góp:** nhánh `master` được bảo vệ, mọi thay đổi đi qua pull request, kể cả của người duy trì dự án.
- Workflow **CI** (`.github/workflows/ci.yml`) chạy test engine và build app cho mỗi PR; PR chỉ merge được khi CI đạt và đã cập nhật theo `master`. CI dùng XcodeGen ghim phiên bản và kiểm tra checksum (`scripts/install-xcodegen.sh`); Dependabot tự mở PR khi các GitHub Action có bản mới.
- **Commit phải có chữ ký** (SSH hoặc GPG) và hiện nhãn **Verified** trên GitHub. Ký bằng SSH key sẵn có:
  ```bash
  git config --global gpg.format ssh
  git config --global user.signingkey ~/.ssh/id_ed25519.pub
  git config --global commit.gpgsign true
  ```
  rồi thêm key đó trên GitHub ở dạng **Signing Key** (Settings → SSH and GPG keys).

**Phát hành:** bản chính thức do GitHub Actions build, không build trên máy cá nhân, và **số phiên bản lấy từ tag git** (không ghi trong `project.yml`).
1. Vào **Actions → Release → Run workflow** (nhánh `master`), chọn phần cần nâng theo [Semantic Versioning](https://semver.org): `patch` (0.1.2 → 0.1.3, sửa lỗi), `minor` (0.1.2 → 0.2.0, tính năng mới), `major` (0.1.2 → 1.0.0, thay đổi lớn).
2. Workflow **Release** (`.github/workflows/release.yml`) tính số phiên bản mới từ tag gần nhất, chạy `scripts/release.sh` trên máy macOS của GitHub (test, build universal arm64 + x86_64, ký ad-hoc, DMG, zip, checksum), **chứng thực nguồn gốc** (build attestation), rồi tạo tag và GitHub Release với nội dung từ `.github/release-notes.md`.
3. Sau khi release xong, chạy `make homebrew` trên máy để đồng bộ `SLyHuy/homebrew-tap` với bản phát hành mới nhất.

Hoặc từ dòng lệnh:
```bash
gh workflow run release.yml -R SLyHuy/SKey -f bump=patch -f highlights="Sửa lỗi gõ ươ khi gõ nhanh"
```

**Ghi chú release** được ghép tự động từ ba phần:
- **Điểm nổi bật**: câu bạn gõ vào ô *highlights* khi bấm Run workflow (tuỳ chọn).
- **Có gì thay đổi**: danh sách PR đã merge kể từ bản trước, nhóm theo nhãn của PR (`.github/release.yml`): `enhancement` → Tính năng mới, `bug` → Sửa lỗi, `security` → Bảo mật, `documentation` → Tài liệu, còn lại → Khác. PR có nhãn `skip-changelog` và PR của Dependabot không được liệt kê. Vì vậy hãy đặt tiêu đề PR rõ ràng và gắn nhãn trước khi merge.
- **Cài đặt và kiểm tra file**: từ `.github/release-notes.md`.

Sau khi phát hành vẫn có thể sửa ghi chú trực tiếp trên trang Release của GitHub.
Đẩy tag thủ công (`git tag v1.2.3 && git push origin v1.2.3`) cũng kích hoạt workflow.

Người dùng kiểm tra file tải về được build từ repo này bằng:
```bash
gh attestation verify SKey-0.1.2.dmg -R SLyHuy/SKey
```

Muốn build thử trên máy thì chạy `./scripts/release.sh`: bản build mang số phiên bản của tag gần nhất kèm `-dev` (ví dụ `0.1.2-dev`), kết quả nằm trong `dist/`. Icon app được vẽ bằng code: sửa `scripts/make-icon.swift` rồi chạy `swift scripts/make-icon.swift`.

## Cấu trúc

```
Packages/SKeyEngine/   Engine Telex thuần Swift (không dùng AppKit) + test (Swift Testing)
  TelexEngine.swift    Nhận phím, tính lại cả từ, trả về phần cần sửa (xoá n ký tự + chèn chuỗi)
  Syllable.swift       Cấu trúc âm tiết, kiểm tra hợp lệ, vị trí dấu
  TypingSession.swift  Theo dõi ngữ cảnh trước con trỏ, sửa từ cũ, nhận diện email/tên miền/URL/code
App/
  KeyboardTap.swift    CGEventTap, tự bật lại khi macOS tắt tap, gửi phím
  KeyRouter.swift      Phân loại phím: chữ, ngắt từ, backspace, di chuyển con trỏ, phím tắt
  AppController.swift  Quyền truy cập, theo dõi app và input source, cửa sổ
```

## Giấy phép

Copyright © 2026 Huy Ly

SKey là phần mềm tự do: bạn có thể phân phối lại và/hoặc sửa đổi theo các điều khoản của **GNU General Public License phiên bản 3** (GPL-3.0) do Free Software Foundation công bố. Bất kỳ bản sửa đổi nào được phát hành cũng phải công khai mã nguồn theo cùng giấy phép, nhờ vậy người dùng luôn kiểm tra được một bộ gõ đang đọc phím của họ.

SKey được phân phối với hy vọng là hữu ích nhưng **không kèm bất kỳ bảo đảm nào**. Xem toàn văn giấy phép trong file [LICENSE](LICENSE).
