# VNTraffic - Phân loại xe, đếm xe, bắt vi phạm và đọc biển số giao thông Việt Nam

[English](README.md) | **Tiếng Việt**

Phân tích video giao thông Việt Nam nhiều luồng: nhận 9 loại phương tiện, đếm xe qua vạch, bắt xe đi ngược chiều và xe vượt đèn đỏ,
đọc biển số (kể cả số sơn trên thùng xe tải), làm nét ảnh biển. Viết bằng Python theo lập trình hướng đối tượng (lớp trừu tượng, kế thừa,
tiêm phụ thuộc), có giao diện web tiếng Việt nhiều luồng và chạy bằng dòng lệnh.

> **Giấy phép:** [PolyForm Noncommercial 1.0.0](LICENSE.md). Miễn phí dùng, sửa và chia sẻ cho phát triển, nghiên cứu, học tập và mục đích phi thương mại khác. **Không được dùng thương mại** (kể cả chạy production trong doanh nghiệp). Cần giấy phép thương mại thì liên hệ tác giả qua repo này.

Repo chỉ chứa mã nguồn. Không kèm video mẫu và trọng số model: model tự tải về lần chạy đầu (khoảng 320 MB, kiểm SHA-256, lưu ở `data/weights/`);
video bạn tự đặt vào `data/samples/`.

## Chạy nhanh

```bash
git clone https://github.com/BebaOS/VNTraffic.git && cd VNTraffic
python3.12 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

python run.py web                                              # web: http://127.0.0.1:8100
python run.py analyze --source duong/dan/video.mp4 --save-video   # dòng lệnh, kết quả ở data/out/
```

Tuỳ chọn có ích: `--detector vn|coco` (mặc định `vn`: model huấn luyện cho xe máy dày đặc ở Việt Nam), `--imgsz 640|960|1280` (nhanh hay chính xác),
`--refine` (taxi, xe van, xe cứu thương), `--deblur` (khử mờ chuyển động ảnh biển), `--enhance off|auto|on` (tăng nét khi quét, mặc định `auto`),
`--ai-sr` (ảnh phụ Real-ESRGAN).

Mở web ra mạng (nhiều người xem): bắt buộc đặt mật khẩu, nếu không server từ chối chạy. Basic Auth đi qua HTTP thường là chưa mã hoá:
đặt sau một reverse proxy HTTPS (nginx, Caddy) khi dùng ngoài mạng nội bộ.

```bash
export TRAFFIC_USER=admin TRAFFIC_PASSWORD='mat-khau-dai'
python run.py web --host 0.0.0.0 --port 8100 --allow-private-urls --allowed-host may-chu.lan
# --allow-private-urls: cho camera RTSP trong mạng LAN;  --allowed-host: tên máy chủ được phép trong tiêu đề Host
```

## Chạy trên Windows

Cần: Python 3.12 64-bit (tích "Add python.exe to PATH" khi cài), Git. Tuỳ chọn: `ffmpeg` (chuyển mã định dạng lạ) và `yt-dlp` (link YouTube...):
`winget install Gyan.FFmpeg` và `winget install yt-dlp.yt-dlp` (hoặc `pip install yt-dlp`). Mở PowerShell:

```powershell
git clone https://github.com/BebaOS/VNTraffic.git
cd VNTraffic
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1          # nếu bị chặn: Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
$env:PYTHONUTF8 = "1"                  # để chữ tiếng Việt in đúng trên console
pip install -r requirements.txt
python run.py web                      # mở http://127.0.0.1:8100
```

- **GPU NVIDIA (tuỳ chọn):** cài bản PyTorch có CUDA theo hướng dẫn ở pytorch.org TRƯỚC lệnh `pip install -r requirements.txt`; không có thì chạy CPU (chậm hơn nhiều với video lớn).
- **Mật khẩu khi mở ra mạng:** PowerShell `$env:TRAFFIC_USER="admin"; $env:TRAFFIC_PASSWORD="mat-khau-dai"`; cmd `set TRAFFIC_USER=admin` rồi `set TRAFFIC_PASSWORD=mat-khau-dai`. Windows có thể hỏi cho phép tường lửa khi dùng `--host 0.0.0.0`.
- **Đường dẫn:** dùng dấu `/` hoặc đặt trong ngoặc kép, ví dụ `python run.py analyze --source "data\samples\clip.mp4"`. Trên web chỉ mở được file nằm trong thư mục `data/` (hoặc tải video lên).
- **Webcam:** nhập số `0` (hoặc `1`...) vào ô nguồn.
- Phiên bản Windows chưa được chạy thử trên máy Windows thật (tác giả dùng macOS): mã chỉ dùng API di động (`pathlib`, OpenCV, `subprocess` không qua shell). Gặp lỗi xin mở issue kèm thông báo lỗi.

## Giao diện web

Giao diện phẳng, đơn giản, chữ nền 1,2em. Mọi giải thích và cảnh báo nằm trong icon `i`: rê chuột hoặc bấm Tab để đọc. Lưới video tự chia theo số luồng: 1 luồng
thì khung to hết cỡ, 2 luồng chia 2 cột, 3 luồng chia 3, 4 luồng chia 2x2, 5 đến 9 luồng chia 3 cột, từ 10 luồng chia 4 cột (màn hình hẹp thì 1 cột).
Bảng "Biển số đã chụp" phân trang (8, 12 hoặc 24 thẻ mỗi trang), lọc được theo luồng; gỡ một luồng thì thẻ biển của luồng đó cũng bị gỡ.

## Đầu vào được hỗ trợ (thêm ngay trên web, tối đa 16 luồng cùng lúc)

| Loại | Ví dụ | Ghi chú |
|---|---|---|
| Camera trực tiếp | `rtsp://user:pass@192.168.1.10/stream1`, `rtmp://...`, `https://.../live.m3u8`, MJPEG, webcam `0` | Chạy liên tục, rớt mạng tự kết nối lại (chờ 1, 2, 4... tối đa 10 giây). RTSP đi qua TCP. |
| Link video | `https://.../giaothong.mp4`, `https://youtu.be/...` | Link thẳng tới file thì đọc như file. Link trang (YouTube, Facebook, TikTok...) cần công cụ `yt-dlp` trên máy. |
| Video tải lên | mp4, mov, m4v, avi, mkv, webm, flv, wmv, ts, mts, mpg, 3gp, ogv, asf, mxf | Codec hoặc container lạ được chuyển mã sang H.264 nếu máy có `ffmpeg`; không đọc được thì báo lỗi và xoá file. |
| File trên máy | `data/samples/...` | Chỉ trong thư mục `data/` (chặn path traversal), trừ khi bật `--allow-any-file`. |
| Video mẫu | nút "Thêm luồng demo" | Phát lặp như camera thật khi chưa có RTSP. |

Mỗi luồng có khung hình trực tiếp riêng và báo cáo thời gian thực riêng: số xe trong khung, tổng theo loại, xe qua vạch (chiều xuôi/ngược),
biển đọc được/đã chụp, biển gần nhất, và độ nét/độ sáng kèm việc đang sửa gì. Bảng biển số cập nhật ảnh khi thấy biển rõ hơn; xuất CSV.

## Tự tăng độ nét khi quét (`--enhance auto`)

`AdaptiveFrameEnhancer` đo từng khung (độ nét, độ sáng, tương phản, trên ảnh xám 480 px, làm mượt theo thời gian) và chỉ sửa khi cần:
tối thì nâng gamma, phẳng thì CLAHE, mờ thì unsharp với cường độ tỉ lệ mức mờ. Khung đã đạt thì không đụng tới. Chỉ ảnh đưa vào
bước PHÁT HIỆN được tăng nét; ảnh cắt biển để OCR và ảnh hiển thị luôn lấy từ khung gốc (đã đo trước đây: tăng nét 1 khung rồi OCR đọc sai nhiều hơn).

Đo thật trên 3 video giao thông mẫu (78 khung x 3 loại suy giảm giả lập, tỉ lệ tìm lại đúng các xe mà ảnh sạch phát hiện được, 771 xe):

| Suy giảm giả lập | Không tăng nét | Tự động | Luôn bật |
|---|---|---|---|
| Mờ (Gaussian sigma 3) | 25,3% | **35,0%** | 37,0% |
| Độ phân giải thấp (thu 0,4 lần rồi phóng) | 58,4% | **67,3%** | 65,2% |
| Tối + nhiễu | 30,0% | **35,0%** | 29,7% |

Độ chính xác (precision) giảm nhẹ ở ca mờ (89,9% xuống 82,6%). Đây là suy giảm giả lập; video suy giảm thật cần đo riêng trước khi tin con số.

## Làm nét ảnh biển số (các thành phần ghép từ repo mã nguồn mở)

Thứ tự cho ảnh người xem: ghép nhiều khung (ECC + trung vị) thành phóng to thành khử mờ chuyển động (tuỳ chọn, có bảo vệ) thành làm nét cổ điển.

| Thành phần | Nguồn | Vai trò | Đã đo |
|---|---|---|---|
| `EccMedianFuser` | thuật toán cổ điển (OpenCV ECC) | Cùng 1 biển ở nhiều khung được căn chỉnh rồi lấy trung vị: nhiễu triệt tiêu, chi tiết thật hiện rõ | Nhiễu nền giảm 19,0 xuống 8,6 (giả lập, 8 khung). Trước đây trên video thật: OCR đúng 22/27 biển khi ghép 8 khung, so với 15/27 khi chỉ làm nét 1 khung |
| `NAFNetDeblurer` | [megvii-research/NAFNet](https://github.com/megvii-research/NAFNet) (mã MIT), bản ONNX [kurzemnieks/nafnet-gopro-onnx](https://huggingface.co/kurzemnieks/nafnet-gopro-onnx) | Khử MỜ CHUYỂN ĐỘNG (xe chạy nhanh) | Biển 600 px mờ chuyển động: PSNR +6 đến +11 dB. Biển rất nhỏ (dưới 46 px) đôi khi sinh vùng rác, nên luôn bọc `GuardedRestorer` và bỏ qua ảnh hẹp dưới 96 px |
| `RealESRGANRestorer` | [xinntao/Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN) (realesr-general-x4v3, BSD-3) | Ảnh phụ siêu phân giải x4 để tham khảo | Có thể vẽ sai chữ trên biển nhỏ: không dùng làm bằng chứng |
| `ClassicalEnhancer` | OpenCV | Phóng Lanczos, khử nhiễu NLM, gamma, CLAHE, unsharp | Chạy CPU vài ms |

Đã xem xét nhưng chưa tích hợp: [AFA-Net / Joint-IRLPRNet](https://github.com/DoGunKIM93/AFA-Net-And-Joint-IRLPRNet), [License-super-resolution](https://github.com/zzxvictor/License-super-resolution),
[License-Plate-Detection-and-Image-Deblurring](https://github.com/TanviMathur21/License-Plate-Detection-and-Image-Deblurring), [CharDiff-LP](https://arxiv.org/pdf/2510.17330)
(mã nghiên cứu, chưa có trọng số ổn định hoặc không dành cho biển Việt Nam). Giới hạn vật lý: biển dưới khoảng 25 px không thuật toán nào dựng lại được chữ thật.

## Độ chính xác khi đông xe và ban đêm (đã đo)

Xe bị nhân đôi ban đêm: một xe có thể có 2 khung phát hiện khác loại (car và truck) vì chống chồng khung của YOLO chạy riêng từng loại, tạo ra
các ID phụ sống 3 đến 4 khung và các thẻ biển trùng (có cả biển đọc sai). Đã bật `agnostic_nms=True` (chống chồng khung không phân biệt loại):
clip đêm 4K từ 115 xuống 104 xe, 8 xuống 5 biển chụp (biển `61C-430.02` từ 3 thẻ còn 1); 4 clip còn lại lệch 2 đến 4 xe, số biển đọc được giữ nguyên.


Model COCO gốc ở 640 px bỏ sót phần lớn xe máy trong cảnh đông, nên mặc định là model Việt Nam ([danny2507/vn-vehicle-yolo11n](https://huggingface.co/danny2507/vn-vehicle-yolo11n), Apache-2.0)
ở 960 px, ngưỡng 0,25, kèm ByteTrack chỉnh cho cảnh đông (`vntraffic/trackers/dense.yaml`).

| Clip | COCO 640 | Việt Nam 960 | Ghi chú |
|---|---|---|---|
| Tối, 640x480 | 18 xe | **29 xe** | số xe phát hiện trên 3 khung |
| 1080p đông xe máy | 55 | **141** | như trên |
| 4K dọc | 18 | **67** (1280 px: 101) | khung trên 2500 px tự dùng cỡ suy luận 1280 |
| Tối, 150 khung chạy đủ | 34 xe, 14 lượt qua vạch (0 xe máy) | **63 xe, 35 lượt (40 xe máy)** | số xe đã chốt |
| 1080p, 150 khung chạy đủ | 47 xe, 5 lượt qua vạch | **87 xe, 11 lượt** | như trên |

Tracker `dense.yaml` (nhớ xe bị che 90 khung thay vì 30, ghép lỏng hơn, chỉ lập track mới khi chắc chắn hơn): số ID cho cùng đoạn video giảm 123 xuống 95 (1080p) và 92 xuống 67 (tối),
track ngắn dưới 3 khung giảm từ 13% xuống 5% và từ 29% xuống 15%. Thêm bước lọc: xe phải được thấy ít nhất 3 khung mới được đếm (bỏ phát hiện nhấp nháy). Xe chỉ được chốt ra CSV sau 95 khung xử lý vắng mặt (lớn hơn bộ nhớ 90 khung của tracker), nên xe bị che lâu rồi xuất hiện lại không sinh dòng thứ hai.
Chưa có số đếm thủ công làm chuẩn: các con số trên là số xe hệ thống thấy, không phải độ chính xác tuyệt đối.

## Tốc độ

Nút thắt đã đo và xử lý: khung 4K tăng nét ở độ phân giải gốc tốn 70 ms mỗi khung, nay chỉ tăng nét trên bản thu nhỏ còn 1600 px (17 ms); ghép khung biển (ECC) tốn 85 ms mỗi lần,
nay phóng vừa đủ (biển lớn không phóng thêm) và ghép cách 3 lần thấy; ảnh biển chỉ ghi lại khi rõ hơn đáng kể và ghi nguyên tử; đọc biển cứ 4 khung một lần.

| Clip (CPU, 1 luồng, có đọc biển) | COCO 640 | Việt Nam 960 |
|---|---|---|
| 1080p | 10,8 FPS | 6,7 FPS |
| 4K dọc | chưa đo riêng | 3,2 FPS |

Model chính xác hơn thì chậm hơn (khoảng 2 đến 3 lần ở bước phát hiện trên CPU); các con số trên đo trên CPU, chưa đo trên MPS/GPU. Nhiều luồng chia nhau 1 lượt suy luận tại một thời điểm nên FPS mỗi luồng
bằng tổng FPS chia số luồng. Để video không bị giật khi máy không theo kịp:

- **Phát tốc độ thật** (mặc định bật cho file): luồng chạy đúng tốc độ video, bỏ bớt tối đa 4 khung mỗi lần khi chậm, tile hiện số khung đã bỏ. Bỏ chọn để phân tích đủ mọi khung (chậm hơn nhưng đếm chính xác nhất).
- **Chất lượng phát hiện** (`--imgsz`): 640 nhanh nhất nhưng bỏ sót xe nhỏ; 1280 chính xác nhất nhưng chậm.
- Camera trực tiếp luôn xử lý khung mới nhất (khung cũ bị bỏ), không bao giờ trễ dồn.

## Loại xe

| Loại | Detector | Ghi chú |
|---|---|---|
| xe đạp, xe máy, ô tô con, xe khách / buýt, xe tải | `vn` (mặc định, 4 lớp: không có xe đạp) hoặc `coco` (YOLOv8n COCO, 5 lớp, có xe đạp) | `vn` hợp cảnh xe máy dày đặc, mưa, đêm; chọn `coco` chỉ khi cần phân biệt xe đạp và cảnh thưa |
| taxi, xe van / tải nhẹ, xe limousine, xe cứu thương | `--refine`: YOLOv8s Open Images V7 xem lại ảnh cắt của xe | Chỉ được đổi trong nhóm cho phép (ô tô thành taxi/van...), cần 2 lần đồng ý |

Chưa có: xe container, xe ba gác, xe ba bánh, xe bán tải, xe buýt tách khỏi xe khách. Muốn thêm: tự gán nhãn ảnh (CVAT) rồi
`yolo detect train data=vn_vehicles.yaml model=yolo11n.pt`, thêm 1 dòng vào `VEHICLES` và 1 lớp `LabelMapper` trong `vntraffic/taxonomy.py`.

## Đọc biển chính xác hơn: cộng xác suất từng ký tự

Model OCR đọc mỗi lần ra một chuỗi, và các cặp ký tự giống nhau (2 và 7, 0 và 8) dao động giữa các lần: bỏ phiếu theo CẢ CHUỖI có thể chọn
sai (ví dụ biển `232.48` bị chọn thành `732.48`). Nay giữ nguyên ma trận xác suất 10 ô x 37 ký tự của model, cộng dồn qua các lần đọc
(ảnh gốc và ảnh ghép nhiều khung; mỗi lần đọc phải qua cổng chặn: độ tin cậy từ 0,6 và khớp mẫu biển), rồi giải mã MỘT lần với bảng tra cứu nhẹ về
biển số Việt Nam (không phải LLM): mẫu biển hợp lệ (ô tô, xe máy), mã tỉnh có thật, biển 5 số phổ biến hơn 4 số, độ dài suy từ xác suất ký tự đệm.
Chỉ hiện biển khi độ tin cậy từ 0,45 (từ 0,38 nếu đã đọc từ 10 lần: biển vàng chữ đen). `--plate-tta` đọc thêm biến thể ảnh tăng tương phản (CLAHE): chậm hơn, đo trên mẫu thử không thêm biển đúng nào nên mặc định tắt.
Đối chiếu bằng mắt trên 26 biển thật (3 xe máy, 23 ô tô): 25/26 đúng (bỏ phiếu cả chuỗi: 24/26); biển sai còn lại là biển vàng. Mẫu nhỏ, chỉ để so sánh tương đối.

## Xe đi ngược chiều (`--flow`)

`--flow down|up|left|right` (hoặc ô "Chiều đi đúng của đường" trên web) cho biết chiều đúng theo khung hình; `--flow auto` tự học chiều chủ đạo từ
12 xe đầu tiên (đường hai chiều cân bằng thì không kết luận). Xe có hướng đi lệch từ 120 độ so với chiều đúng, 3 lần xét liên tiếp, bị
khung đỏ, đếm riêng (cột `nguoc_chieu` trong CSV) và lưu ảnh xe làm bằng chứng. Mặc định tắt: camera nhìn cả hai chiều xe chạy thì để tắt.
Chưa có clip thật chứa xe đi ngược để đo độ chính xác.

## Vượt đèn đỏ (`--redlight`)

Xe cắt VẠCH DỪNG theo chiều tiến (lên phía trên khung hình) khi đèn đã đỏ ít nhất 1 giây thì được chụp: ảnh toàn cảnh (vạch, khung xe, giờ trong
video) và ảnh xe, kèm biển số nếu đọc được; cột `vuot_den_do`, `thoi_diem_vuot_s`, `anh_vuot_den_do` trong CSV. Vị trí đèn và vạch dừng mỗi camera mỗi khác
nên phải đặt cho từng nguồn (toạ độ theo tỉ lệ 0..1 của khung hình). Ba nguồn tín hiệu đèn, ưu tiên từ trên xuống:

| Nguồn | Khi nào dùng | Cách đặt |
|---|---|---|
| Thủ công | Camera không thấy đèn, hoặc nối với bộ điều khiển đèn | web: ô "Đèn" của khung video, hoặc `POST /api/sources/{sid}/signal` với `manual=do|xanh` |
| Lịch đèn đỏ | Camera không thấy đèn nhưng biết chu kỳ | `--red-schedule 0-35,60-95` (giây của video), hoặc ô lịch trên web |
| Nhìn màu đèn | Camera thấy đèn | `--light x,y` hoặc bấm vào đèn trên khung video (có chống nhấp nháy 0,6 giây) |

```
python run.py analyze --source clip.mp4 --redlight --light 0.972,0.365 --stopline 0.02,0.6,0.98,0.6
python run.py analyze --source clip.mp4 --redlight --red-schedule 0-35,60-95 --stopline 0.1,0.8,0.9,0.8
```

Trên web: bật "Bắt xe vượt đèn đỏ" khi thêm nguồn, rồi trên khung video bấm "Chọn vị trí đèn" (bấm vào đèn) và "Vạch dừng ngang" (rê chuột tới vị trí vạch, có đường gióng nét đứt, bấm 1 lần; vạch xéo thì dùng "Vạch chéo" bấm 2 điểm). Cùng camera thì bấm "Áp cho mọi luồng"; luồng thêm sau tự dùng lại đèn và vạch lần trước (nhớ trong trình duyệt).
Chỉ tính đèn ĐỎ (vàng không tính). Rẽ phải khi đèn đỏ (được phép ở một số ngã tư) không được phân biệt, vị trí vạch dừng quyết định kết quả: người xem phải đối chiếu ảnh.

## Số sơn trên thùng xe tải (`--no-body-number` để tắt)

Xe tải thường sơn số biển lên thùng. RapidOCR (PP-OCR, ONNX, nằm sẵn trong gói pip `rapidocr-onnxruntime`) đọc mọi dòng chữ trên khung xe
tải rộng từ 140 px, chỉ nhận chuỗi đúng mẫu biển Việt Nam (và có chữ cái ở vị trí thứ 3, loại số điện thoại), bỏ phiếu qua nhiều khung.
Kết quả vào cột `bien_thung` và hiện trên thẻ biển. Đo trên clip DVR: đọc đúng `60C-027.05` (tin cậy 0,99); trong 1500 khung có 1/23 xe tải
lộ thùng sau đủ rõ. Đây là bằng chứng phụ, không thay biển chính.

## Kiến trúc (lớp và kế thừa)

```
vntraffic/
  config.py        AnalyzerOptions (tuỳ chọn mỗi nguồn), đường dẫn, ngưỡng
  taxonomy.py      VehicleClass; LabelMapper -> CocoMapper | VnMapper | Oiv7Mapper
  detection.py     VehicleDetector (ABC) -> YoloTracker -> CocoDetector | VnDetector
                   ClassRefiner (ABC) -> Oiv7Refiner
  geometry.py      CountingLine (vạch đếm, chiều xuôi/ngược)
  direction.py     FlowRule (ABC) -> FixedFlow | LearnedFlow (xe đi ngược chiều)
  signal.py        SignalSource (ABC) -> VisionSignal | ScheduleSignal | ManualSignal;  SignalMonitor;  StopLine (kế thừa CountingLine);  RedLightRule
  tracks.py        PlateState, VehicleTrack, TrackBook (chốt xe sau 95 khung xử lý vắng mặt)
  plates/
    normalizer.py  PlateNormalizer (mẫu biển VN, sửa nhầm chữ/số), PlateVoter (bỏ phiếu cả chuỗi, dự phòng)
    decoder.py     PlateDecoder (giải mã xác suất theo mẫu biển và mã tỉnh), PlateProbVoter (cộng dồn xác suất các lần đọc)
    reader.py      PlateReader (ABC) -> FastAlprReader;  TextReader (ABC) -> RapidTextReader (số sơn thùng xe tải)
    restore.py     ImageRestorer (ABC) -> ClassicalEnhancer | FrameEnhancer -> AdaptiveFrameEnhancer
                                          | NAFNetDeblurer | RealESRGANRestorer | GuardedRestorer (decorator)
                   FrameFuser (ABC) -> EccMedianFuser;  PlateRestorer (mặt tiền)
  sources.py       FrameReader (Thread, ABC) -> FileReader | LiveReader;  open_source()
  media.py         UrlResolver (ABC) -> DirectResolver | YtDlpResolver;  LinkResolver;  VideoIngest
  models.py        ModelHub (nạp model nặng 1 lần, chia sẻ cho mọi luồng)
  analyzer.py      TrafficAnalyzer (ghép tất cả; thành phần được tiêm vào nên dễ giả lập khi test)
  storage.py       CsvSink, cleanup_old (xoá dữ liệu quá hạn)
  batch.py         chạy dòng lệnh;  web/  Hub, BaseWorker -> TrafficWorker, FastAPI, giao diện
```

## Bảo mật và dữ liệu cá nhân

- **Đăng nhập:** HTTP Basic (`TRAFFIC_USER`/`TRAFFIC_PASSWORD`, so sánh thời gian hằng), khoá 1 phút sau 10 lần sai; nghe ngoài 127.0.0.1 mà không có mật khẩu thì server từ chối chạy. `/api/health` là đường duy nhất không cần đăng nhập.
- **Chống CSRF và DNS rebinding:** mọi yêu cầu ghi (POST, DELETE) phải kèm tiêu đề `X-Traffic: 1` và cùng nguồn gốc (form từ trang web khác không đặt được tiêu đề này); chạy cục bộ thì chỉ nhận Host là 127.0.0.1/localhost.
- **SSRF khi nhập link:** chỉ rtsp/rtmp/http(s); mỗi hop chuyển hướng HTTP đều được kiểm tra; xét cả IPv4 giấu trong IPv6 (NAT64, 6to4, mapped); luôn chặn link-local (169.254.x.x), CGNAT, site-local; địa chỉ nội bộ chỉ cho phép khi `--allow-private-urls` hoặc server chỉ nghe 127.0.0.1; luồng do yt-dlp trả về không bao giờ được là địa chỉ nội bộ. Giới hạn còn lại: DNS có thể đổi sau lúc kiểm tra, và playlist HLS có thể tự trỏ đoạn video tới địa chỉ khác.
- **Tải lên:** chỉ đuôi video, giới hạn dung lượng (413, kiểm cả Content-Length), ghi theo khúc, tên file làm sạch, file lỗi hoặc không thêm được thì bị xoá. Video lớn hơn 3840x2160 bị từ chối (chống "bom độ phân giải"); hàng đợi khung tự co theo cỡ khung.
- **Model:** tải qua https, kiểm SHA-256 cả khi file đã có trên đĩa (nhớ kết quả trong file `.<tên>.ok`, file bị thay thì bị xoá và tải lại), link HuggingFace ghim theo commit; Ultralytics nạp `.pt` ở chế độ an toàn (`weights_only` + danh sách lớp cho phép).
- **Web:** `/out` chỉ phục vụ ảnh `.jpg` (không CSV, vì chứa biển số và đang được ghi liên tục), ảnh được ghi nguyên tử, có `Cross-Origin-Resource-Policy: same-origin`; CSP chặt, không script hay style nội tuyến, DOM dựng bằng `textContent`; CSV chống công thức độc; link camera được che mật khẩu và token (cả trong query) ở tên, log, lỗi; lỗi gửi ra web không lộ đường dẫn máy chủ.
- **Dữ liệu cá nhân:** biển số và ảnh biển chỉ dùng trên video được phép, tự xoá sau 30 ngày (`--retention-days`, luồng dọn dữ liệu không bao giờ chết, không xoá ảnh của luồng đang chạy), giới hạn người xem. Không dùng để kết luận về hành vi hay ý định của người lái xe.

## Giới hạn đã đo

- OCR đọc đúng biển một dòng (ô tô) và hai dòng (xe máy) khi biển rộng từ khoảng 90 px; biển 40 đến 50 px bắt đầu sai; camera 640x480 ở ngã tư (biển khoảng 20 px) gần như không đọc được: cần camera từ 1080p đặt gần làn xe.
- Tốc độ: xem mục Tốc độ. Bật thêm `--refine` và `--deblur` làm chậm đáng kể trên cảnh xe máy dày đặc (khoảng 3 FPS trên CPU ở 640x480).

## Đóng góp

Hoan nghênh đóng góp theo từng module (detection, plates, restore, violations, sources, web, core). Đọc [CONTRIBUTING.vi.md](CONTRIBUTING.vi.md): `main` được bảo vệ, làm việc trên fork và nhánh ngắn hạn, pull request được duyệt theo module.
Câu hỏi và ý tưởng gửi vào [Discussions](https://github.com/BebaOS/VNTraffic/discussions), lỗi vào [Issues](https://github.com/BebaOS/VNTraffic/issues), vấn đề bảo mật theo [SECURITY.md](SECURITY.md).

## Giấy phép

Mã nguồn của VNTraffic theo [PolyForm Noncommercial License 1.0.0](LICENSE.md): **miễn phí cho phát triển, nghiên cứu, học tập và mục đích phi thương mại khác; không được dùng thương mại** (giấy phép mở mã nguồn nhưng không phải mã nguồn mở theo OSI).
Các thành phần bên thứ ba giữ nguyên giấy phép riêng và bạn phải tự tuân thủ: Ultralytics YOLO (AGPL-3.0, có điều kiện khi phân phối hoặc cung cấp dịch vụ qua mạng),
mô hình giao thông Việt Nam danny2507/vn-vehicle-yolo11n (Apache-2.0), NAFNet (mã MIT; trọng số huấn luyện trên GoPro, kiểm tra điều khoản), Real-ESRGAN (BSD-3),
fast-alpr / fast-plate-ocr / open-image-models (MIT), RapidOCR (Apache-2.0), OpenCV, PyTorch, ONNX Runtime, FastAPI.

## Ghi nhận

Ultralytics (YOLO, ByteTrack), [danny2507](https://huggingface.co/danny2507/vn-vehicle-yolo11n) (model xe Việt Nam), [ankandrew/fast-alpr](https://github.com/ankandrew/fast-alpr),
[RapidAI/RapidOCR](https://github.com/RapidAI/RapidOCR), [megvii-research/NAFNet](https://github.com/megvii-research/NAFNet), [xinntao/Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN).
