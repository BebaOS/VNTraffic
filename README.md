# VNTraffic - Vehicle classification, counting, violation detection and license-plate reading for Vietnamese traffic

**English** | [Tiếng Việt](README.vi.md)

Multi-stream analysis of Vietnamese traffic video: recognises 9 vehicle types, counts vehicles crossing a line, flags wrong-way vehicles and red-light
runners, estimates vehicle speed against per-class limits, reads license plates (including numbers painted on truck beds) and sharpens plate images. Written in Python with an object-oriented design
(abstract base classes, inheritance, dependency injection), with a multi-stream web UI (Vietnamese) and a command line.

> **License:** [PolyForm Noncommercial 1.0.0](LICENSE.md). **This code serves noncommercial research only.** Commercial use of any kind is prohibited without prior written consent (on paper or electronically) from **OmniChannel Holdings LLC - Hung Duong N. - Phone/Zalo/WhatsApp: +84943993168**. See [Research use](#research-use-read-first).

This repository contains source code only. Sample videos and model weights are not included: models are downloaded on first run (about 320 MB, SHA-256
verified, stored in `data/weights/`); put your own videos in `data/samples/`.

## Research use (read first)

- **Noncommercial only.** Research, teaching, learning and community development are allowed. Commercial use in any form (selling, paid services, production use in a business) is prohibited without prior written consent, on paper or electronically, from OmniChannel Holdings LLC - Hung Duong N. - Phone/Zalo/WhatsApp: +84943993168.
- **Community research is welcome.** Fork, adapt and share under the same license, and keep the `Required Notice` line of [LICENSE.md](LICENSE.md) in every copy.
- **Third-party licenses still apply** (see [License](#license)). Ultralytics YOLO is AGPL-3.0.
- **Personal data.** Process only footage you are allowed to process. Plates and images of vehicles and people are personal data; in Vietnam see the Law on Personal Data Protection 91/2025/QH15 (in force since 1 January 2026) and Decree 356/2025/ND-CP. Get the approvals your institution requires, restrict access, and blur plates and faces in papers, slides, datasets and issues.
- **Retention.** Violation records (and their images) and plate records are kept in MySQL for up to 10 years (`TRAFFIC_ARCHIVE_DAYS` in `.env`). Working images and uploads are deleted after 30 days (`--retention-days`). Command line results in `data/out/` are not deleted automatically. Keep data only as long as your lawful purpose needs it.
- **Not evidence.** Counts, violations, plates and speeds are machine estimates that a person must check. Do not use them for enforcement or penalties.
- **Report your setup** in publications: commit hash, detector, `--imgsz`, field of view, speed limits, and accuracy measured on your own ground truth. Cite the project with [CITATION.cff](CITATION.cff).

## Requirements

- Python 3.12 (64-bit) and Git (pip uses Git to install GeoCalib from a pinned commit).
- About 1.5 GB of disk for Python packages, plus models downloaded on first use: about 320 MB, another 116 MB when speed control measures the field of view, and 5.5 MB for `--detector coco26`.
- Internet on the first run. A CPU is enough; Apple MPS or an NVIDIA GPU is faster.
- **MySQL 8 or later** for the web UI (login and history). The command line `analyze` does not need it.
- Optional: `ffmpeg` (unusual video formats) and `yt-dlp` (web page links).
- A steady camera placed high, 1080p or better (plates need about 90 px of width).

## Quick start

```bash
git clone https://github.com/BebaOS/VNTraffic.git && cd VNTraffic
python3.12 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

python run.py web                                              # web UI: http://127.0.0.1:8100
python run.py analyze --source path/to/video.mp4 --save-video  # command line, results in data/out/
```

Useful options: `--detector vn|coco|coco26` (default `vn`, a model trained for dense Vietnamese motorbike traffic; `coco26` is YOLO26n), `--speed` (speed control, see below), `--imgsz 640|960|1280` (fast vs accurate),
`--refine` (taxi, van, ambulance), `--deblur` (motion deblur of plate images), `--enhance off|auto|on` (frame sharpening, default `auto`),
`--ai-sr` (extra Real-ESRGAN plate image), `--flow` (wrong-way), `--redlight` (red-light runners), `--no-plates`, `--no-body-number`.

## Database and login

The web UI needs MySQL 8+ and always asks you to log in. Three ways to set it up, pick one:

1. **In the browser (first run).** `python run.py web` prints a one-time link such as `http://127.0.0.1:8100/setup#token=...`. Open it on the same machine, enter your MySQL host, port, user, password and database name, accept the noncommercial terms. The tables and an `admin` account with a **random password** are created, the password is shown once, and `.env` is written (readable only by you).
2. **In the terminal.** `python run.py setup` asks for the same values (or reads `.env` / `DB_*` environment variables) and shows the random password in your terminal window (it is kept out of standard output, so it does not end up in log files).
3. **By hand.** Copy `.env.example` to `.env`, edit it, then run `python run.py setup`. The table definitions are in `sql/schema.sql`; `sql/create_app_user.sql` creates a dedicated MySQL account (recommended instead of root).

Forgot the password: `python run.py reset-password`. Change it on the Account page. Running setup again never changes existing data or passwords.

**History page** (`/history`): every vehicle with a violation (red light, speeding, wrong way) or a captured plate, filtered by year, month, day, vehicle class, violation type, plate and source, with CSV export. Records are written when the vehicle leaves the picture. If the database is down, analysis continues and records wait in memory (up to 20000). The table is partitioned by month; violation images are stored in `data/archive/year/month/day/` and are yours to back up: plan storage for them (about 200 KB per violation).

To open the server to a network, finish the setup first, then:

```bash
python run.py web --host 0.0.0.0 --port 8100 --allow-private-urls --allowed-host my-server.lan
# --allow-private-urls: allow RTSP cameras on the LAN;  --allowed-host: host names accepted in the Host header
```

Plain HTTP is not encrypted: put it behind an HTTPS reverse proxy (nginx, Caddy) outside a trusted LAN. The proxy must pass the real Host and overwrite `X-Forwarded-For`, otherwise login is refused or the lockout can be bypassed:

```nginx
location / {
    proxy_pass http://127.0.0.1:8100;
    proxy_set_header Host $host;                     # must also be given to --allowed-host
    proxy_set_header X-Forwarded-For $remote_addr;   # overwrite, never append
    proxy_set_header X-Forwarded-Proto $scheme;      # makes the session cookie Secure
}
```

## Running on Windows

You need Python 3.12 (64-bit; tick "Add python.exe to PATH") and Git (also used by pip to install GeoCalib). Optional: `ffmpeg` (transcodes unusual formats) and `yt-dlp` (YouTube etc.):
`winget install Gyan.FFmpeg` and `winget install yt-dlp.yt-dlp` (or `pip install yt-dlp`). In PowerShell:

```powershell
git clone https://github.com/BebaOS/VNTraffic.git
cd VNTraffic
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1          # if blocked: Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
$env:PYTHONUTF8 = "1"                 # so Vietnamese text prints correctly in the console
pip install -r requirements.txt
python run.py web                     # open http://127.0.0.1:8100
```

- **NVIDIA GPU (optional):** install the CUDA build of PyTorch (2.6 to 2.15) from pytorch.org BEFORE `pip install -r requirements.txt`; otherwise it runs on CPU (much slower on large videos).
- **MySQL:** install MySQL 8 (`winget install Oracle.MySQL`), then use the browser setup above. Windows may ask to allow the firewall when you use `--host 0.0.0.0`.
- **Paths:** use `/` or quote them, e.g. `python run.py analyze --source "data\samples\clip.mp4"`. In the web UI only files inside `data/` can be opened (or upload a video).
- **Webcam:** type `0` (or `1`...) as the source.
- The Windows instructions have not been run on a real Windows machine yet (the author uses macOS); the code only uses portable APIs (`pathlib`, OpenCV, `subprocess` without a shell). Please open an issue with the error message if something fails.

## Web UI

A flat, simple interface with 1.2em text. Every explanation and warning is behind an `i` icon (hover or Tab). The video grid adapts to the number of
streams: 1 stream fills the width, 2 streams use 2 columns, 3 use 3, 4 use 2x2, 5 to 9 use 3 columns, 10 or more use 4 (1 column on narrow screens).
The "captured plates" list is paginated (8, 12 or 24 cards per page) and filterable by stream; removing a stream removes its cards.

## Supported inputs (add them in the web UI, up to 16 streams at once)

| Type | Example | Notes |
|---|---|---|
| Live camera | `rtsp://user:pass@192.168.1.10/stream1`, `rtmp://...`, `https://.../live.m3u8`, MJPEG, webcam `0` | Runs continuously, reconnects after a drop (waits 1, 2, 4... up to 10 s). RTSP over TCP. |
| Video link | `https://.../traffic.mp4`, `https://youtu.be/...` | A direct file link is read like a file. Page links (YouTube, Facebook, TikTok...) need `yt-dlp` installed. |
| Uploaded video | mp4, mov, m4v, avi, mkv, webm, flv, wmv, ts, mts, mpg, 3gp, ogv, asf, mxf | Unusual codecs or containers are transcoded to H.264 if `ffmpeg` is installed; unreadable files are rejected and deleted. |
| File on disk | `data/samples/...` | Only inside `data/` (path traversal blocked) unless `--allow-any-file`. |
| Demo | "Add demo streams" button | Loops sample videos like a real camera. |

Each stream has its own live frame and real-time report: vehicles in frame, totals by class, line crossings (down/up), plates read/captured, last plate,
and sharpness/brightness with what is being corrected. The plate list refreshes an image when a clearer one is seen; CSV export.

## Adaptive sharpening while scanning (`--enhance auto`)

`AdaptiveFrameEnhancer` measures every frame (sharpness, brightness, contrast on a 480 px gray image, smoothed over time) and corrects only when needed:
dark frames get gamma, flat frames get CLAHE, blurry frames get unsharp masking proportional to the blur. Frames that are fine are left alone. Only the
image fed to DETECTION is enhanced; plate crops for OCR and display always come from the raw frame (measured earlier: sharpening a single frame makes OCR worse).

Measured on 3 sample traffic videos (78 frames x 3 simulated degradations; share of the vehicles found in the clean image that are found again; 771 vehicles):

| Simulated degradation | No sharpening | Auto | Always on |
|---|---|---|---|
| Blur (Gaussian sigma 3) | 25.3% | **35.0%** | 37.0% |
| Low resolution (shrink 0.4x then upscale) | 58.4% | **67.3%** | 65.2% |
| Dark + noise | 30.0% | **35.0%** | 29.7% |

Precision drops slightly in the blur case (89.9% to 82.6%). These are simulated degradations; real degraded video needs its own measurement.

## Plate image enhancement (components from open-source repositories)

Order for the viewer image: multi-frame fusion (ECC + median), then upscale, then motion deblur (optional, guarded), then classical sharpening.

| Component | Source | Role | Measured |
|---|---|---|---|
| `EccMedianFuser` | classical (OpenCV ECC) | The same plate across frames is aligned and median-combined: noise cancels, real detail appears | Background noise 19.0 to 8.6 (simulated, 8 frames). Earlier on real video: OCR correct on 22/27 plates with 8-frame fusion vs 15/27 with single-frame sharpening |
| `NAFNetDeblurer` | [megvii-research/NAFNet](https://github.com/megvii-research/NAFNet) (MIT code), ONNX build [kurzemnieks/nafnet-gopro-onnx](https://huggingface.co/kurzemnieks/nafnet-gopro-onnx) | MOTION blur (fast vehicles) | 600 px motion-blurred plate: PSNR +6 to +11 dB. Very small plates (under 46 px) sometimes get garbage regions, so it is always wrapped in `GuardedRestorer` and skipped below 96 px |
| `RealESRGANRestorer` | [xinntao/Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN) (realesr-general-x4v3, BSD-3) | Extra x4 super-resolution image for reference | May draw wrong characters on small plates: not evidence |
| `ClassicalEnhancer` | OpenCV | Lanczos upscale, NLM denoise, gamma, CLAHE, unsharp | A few ms on CPU |

Reviewed but not integrated: [AFA-Net / Joint-IRLPRNet](https://github.com/DoGunKIM93/AFA-Net-And-Joint-IRLPRNet), [License-super-resolution](https://github.com/zzxvictor/License-super-resolution),
[License-Plate-Detection-and-Image-Deblurring](https://github.com/TanviMathur21/License-Plate-Detection-and-Image-Deblurring), [CharDiff-LP](https://arxiv.org/pdf/2510.17330)
(research code, no stable weights, or not for Vietnamese plates). Physical limit: below roughly 25 px no algorithm can rebuild real characters.

## Accuracy in dense and night traffic (measured)

Duplicate vehicles at night: one vehicle can get 2 detection boxes of different classes (car and truck) because YOLO's non-maximum suppression runs per class,
producing extra IDs that live 3 to 4 frames and duplicate plate cards (sometimes a misread plate). `agnostic_nms=True` (class-agnostic suppression) is now on:
the 4K night clip went from 115 to 104 vehicles and 8 to 5 captured plates (plate `61C-430.02` from 3 cards to 1); the other 4 clips changed by 2 to 4 vehicles with the same number of plates read.

The stock COCO model at 640 px misses most motorbikes in dense scenes, so the default is the Vietnamese model ([danny2507/vn-vehicle-yolo11n](https://huggingface.co/danny2507/vn-vehicle-yolo11n), Apache-2.0)
at 960 px, threshold 0.25, with ByteTrack tuned for dense scenes (`vntraffic/trackers/dense.yaml`).

| Clip | COCO 640 | Vietnamese 960 | Note |
|---|---|---|---|
| Dark, 640x480 | 18 vehicles | **29** | vehicles detected on 3 frames |
| 1080p, dense motorbikes | 55 | **141** | same |
| 4K portrait | 18 | **67** (1280 px: 101) | frames above 2500 px automatically use inference size 1280 |
| Dark, 150 frames full run | 34 vehicles, 14 line crossings (0 motorbikes) | **63 vehicles, 35 crossings (40 motorbikes)** | finalised vehicles |
| 1080p, 150 frames full run | 47 vehicles, 5 crossings | **87 vehicles, 11 crossings** | same |

The `dense.yaml` tracker (remembers occluded vehicles for 90 frames instead of 30, looser matching, creates a new track only when more certain) reduced IDs on the same clip from 123 to 95 (1080p) and 92 to 67 (dark),
and tracks shorter than 3 frames from 13% to 5% and 29% to 15%. A vehicle must be seen for at least 3 frames to count (drops flickering detections). A vehicle is written to the CSV only after 95 processed frames of absence
(longer than the tracker's 90-frame memory), so a long-occluded vehicle that reappears does not create a second row. There is no manual ground-truth count: the numbers above are what the system sees, not absolute accuracy.

## Performance

Measured and fixed bottlenecks: enhancing a 4K frame at native size took 70 ms per frame, now it is done on a copy shrunk to 1600 px (17 ms); plate fusion (ECC) took 85 ms per call,
now it upsamples only as much as needed (large plates are not upsampled) and runs every 3 sightings; plate images are rewritten only when clearly better and written atomically; plates are read every 4 frames.

| Clip (CPU, 1 stream, plate reading on) | COCO 640 | Vietnamese 960 |
|---|---|---|
| 1080p | 10.8 FPS | 6.7 FPS |
| 4K portrait | not measured separately | 3.2 FPS |

The more accurate model is slower (about 2 to 3x for detection on CPU); these numbers are on CPU, not measured on MPS/GPU. Streams share one inference at a time, so per-stream FPS is total FPS divided by the number of streams.
To keep video from stuttering when the machine cannot keep up:

- **Real-time playback** (default on for files): the stream runs at video speed and skips up to 4 frames at a time when behind; the tile shows the skipped count. Untick to analyse every frame (slower, most accurate counting).
- **Detection quality** (`--imgsz`): 640 is fastest but misses small vehicles; 1280 is most accurate but slow.
- Live cameras always process the newest frame (older frames are dropped), never lagging behind.

## Vehicle classes

| Class | Detector | Notes |
|---|---|---|
| bicycle, motorbike, car, coach/bus, truck | `vn` (default, 4 classes: no bicycle) `coco` (YOLOv8n COCO) or `coco26` (YOLO26n COCO), both 5 classes with bicycle | `vn` suits dense motorbikes, rain, night; use the COCO models only for bicycles or sparse scenes. On one dense test frame `vn` found 46 vehicles, `coco` 18, `coco26` 11 |
| taxi, van / light truck, limousine, ambulance | `--refine`: YOLOv8s Open Images V7 re-inspects the vehicle crop | May only change within allowed groups (car to taxi/van...), needs 2 agreeing votes |

Not available: container truck, tricycle cargo vehicle, three-wheeler, pickup, bus separated from coach. To add: label images yourself (CVAT) then
`yolo detect train data=vn_vehicles.yaml model=yolo11n.pt`, add one line to `VEHICLES` and one `LabelMapper` class in `vntraffic/taxonomy.py`.

## More accurate plate reading: summing per-character probabilities

The OCR model returns one string per read, and look-alike characters (2 and 7, 0 and 8) flip between reads: voting on the WHOLE STRING can pick the wrong one
(e.g. plate `232.48` chosen as `732.48`). The pipeline now keeps the model's 10 x 37 probability matrix, sums it over reads (raw crops and multi-frame fusion; each read must pass a gate:
read confidence at least 0.6 and a valid plate pattern), and decodes ONCE with a light lookup table of Vietnamese plate knowledge (not an LLM): valid patterns (car, motorbike),
real province codes, 5-digit plates being more common than 4-digit, length inferred from the padding-character probability.
A plate is shown only at confidence 0.45 (0.38 after 10 or more reads: yellow plates with black text). `--plate-tta` adds a contrast-enhanced (CLAHE) variant read: slower, and it added no correct plate on the test set, so it is off by default.
Checked by eye on 26 real plates (3 motorbikes, 23 cars): 25/26 correct (whole-string voting: 24/26); the remaining miss is a yellow plate. Small sample, only for relative comparison.

## Vehicle speed control (`--speed`)

Estimates the speed of every tracked vehicle, shows it on the tracking label, and captures vehicles above the limit set for their class. There are no lines or calibration points to draw.

```bash
python run.py analyze --source clip.mp4 --speed --save-video
python run.py analyze --source clip.mp4 --speed --speed-limits motorbike=40,car=50,truck=50 --fov 60
```

In the web UI tick "Kiểm soát tốc độ" (speed control) before adding a source; limits and field of view can be changed on each running stream.

1. **Field of view** is measured from the picture by [GeoCalib](https://github.com/cvg/GeoCalib) (median of 3 frames, about 2 s each on CPU), or set by you (`--fov`, degrees along the longer side). Without GeoCalib, 70 degrees is assumed and the tile says so.
2. **Camera height and tilt** are fitted from the sizes of the vehicles seen (motorbikes and cars have nearly fixed sizes). About 30 samples are needed before speeds appear.
3. **Speed**: the bottom centre of each box is projected onto the road plane; the speed is the slope over the last 1.5 s (longer when frames are sparse).
4. **Violation**: above the class limit for 0.6 s and at least 3 measurements. The vehicle is counted once, two images are saved, and the CSV gets `toc_do_kmh`, `qua_toc_do`, `toc_do_luc_vuot_kmh`, `gioi_han_kmh`, `anh_qua_toc_do`, `anh_xe_qua_toc_do`.

Limits are per class: `motorbike`, `car` (also taxi and limousine), `van`, `truck`, `bus`, `bicycle`. Leave a class out to ignore it; ambulances are never flagged. The defaults (motorbike 40, the others 50 km/h) are only examples: set the signed limit of the road (in Vietnam, Circular 38/2024/TT-BGTVT).

Read this before using any number:

- On synthetic 3D scenes with a known camera the median error is about 1%. **That is not real-world accuracy**: no footage with known vehicle speeds has been measured.
- It assumes a static camera looking down at a flat road. On an expressway sample on a bridge approach, the estimate for one vehicle ranged from about 20 to 55 km/h depending on where it was in the picture.
- A wrong field of view scales the result: 15 to 20 degrees off moved speeds by 15 to 30% in synthetic scenes, and treating a zoom lens (about 27 degrees) as 70 degrees reads about 3 times too low.
- Vehicles far away or cut by the frame edge are not measured.

## Wrong-way vehicles (`--flow`)

`--flow down|up|left|right` (or the "Correct direction of the road" box in the UI) gives the correct direction in image terms; `--flow auto` learns the dominant direction from the first
12 vehicles (a balanced two-way road gives no conclusion). A vehicle moving 120 degrees or more away from the correct direction, over 3 consecutive checks, gets a red box,
is counted separately (`nguoc_chieu` column in the CSV) and its image is saved as evidence. Off by default: leave it off when the camera sees both directions.
No real clip with a wrong-way vehicle was available to measure accuracy.

## Red-light running (`--redlight`)

A vehicle crossing the STOP LINE in the forward direction (up the image) while the light has been red for at least 1 second is captured: a full-scene image (line, vehicle box, video time) and a vehicle image,
plus the plate if read; CSV columns `vuot_den_do`, `thoi_diem_vuot_s`, `anh_vuot_den_do`. The light position and stop line differ per camera, so set them per source (coordinates are fractions 0..1 of the frame).
Three light-signal sources, in priority order:

| Source | When to use | How to set |
|---|---|---|
| Manual | The camera cannot see the light, or you have a signal controller | UI: the "Light" box on the video tile, or `POST /api/sources/{sid}/signal` with `manual=do\|xanh` |
| Red schedule | The camera cannot see the light but the cycle is known | `--red-schedule 0-35,60-95` (video seconds), or the schedule box in the UI |
| Vision | The camera sees the light | `--light x,y` or click the light on the video tile (0.6 s anti-flicker) |

```
python run.py analyze --source clip.mp4 --redlight --light 0.972,0.365 --stopline 0.02,0.6,0.98,0.6
python run.py analyze --source clip.mp4 --redlight --red-schedule 0-35,60-95 --stopline 0.1,0.8,0.9,0.8
```

In the UI: tick "Catch red-light runners" when adding a source, then on the video tile click "Pick light position" (click the light) and "Horizontal stop line" (hover to the line position, a dashed guide follows the mouse, click once; use "Diagonal line" with 2 clicks for slanted lines).
For the same camera press "Apply to all streams"; streams added later reuse the last light and line (remembered in the browser).
Only RED counts (yellow does not). Right turn on red (allowed at some intersections) is not distinguished, and the stop-line position decides the result: a person must review the images.

## Numbers painted on truck beds (`--no-body-number` to disable)

Trucks often have the plate number painted on the bed. RapidOCR (PP-OCR, ONNX, bundled in the `rapidocr-onnxruntime` pip package) reads every text line on a truck box at least 140 px wide,
accepts only strings matching a Vietnamese plate pattern (with a letter at the 3rd position, which rejects phone numbers), and votes across frames.
The result goes to the `bien_thung` column and the plate card. Measured on a DVR clip: `60C-027.05` read correctly (confidence 0.99); in 1500 frames 1 of 23 trucks showed a clear enough rear bed. This is secondary evidence, not a replacement for the main plate.

## Architecture (classes and inheritance)

```
vntraffic/
  config.py        AnalyzerOptions (per-source options), paths, thresholds
  taxonomy.py      VehicleClass; LabelMapper -> CocoMapper | VnMapper | Oiv7Mapper
  detection.py     VehicleDetector (ABC) -> YoloTracker -> VnDetector | CocoDetector -> Coco26Detector
                   ClassRefiner (ABC) -> Oiv7Refiner
  geometry.py      CountingLine (counting line, down/up direction)
  direction.py     FlowRule (ABC) -> FixedFlow | LearnedFlow (wrong-way vehicles)
  signal.py        SignalSource (ABC) -> VisionSignal | ScheduleSignal | ManualSignal;  SignalMonitor;  StopLine (extends CountingLine);  RedLightRule
  camera.py        FovEstimator (field of view from one frame, GeoCalib)
  speed.py         SpeedEstimator (self-calibration from vehicle sizes, per-class limits)
  tracks.py        PlateState, VehicleTrack, TrackBook (finalises a vehicle after 95 processed frames of absence)
  plates/
    normalizer.py  PlateNormalizer (Vietnamese plate patterns, fixes letter/digit confusion), PlateVoter (whole-string voting, fallback)
    decoder.py     PlateDecoder (probability decoding with plate patterns and province codes), PlateProbVoter (sums probabilities over reads)
    reader.py      PlateReader (ABC) -> FastAlprReader;  TextReader (ABC) -> RapidTextReader (numbers painted on truck beds)
    restore.py     ImageRestorer (ABC) -> ClassicalEnhancer | FrameEnhancer -> AdaptiveFrameEnhancer
                                          | NAFNetDeblurer | RealESRGANRestorer | GuardedRestorer (decorator)
                   FrameFuser (ABC) -> EccMedianFuser;  PlateRestorer (facade)
  sources.py       FrameReader (Thread, ABC) -> FileReader | LiveReader;  open_source()
  media.py         UrlResolver (ABC) -> DirectResolver | YtDlpResolver;  LinkResolver;  VideoIngest
  models.py        ModelHub (loads heavy models once, shared by all streams)
  analyzer.py      TrafficAnalyzer (wires everything; components are injected so each one can be replaced)
  storage.py       CsvSink, cleanup_old (deletes expired data)
  db.py            MySQL: Store (all SQL), setup_database;  envfile.py (.env);  auth.py (scrypt, sessions)
  archive.py       Archive thread: saves vehicle records and violation images, purges old ones
  notice.py        license notice shown everywhere
  batch.py         command line;  web/  history.py (setup, login, history);  Hub, BaseWorker -> TrafficWorker, FastAPI, UI
```

## Security and personal data

- **Login:** accounts in MySQL, passwords hashed with scrypt, session cookie `HttpOnly` + `SameSite=Strict` (only its hash is stored), 1-minute lockout after 10 failures. First-run setup works only from the server machine with the one-time token. `/api/health` is the only data path without login.
- **CSRF and DNS rebinding:** every write request (POST, DELETE) needs the `X-Traffic: 1` header and a same-origin request (a form from another site cannot set it); running locally accepts only Host 127.0.0.1/localhost.
- **SSRF on link input:** only rtsp/rtmp/http(s); every HTTP redirect hop is re-checked; IPv4 hidden in IPv6 (NAT64, 6to4, mapped) is handled; link-local (169.254.x.x), CGNAT and site-local are always blocked; private addresses only with `--allow-private-urls` or when the server listens on 127.0.0.1 only; a stream returned by yt-dlp may never be a private address. Remaining limits: DNS can change after the check, and an HLS playlist can itself point segments elsewhere.
- **Uploads:** video extensions only, size limit (413, Content-Length checked too), chunked writes, sanitised names, failed or rejected files deleted. Video larger than 3840x2160 is rejected (resolution-bomb guard); the frame queue shrinks with frame size.
- **Models:** downloaded over https, SHA-256 checked even for files already on disk (result remembered in a `.<name>.ok` file; a changed file is deleted and re-downloaded), HuggingFace links pinned to a commit; Ultralytics loads `.pt` in safe mode (`weights_only` + allowed class list). The GeoCalib code is installed from a pinned git commit and its weights are SHA-256 checked.
- **Web:** `/out` serves only `.jpg` (no CSV, which holds plates and is being written continuously), images written atomically, `Cross-Origin-Resource-Policy: same-origin`; strict CSP, no inline script or style, DOM built with `textContent`; CSV formula-injection escaping; camera links are masked (password and token, including in the query) in names, logs and errors; errors sent to the web never reveal server paths.
- **Personal data:** plates and plate images only on video you are permitted to process, automatically deleted after 30 days (`--retention-days`; the cleanup thread never dies and never deletes images of running streams), viewer limits. Never use it to draw conclusions about a driver's behaviour or intent.

## Measured limits

- OCR reads one-line (car) and two-line (motorbike) plates correctly from about 90 px wide; plates 40 to 50 px start to fail; a 640x480 intersection camera (plates about 20 px) is almost unreadable: use a camera of 1080p or better placed close to the lane.
- Performance: see the Performance section. Adding `--refine` and `--deblur` slows dense motorbike scenes noticeably (about 3 FPS on CPU at 640x480).

## Contributing

Contributions are welcome, module by module (detection, plates, restore, violations, sources, web, core). Read [CONTRIBUTING.md](CONTRIBUTING.md): `main` is protected, work happens in forks and short branches, and pull requests are reviewed per module.
Questions and ideas go to [Discussions](https://github.com/BebaOS/VNTraffic/discussions), bugs to [Issues](https://github.com/BebaOS/VNTraffic/issues), security problems to [SECURITY.md](SECURITY.md).

## License

VNTraffic's own source code is under the [PolyForm Noncommercial License 1.0.0](LICENSE.md): **free for research, learning, development and other noncommercial use; commercial use is prohibited** without prior written confirmation from OmniChannel Holdings LLC (a source-available license, not an OSI open-source license).
Third-party components keep their own licenses and you must comply with them: Ultralytics YOLO including the YOLO26 weights (AGPL-3.0, with conditions when distributing or offering a network service),
GeoCalib (Apache-2.0 code, CC BY 4.0 weights), kornia (Apache-2.0), PyMySQL (MIT), cryptography (Apache-2.0/BSD),
the Vietnamese traffic model danny2507/vn-vehicle-yolo11n (Apache-2.0), NAFNet (MIT code; weights trained on GoPro, check the terms), Real-ESRGAN (BSD-3),
fast-alpr / fast-plate-ocr / open-image-models (MIT), RapidOCR (Apache-2.0), OpenCV, PyTorch, ONNX Runtime, FastAPI.

## Credits

Ultralytics (YOLO, ByteTrack), [danny2507](https://huggingface.co/danny2507/vn-vehicle-yolo11n) (Vietnamese vehicle model), [ankandrew/fast-alpr](https://github.com/ankandrew/fast-alpr),
[RapidAI/RapidOCR](https://github.com/RapidAI/RapidOCR), [megvii-research/NAFNet](https://github.com/megvii-research/NAFNet), [xinntao/Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN),
[cvg/GeoCalib](https://github.com/cvg/GeoCalib) (Veicht et al., "GeoCalib: Learning Single-image Calibration with Geometric Optimization", ECCV 2024; weights CC BY 4.0).
