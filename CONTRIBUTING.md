# Contributing to VNTraffic

**English** | [Tiếng Việt](CONTRIBUTING.vi.md)

Thanks for helping. VNTraffic is built so that many people can work on different modules at the same time.

## Before you start

1. Read the [README](README.md) and the [LICENSE](LICENSE.md) (PolyForm Noncommercial 1.0.0: free for development and noncommercial use, no commercial use).
2. For anything bigger than a small fix, open an issue or a Discussion first so nobody builds the same thing twice. Comment "I take this" on an issue to claim it.
3. Never post videos, images or logs that show real license plates, faces or other personal data. Blur them or describe the scene.

## Your contribution and the license

By sending a pull request you confirm that you wrote the code (or have the right to submit it) and that:

- it is licensed under the same PolyForm Noncommercial 1.0.0 license as the project, and
- you grant the copyright holder (OmniChannel Holdings LLC) a perpetual, worldwide, royalty-free license to use, modify, sublicense and relicense your contribution, including under commercial terms.

The second point lets the maintainers offer a commercial license later without asking every contributor again. If you do not agree, please do not contribute.
Sign off every commit with `git commit -s` (this adds a `Signed-off-by` line, the Developer Certificate of Origin).

## Workflow (no long-lived branches)

`main` is the only long-lived branch. It is protected: only the admin can push or change it directly; everyone else sends a pull request that needs a code-owner review and a green CI check, with no force-push or deletion.

```bash
# 1. Fork https://github.com/BebaOS/VNTraffic, then:
git clone https://github.com/<you>/VNTraffic.git && cd VNTraffic
git remote add upstream https://github.com/BebaOS/VNTraffic.git

# 2. A short-lived branch per topic, from the latest main
git fetch upstream && git switch -c feat/plates-province-codes upstream/main

# 3. Commit small, signed
git commit -s -m "Add missing province codes to the plate decoder"

# 4. Push to your fork and open a pull request to BebaOS/VNTraffic main
git push -u origin feat/plates-province-codes
```

- Branch names: `feat/<module>-<topic>`, `fix/<module>-<topic>`, `docs/<topic>`.
- One topic per pull request, as small as possible. Pull requests are squash-merged.
- Keep your branch current with `git rebase upstream/main`.

## Modules

Each module has a label (`mod:...`) on issues and pull requests and a reviewer in `.github/CODEOWNERS`.

| Module | Files | What lives there |
|---|---|---|
| `mod:detection` | `detection.py`, `taxonomy.py`, `trackers/dense.yaml` | Vehicle detectors, tracking, class mapping |
| `mod:plates` | `plates/reader.py`, `plates/decoder.py`, `plates/normalizer.py` | Plate OCR, probability decoding, Vietnamese plate rules, painted truck numbers |
| `mod:restore` | `plates/restore.py` | Frame and plate image enhancement, deblur, multi-frame fusion |
| `mod:violations` | `direction.py`, `signal.py`, `geometry.py`, `speed.py`, `camera.py` | Counting lines, wrong-way rule, red-light rule, speed estimation and limits |
| `mod:sources` | `sources.py`, `media.py` | Files, RTSP, links, uploads, transcoding |
| `mod:web` | `web/` | FastAPI server, security, web UI |
| `mod:core` | `analyzer.py`, `tracks.py`, `storage.py`, `db.py`, `auth.py`, `archive.py`, `sql/`, `models.py`, `config.py`, `batch.py`, `run.py` | Wiring, per-vehicle state, CSV, model download, command line |

Good first tasks: a new `FlowRule`, `SignalSource`, `ImageRestorer` or `UrlResolver` (each is a small class behind an abstract base), more vehicle classes (see README), Windows and Linux fixes, translations, documentation.

## Code rules

- Python 3.12, object-oriented as in the existing code: extend an abstract base class and inject dependencies instead of editing the analyzer. See the architecture tree in the README.
- Do not break the web security measures (login, CSRF header, SSRF checks, upload limits, CSP, model hash pinning). Changes there need a maintainer review.
- Keep the license notice at the top of every source file (new files need it too) and the `Required Notice` lines of LICENSE.md. CI checks this.
- Never use em dash or en dash characters anywhere (code, comments, UI text, docs). Use a plain ` - `. CI checks this.
- Do not commit videos, images, model weights, CSV output or other data. CI checks this.
- User-facing text in the web UI is Vietnamese. Code comments can be Vietnamese or English.
- Add a new dependency only when needed and say why in the pull request; check its license is compatible with noncommercial use.

## Checking your change

Automated tests are not published yet. On every pull request CI runs a syntax check, a lint for real bugs (undefined names, unsafe `eval` or shell calls), and the file rules above (dashes, data and model files, size); GitHub CodeQL scans the code for security problems, and secret scanning blocks pushed keys. All must pass before a maintainer merges. For everything else, run the real thing and describe it in the pull request:

```bash
python run.py analyze --source your_clip.mp4 --save-video     # results in data/out/
python run.py web                                             # then try it in the browser
```

Say which clip type you used (resolution, day or night), the command, and what you saw before and after. For accuracy claims, give numbers on a clip you describe, not a feeling. A pull request that adds a test is very welcome.

## Review

A maintainer reviews pull requests, usually within a week. Expect questions: reviews are about the code, not about you. Please be patient and polite (see the [Code of Conduct](CODE_OF_CONDUCT.md)). Security issues go through [SECURITY.md](SECURITY.md), not public issues.
