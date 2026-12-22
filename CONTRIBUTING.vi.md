# Đóng góp cho VNTraffic

[English](CONTRIBUTING.md) | **Tiếng Việt**

Cảm ơn bạn đã giúp sức. VNTraffic được chia module để nhiều người làm song song.

## Trước khi bắt đầu

1. Đọc [README](README.vi.md) và [LICENSE](LICENSE.md) (PolyForm Noncommercial 1.0.0: miễn phí cho phát triển và mục đích phi thương mại, cấm thương mại).
2. Việc lớn hơn một sửa nhỏ: mở issue hoặc Discussion trước để không ai làm trùng. Muốn nhận việc nào thì bình luận "Em nhận" trên issue đó.
3. Không đăng video, ảnh, log có biển số thật, khuôn mặt hay dữ liệu cá nhân. Hãy làm mờ hoặc mô tả bằng lời.

## Đóng góp của bạn và giấy phép

Khi gửi pull request, bạn xác nhận mã do bạn viết (hoặc bạn có quyền gửi) và:

- mã được cấp phép theo cùng giấy phép PolyForm Noncommercial 1.0.0 của dự án, và
- bạn cấp cho chủ bản quyền (OmniChannel Holdings LLC) quyền vĩnh viễn, toàn cầu, miễn phí để dùng, sửa, cấp phép lại và đổi giấy phép cho đóng góp của bạn, kể cả theo điều khoản thương mại.

Điểm thứ hai giúp nhóm duy trì sau này có thể bán giấy phép thương mại mà không phải xin lại từng người. Nếu không đồng ý, xin đừng đóng góp.
Ký xác nhận mọi commit bằng `git commit -s` (thêm dòng `Signed-off-by`, tức Developer Certificate of Origin).

## Quy trình (không có nhánh dài hạn)

`main` là nhánh dài hạn duy nhất và được bảo vệ: chỉ admin mới được đẩy hoặc sửa trực tiếp; mọi người khác gửi pull request, cần người phụ trách module duyệt và CI xanh, cấm force-push và xóa nhánh.

```bash
# 1. Fork https://github.com/BebaOS/VNTraffic rồi:
git clone https://github.com/<ban>/VNTraffic.git && cd VNTraffic
git remote add upstream https://github.com/BebaOS/VNTraffic.git

# 2. Mỗi chủ đề một nhánh ngắn hạn, tách từ main mới nhất
git fetch upstream && git switch -c feat/plates-province-codes upstream/main

# 3. Commit nhỏ, có ký
git commit -s -m "Add missing province codes to the plate decoder"

# 4. Đẩy lên fork và mở pull request vào main của BebaOS/VNTraffic
git push -u origin feat/plates-province-codes
```

- Tên nhánh: `feat/<module>-<chủ đề>`, `fix/<module>-<chủ đề>`, `docs/<chủ đề>`.
- Mỗi pull request một chủ đề, càng nhỏ càng tốt. Pull request được gộp kiểu squash.
- Giữ nhánh mới bằng `git rebase upstream/main`.

## Module

Mỗi module có nhãn `mod:...` trên issue và pull request, và người duyệt trong `.github/CODEOWNERS`.

| Module | File | Nội dung |
|---|---|---|
| `mod:detection` | `detection.py`, `taxonomy.py`, `trackers/dense.yaml` | Bộ phát hiện xe, theo dõi, ánh xạ loại xe |
| `mod:plates` | `plates/reader.py`, `plates/decoder.py`, `plates/normalizer.py` | OCR biển số, giải mã xác suất, luật biển Việt Nam, số sơn trên thùng xe tải |
| `mod:restore` | `plates/restore.py` | Làm nét khung hình và ảnh biển, khử mờ, ghép nhiều khung |
| `mod:violations` | `direction.py`, `signal.py`, `geometry.py`, `speed.py`, `camera.py` | Vạch đếm, luật đi ngược chiều, vượt đèn đỏ, đo tốc độ và giới hạn |
| `mod:sources` | `sources.py`, `media.py` | File, RTSP, link, tải lên, chuyển mã |
| `mod:web` | `web/` | Máy chủ FastAPI, bảo mật, giao diện web |
| `mod:core` | `analyzer.py`, `tracks.py`, `storage.py`, `db.py`, `auth.py`, `archive.py`, `sql/`, `models.py`, `config.py`, `batch.py`, `run.py` | Ghép nối, trạng thái từng xe, CSV, tải model, dòng lệnh |

Việc dễ để bắt đầu: thêm một `FlowRule`, `SignalSource`, `ImageRestorer` hoặc `UrlResolver` (mỗi cái là một lớp nhỏ kế thừa lớp trừu tượng), thêm loại xe (xem README), sửa lỗi Windows và Linux, bản dịch, tài liệu.

## Quy tắc mã

- Python 3.12, hướng đối tượng như mã hiện có: kế thừa lớp trừu tượng và tiêm phụ thuộc thay vì sửa thẳng vào analyzer. Xem cây kiến trúc trong README.
- Không làm yếu các biện pháp bảo mật của web (đăng nhập, tiêu đề CSRF, chặn SSRF, giới hạn tải lên, CSP, ghim mã băm model). Thay đổi ở đó cần người duy trì duyệt.
- Giữ thông báo bản quyền ở đầu mọi file nguồn (file mới cũng phải có) và các dòng `Required Notice` trong LICENSE.md. CI kiểm tra điều này.
- Không dùng gạch dài (em dash) hay gạch trung (en dash) ở bất cứ đâu (mã, chú thích, chữ giao diện, tài liệu). Dùng gạch ngang thường ` - `. CI kiểm tra điều này.
- Không commit video, ảnh, trọng số model, CSV kết quả hay dữ liệu khác. CI kiểm tra điều này.
- Chữ hiển thị trên web là tiếng Việt. Chú thích trong mã dùng tiếng Việt hoặc tiếng Anh đều được.
- Chỉ thêm thư viện khi cần, nêu lý do trong pull request và kiểm tra giấy phép của nó có hợp với dùng phi thương mại.

## Kiểm tra thay đổi

Bộ kiểm thử tự động chưa được đưa lên. Với mỗi pull request, CI chạy kiểm tra cú pháp, kiểm tra lỗi thật (tên chưa định nghĩa, `eval` hoặc lệnh shell không an toàn) và các quy tắc file ở trên (gạch dài, dữ liệu và model, dung lượng); GitHub CodeQL quét lỗi bảo mật và secret scanning chặn khóa bị đẩy lên. Tất cả phải đạt thì người duy trì mới gộp. Còn lại hãy chạy thật và mô tả trong pull request:

```bash
python run.py analyze --source clip_cua_ban.mp4 --save-video   # kết quả ở data/out/
python run.py web                                              # rồi thử trên trình duyệt
```

Nêu loại clip đã dùng (độ phân giải, ngày hay đêm), lệnh chạy, và kết quả trước và sau. Nói về độ chính xác thì đưa con số trên một clip có mô tả, không nói cảm giác. Pull request kèm thêm test rất được hoan nghênh.

## Duyệt

Người duy trì duyệt pull request, thường trong vòng một tuần. Có thể bị hỏi lại: việc duyệt nhằm vào mã, không nhằm vào bạn. Xin kiên nhẫn và lịch sự (xem [Quy tắc ứng xử](CODE_OF_CONDUCT.md)). Lỗi bảo mật gửi theo [SECURITY.md](SECURITY.md), không đăng issue công khai.
