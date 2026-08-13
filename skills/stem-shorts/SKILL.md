---
name: stem-shorts
description: >
  Tạo video giáo dục ngắn (TikTok/Reels/Shorts, 1080x1920) dựng trên HyperFrames — 2 chế độ:
  "compare" (so sánh/phân biệt 2 khái niệm hay bị nhầm, VD "Dev vs DevOps", "K-Means vs Fuzzy
  C-Means") và "single" (giải thích 1 chủ đề duy nhất, VD "video nói về HTTP", "giải thích
  Blockchain là gì"). Dùng khi được yêu cầu "làm video so sánh X vs Y", "làm video giải
  thích/nói về X", "thêm video vào series kiến thức", hoặc bất kỳ video ngắn dạng myth-busting/
  explainer nào theo layout 4-zone cố định (eyebrow, tiêu đề mục, caption, plot thuật toán tính
  thật + công thức LaTeX) với voiceover edge-tts đồng bộ animation theo độ dài audio thật. Tự
  bootstrap toàn bộ scaffold (DESIGN.md, .env, scripts) nếu project hiện tại chưa có — không
  cần project đã setup sẵn. Không dùng cho video ngoài format 4-zone này (deck, sizzle reel
  dài, motion graphic không caption) — những loại đó route qua `/hyperframes`.
---

# Knowledge Video — compare & single-topic explainer

Đóng gói lại quy trình đã kiểm chứng thành 1 skill global, dùng được ở bất kỳ project nào — tự
tạo scaffold nếu project chưa có, hoặc dùng luôn cấu trúc có sẵn nếu project đã theo template
này. House style: GlassBox/Manim (bảng màu "Cool STEM" — nền xanh slate tối, serif, nhấn cyan,
plot thuật toán tính thật bằng Python, công thức LaTeX qua MathJax) — xem
`references/design-contract.md`.

## Bước 0 — Xác định mode và scaffold

**Mode**: hỏi/suy ra từ yêu cầu người dùng —
- **`compare`**: so sánh/phân biệt 2 khái niệm (A vs B). Plot dùng chung 1 dataset, đổi thuật
  toán theo section. Xem `references/compare-mode.md`.
- **`single`**: giải thích 1 chủ đề duy nhất. Một thuật toán/chủ đề xuyên suốt, section đi sâu
  dần. Xem `references/single-mode.md`.

**Scaffold check** (thư mục làm việc hiện tại, không phải thư mục cài plugin):

1. Tìm `DESIGN.md` + thư mục `videos/` ở root project. Có cả hai → project đã theo template,
   dùng luôn `.env`/`DESIGN.md` hiện có, **không ghi đè**.
2. Thiếu → bootstrap:
   ```bash
   cp "${CLAUDE_PLUGIN_ROOT}/skills/stem-shorts/assets/DESIGN.md.template" ./DESIGN.md
   cp "${CLAUDE_PLUGIN_ROOT}/skills/stem-shorts/assets/env.example" ./.env.example
   mkdir -p videos
   ```
   Nếu chưa có `.env` ở root, copy `.env.example` → `.env`. VO sinh qua `edge-tts` CLI (miễn
   phí, không cần API key) — kiểm `command -v edge-tts` trước khi sinh VO thật; báo lỗi rõ ràng
   cho người dùng nếu chưa cài (`pip install edge-tts` hoặc tương đương), không tự bịa
   credential nào.
3. Đọc `DESIGN.md` ở root (dù mới bootstrap hay có sẵn) — đây là hợp đồng layout/màu/font/motion
   dùng chung mọi video, **không sửa** khi tạo video mới, chỉ đổi nội dung.

## Bước 1 — Chốt nội dung với người dùng trước khi code

Hỏi/xác nhận (đề xuất phương án trước, để người dùng chọn/sửa) — chi tiết kịch bản/nhịp theo
mode ở `references/compare-mode.md` hoặc `references/single-mode.md`:

- Chủ đề (A vs B, hoặc 1 khái niệm).
- **Đi sâu, không lướt** — mặc định của skill này là một explainer **có chiều sâu**, không phải
  bản tóm tắt 60 giây. Một chủ đề đủ chất (thuật toán, cơ chế, khái niệm kỹ thuật) nên khai
  triển **~30–45 dòng caption, ~2–3 phút**. Mỗi ý lớn phải được *khai triển từng bước*: nêu →
  minh họa trực quan → **ví dụ cụ thể có số thật** → hệ quả — không gộp một ý lớn vào đúng một
  dòng rồi đi tiếp. Video ~13 dòng/60s là **mức sàn tối thiểu**, không phải đích. (Đây **không**
  mâu thuẫn với luật chống-độn ở Bước 4: đẩy *chất* thật, không giãn gap hay thêm câu rỗng.)
- **Cấu trúc section**: bao nhiêu section, tên mỗi section, dòng caption thuộc section nào. Ưu
  tiên nhiều section đi sâu dần (định nghĩa → cơ chế từng bước → công thức → ví dụ số → ưu/nhược
  → ứng dụng), mỗi section vài dòng, mỗi dòng một hình riêng.
- **Hình cho từng dòng** (không phải từng section): mỗi dòng caption cần 1 trong 8 loại hình
  (`plot`/`annotated`/`split`/`bars`/`flow`/`card`/`quantize`/`segment`) hoặc `continue` — xem
  `references/visual-pipeline.md` cho danh sách loại/thuật toán có sẵn và cách thêm mới. Không
  quá 2 dòng liên tiếp `continue` (validator chặn cứng — bài học từ video cũ giữ 1 ảnh suốt
  14 dòng). **Ưu tiên hình tính thật** (`plot` animation nhiều frame, `annotated` callout số
  thật, `split`, `bars`, `flow`) hơn `card` chữ tĩnh — `card` chỉ dùng cho câu tuyên bố
  (hook/payoff/chuyển ý), là ngoại lệ chứ không phải mặc định. Nếu >25% số dòng là `card`,
  kịch bản đang **mỏng** — thay bằng một hình minh họa được cơ chế đang nói.
- **Công thức (nếu có)**: dòng nào cần công thức LaTeX chính xác đi kèm — xem
  `references/math-pipeline.md`.

**Phát âm TTS**: nếu kịch bản có từ tiếng Anh/thuật ngữ kỹ thuật, sinh thử VO trước (qua
edge-tts, xem `references/tts.md`) rồi hỏi người dùng đọc có đúng không. Nếu sai, sửa phiên
âm tiếng Việt **chỉ trong text đưa vào TTS** (`scripts/generate-vo.mjs`) — caption hiển thị
trong `index.html` vẫn giữ chính tả gốc (VD: "Dev" → "Đép", "DevOps" → "Đép Ốp").

Đọc biến `AUTO_CREATE_VIDEO` trong `.env` root: `0`/không có (mặc định) = dừng lại xác nhận ở
các điểm trên và trước khi render; `1` = tự chốt và chạy liên tục tới khi render xong, chỉ báo
cáo khi hoàn tất hoặc gặp lỗi cứng.

## Bước 2 — Khởi tạo project video

```bash
mkdir -p videos/<slug>
cd videos/<slug>
npx --yes hyperframes@0.7.58 init <slug> --example blank --resolution portrait --non-interactive --skip-transcribe
mv <slug>/* <slug>/.[!.]* . 2>/dev/null; rmdir <slug>
rm -f CLAUDE.md AGENTS.md   # trùng bản ở root, Claude Code đọc phân cấp từ cwd lên root
```

Copy 2 script sau (nguyên văn, không sửa) vào `videos/<slug>/scripts/`:

- `assets/sync-channel.mjs` — đọc `CHANNEL` từ `.env` chung ở root, ghi vào `#eyebrow` trong
  `index.html`.
- `assets/find-python.sh.template` → `scripts/find-python.sh` (nhớ `chmod +x`) — dò
  interpreter Python chạy được renderer. Copy 2 file font đi kèm plugin vào `videos/<slug>/assets/fonts/` — **không** lấy từ font hệ
thống (thiếu glyph tiếng Việt là hỏng ngầm, chỉ lộ ra khi nhìn ảnh render):

```bash
mkdir -p assets/fonts
cp "${CLAUDE_PLUGIN_ROOT}"/skills/stem-shorts/assets/fonts/NotoSerif-{Regular,Bold}.ttf assets/fonts/
```

Thêm vào `videos/<slug>/package.json`:

```json
"scripts": {
  "sync-channel": "node scripts/sync-channel.mjs",
  "render-assets": "$(bash scripts/find-python.sh) scripts/render_visuals.py && node scripts/render-math.mjs",
  "predev": "npm run sync-channel && npm run render-assets",
  "precheck": "npm run sync-channel && npm run render-assets",
  "prerender": "npm run sync-channel && npm run render-assets",
  "prepublish": "npm run sync-channel"
}
```

`render-assets` gọi `scripts/find-python.sh` thay vì `python3` cứng: script này thử lần lượt
`$STEM_SHORTS_PYTHON` → venv của plugin (`$CLAUDE_PLUGIN_DATA/venv`) → `.venv` của project →
`$VIRTUAL_ENV` → `python3` hệ thống, và chỉ nhận interpreter **import được `matplotlib` +
`numpy`**. Không tìm thấy thì nó báo lỗi kèm cách sửa chứ không render ra rỗng.

Renderer chỉ cần `matplotlib` + `numpy` (xem `requirements.txt`) — thuật toán K-Means và
Fuzzy C-Means được viết tay trong `visual_algorithms.py` vì cần trạng thái sau *mỗi vòng lặp*,
thứ mà bản thư viện không expose. Thiếu môi trường thì chạy:
`bash "${CLAUDE_PLUGIN_ROOT}/scripts/setup.sh"`.

## Bước 3 — Sinh VO

Copy `assets/generate-vo.mjs.template` sang `videos/<slug>/scripts/generate-vo.mjs`, điền
`SECTIONS` với kịch bản đã chốt (áp dụng phiên âm TTS nếu cần) — output vẫn là file phẳng
`line-N.mp3` dù input nhóm theo section. Script gọi thẳng CLI `edge-tts` — voice mặc định
`vi-VN-NamMinhNeural`, rate mặc định `+20%`, override qua `EDGE_TTS_VOICE`/`EDGE_TTS_RATE`
trong `.env` chung ở root nếu cần (xem `references/tts.md`).

```bash
node scripts/generate-vo.mjs
```

Đọc `assets/vo/durations.json` để lấy thời lượng thật từng dòng.

## Bước 4 — Tính timing

Công thức gap chung cho cả 2 mode (chi tiết nhịp/section riêng từng mode ở
`references/compare-mode.md` / `references/single-mode.md`):

- `start[1] = 0.35`
- Cùng một section: gap = 0.2s. Chuyển section khác: gap = 0.3s.
- `capOut(n) = start[n] + dur[n] + 0.25`
- `ROOT_DURATION ≈ start[N] + dur[N] + 1.0` (N = dòng cuối, outro hold)
- **Thời lượng là hệ quả của chiều sâu kịch bản, không phải mốc phải đạt — nhưng mỏng cũng là
  lỗi, ngang với độn.** Hai lỗi ngược nhau, tránh cả hai:
  - *Độn*: giãn gap, thêm câu rỗng, lặp ý chỉ để dài ra → **cấm**. Nếu quá dài: cắt ý thừa
    hoặc tăng `EDGE_TTS_RATE` (xem `references/tts.md`), không kéo gap.
  - *Mỏng*: quá ít section, mỗi ý lớn chỉ một dòng lướt qua, không có ví dụ số thật, nhiều
    `card` chữ tĩnh → cũng là **lỗi**. Cách sửa không phải độn, mà là **khai triển thật**:
    tách cơ chế thành các bước có hình riêng, thêm một ví dụ chạy số cụ thể, thay `card` bằng
    hình tính được. Một chủ đề có chất nên ra ~30–45 dòng / ~2–3 phút (xem Bước 1).
- **Timing hình**: mỗi dòng gọi `showVisual(frames, at, until)` — `frames` là danh sách frame
  của **dòng đó** (rỗng nếu dòng là `continue`), `until` chỉ cần khi dòng có nhiều frame
  (animation), lấy từ `capOut(n)` của chính dòng đó. Không còn khái niệm "trải đều theo
  section" — mỗi dòng sở hữu cửa sổ thời gian của chính nó.

## Bước 5 — Sinh tài sản và dựng `index.html`

**Trước khi ghép HTML**, viết 2 file spec và chạy pipeline sinh tài sản:

1. `visuals.spec.json` — **một entry cho mỗi dòng caption** (không phải mỗi section): seed,
   dataset dùng chung, và với mỗi dòng — `kind` (1 trong 8 loại + `continue`), thuật toán/tham
   số, callout, formula id. Xem `references/visual-pipeline.md`.
2. `math.spec.json` — `{ id: "latex string" }` cho mỗi công thức cần. Xem
   `references/math-pipeline.md`.
3. Copy `assets/visual_algorithms.py.template` → `scripts/visual_algorithms.py`,
   `assets/visual_draw.py.template` → `scripts/visual_draw.py`,
   `assets/render_visuals.py.template` → `scripts/render_visuals.py`,
   `assets/render-math.mjs.template` → `scripts/render-math.mjs`. Nếu dùng `kind: "image"`,
   thêm `assets/gemini_image.py.template` → `scripts/gemini_image.py` (kiểm quota trước —
   xem `references/visual-pipeline.md` § "When to reach for `image`").
4. Chạy `npm run render-assets` (hoặc các lệnh riêng) — sinh `assets/visuals/*.png` +
   `visuals.manifest.json` + `assets/math/*.svg`.
5. **Xem contact sheet của `assets/visuals/*.png` bằng mắt trước khi ghép HTML** — nhiều bug
   layout (nhãn tràn khung, chữ đè lên điểm được khoanh, thiếu glyph) chỉ lộ ra khi nhìn ảnh
   thật, không phải khi script chạy không lỗi. Xem `references/visual-pipeline.md` §
   "Verify by looking".

**Rồi** copy skeleton đúng mode làm điểm khởi đầu:

- Compare: `assets/index-template-compare.html`
- Single: `assets/index-template-single.html`

Cả hai đã có sẵn `@font-face` (Noto Serif local + JetBrains Mono remote), CSS `:root` tokens,
helper JS (`showSection`/`showLine`/`showVisual`/`showFormula`) khớp `DESIGN.md` — **giữ
nguyên**, chỉ đổi các phần đánh dấu `TODO`: `<title>`, `#eyebrow` text, section titles +
caption lines (giữ wrapper `.caption-line-text`), `<img class="visual-state">` theo
`visuals.manifest.json` **của từng dòng**, `<div class="formula-state">` (một cho mỗi id công
thức khác nhau xuất hiện trong `visuals.spec.json`, không phải một cho mỗi dòng) chứa nội dung
file `.svg` (đọc trực tiếp, không dùng `<img src>`), thẻ `<audio>`, object `VO`,
`data-duration`/`ROOT_DURATION`, và lệnh gọi `showSection()` (mỗi section) +
`showLine()`/`showVisual()`/`showFormula()` (mỗi dòng). Xem `references/design-contract.md`
§ "The `continue` rule" cho cách xử lý dòng không có hình/công thức riêng.

## Bước 6 — Viết `BRIEF.md`

Bản rút gọn trong `videos/<slug>/BRIEF.md`: `## Intent` (chủ đề + góc), `## Assets` (hình theo
dòng, công thức, VO), `## Notes` (cấu trúc section). Trỏ sang `../../DESIGN.md` cho phần dùng
chung, không lặp lại mô tả layout.

## Bước 7 — Kiểm tra

```bash
npm run check
npx --yes hyperframes@0.7.58 snapshot . --frames 12
```

Nhiều frame hơn bản cũ (12 thay vì 7) vì hình đổi theo dòng dày hơn theo section. Sửa hết
error/warning. Xem `snapshots/contact-sheet.jpg` trước khi báo hoàn thành, xác nhận:
- Chữ Việt có dấu hiển thị đúng (không rụng U+1EA0-1EF9).
- Công thức hiện đúng màu accent (cyan), không tràn khung 840px.
- Không nội dung nào (title/caption/visual/formula) nằm dưới y=1540.
- Hình đổi đúng theo dòng; không đoạn nào giữ nguyên 1 hình quá 2 dòng liên tiếp (xem
  `design-contract.md` § "The `continue` rule").

Info-level `content_overlap` giữa các `.visual-state`/`.caption-line` chồng nhau là bình
thường (chỉ 1 cái hiện tại mỗi thời điểm) — xác nhận bằng snapshot trước/sau, không cần sửa
nếu cả hai đều sạch.

## Bước 8 — Cập nhật README (nếu có)

Thêm 1 dòng vào danh sách video hiện có trong `README.md` root (nếu file này tồn tại và có mục
tương ứng).

## Bước 9 — Render

`AUTO_CREATE_VIDEO=0` (mặc định): hỏi người dùng có muốn render ngay không (tốn thời gian/tài
nguyên) trước khi chạy `npm run render`. `AUTO_CREATE_VIDEO=1`: chạy luôn. Xác nhận file video
xuất hiện trong `renders/` trước khi báo hoàn thành.

## Không làm

- Không sửa `DESIGN.md` hay layout 4-zone cố định của project — mọi video dùng chung nguyên vẹn.
- Không tạo `.env` riêng cho video mới — luôn dùng chung `.env` ở root.
- Không thêm `CLAUDE.md`/`AGENTS.md` riêng trong `videos/<slug>/`.
- Không tự ý đổi độ dài video ra ngoài khoảng đã thống nhất với người dùng mà không hỏi lại.
- Không quên copy `scripts/sync-channel.mjs` + wiring `pre*` trong `package.json` (bước 2).
- Không tự gọi thẳng edge-tts REST API hay bịa credential — CLI `edge-tts` không cần key, nếu
  lỗi thì báo người dùng, không tự chuyển engine khác.
- Không strip/rewrite thuộc tính `fill` trên SVG công thức — MathJax đã tự set `currentColor`,
  strip nhầm sẽ làm công thức vô hình trên nền đen (xem `references/math-pipeline.md`).
- Không cài Manim hay LaTeX distro (texlive) — không cần thiết, `mathjax-full` đủ cho công thức.
- Không đổi seed dataset giữa các dòng trong cùng video — phá tính so sánh được của mọi hình
  với nhau.
- Không để quá 2 dòng liên tiếp `kind: "continue"` — validator của `render_visuals.py` chặn,
  đây chính là bug đã gây ra video cũ (14 dòng nhìn 1 ảnh tĩnh suốt ~60 giây).
- Không dùng `kind: "image"` (ảnh AI) cho dòng mô tả cơ chế thuật toán — chỉ dùng cho dòng
  không thể tính được. Kiểm xem ứng dụng đó có tính thật được không (`quantize`/`segment`)
  trước khi quyết định cần ảnh AI — xem `references/visual-pipeline.md`.

## Tài nguyên

- `references/design-contract.md` — hợp đồng layout 4-zone/màu/font/motion/safe-zone dùng
  chung 2 mode.
- `references/compare-mode.md` — cấu trúc section, dataset dùng chung cho video so sánh A vs B.
- `references/single-mode.md` — cấu trúc section cho video giải thích 1 chủ đề.
- `references/visual-pipeline.md` — cách viết `visuals.spec.json`, 8 loại hình, callout, cách
  thêm loại/thuật toán mới.
- `references/math-pipeline.md` — cách viết `math.spec.json`, bẫy màu `fill`, sizing công thức.
- `references/tts.md` — edge-tts CLI (voice, rate, retry, sinh VO).
- `assets/DESIGN.md.template`, `assets/env.example` — bootstrap cho project chưa có scaffold.
- `assets/index-template-compare.html`, `assets/index-template-single.html` — skeleton HTML.
- `assets/visual_algorithms.py.template`, `assets/visual_draw.py.template`,
  `assets/render_visuals.py.template` — pipeline sinh hình theo dòng.
- `assets/gemini_image.py.template` — sinh ảnh AI (chỉ cho dòng không tính được), có cache.
- `assets/render-math.mjs.template` — pipeline sinh công thức.
- `assets/generate-vo.mjs.template`, `assets/sync-channel.mjs` — script sinh VO / sync kênh.
- `assets/find-python.sh.template` — dò interpreter Python chạy được renderer.
