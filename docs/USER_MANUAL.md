# VoxWeaver Studio — User Manual / 用户手册

**[English](#english-user-manual)** · **[中文](#中文用户手册)**

This document is the full user manual for installing, configuring, running, and using VoxWeaver Studio.  
本文档为 VoxWeaver Studio 的完整用户手册，涵盖安装、配置、运行与核心功能使用。

---

# English User Manual

## 1. Introduction

VoxWeaver Studio is a **local** voice production Web UI. It runs on your machine and talks to:

- **Fish Audio** (default TTS model `s2.1-pro-free`) for speech synthesis, instant clone, and persistent voice cloning  
- **DeepSeek** (default `deepseek-v4-flash`; Studio role-split often uses `deepseek-v4-pro`) for AI text optimization and multi-role scripting  
- **ffmpeg** (local binary on `PATH`) for merging segment audio into a single file  

API keys stay on the **server** only. The browser never needs your Fish or DeepSeek secrets.

### 1.1 What you can do

| Area | Purpose |
|------|---------|
| **Workspace** | Single text (or one `.txt`) → optional AI optimize → TTS → download |
| **Batch** | Many `.txt` files → per-file AI + TTS → ZIP download |
| **Studio** | Long script → AI role split → per-role voice lock → preview/final queues → merge |
| **Voices** | Role clone history, Fish account clones, marketplace list, create persistent clones |
| **History** | Latest 50 generation records |
| **Settings** | Manual health checks (Fish / DeepSeek / ffmpeg) and editable DeepSeek prompts |

### 1.2 Project layout (high level)

```
voxweaver-studio/   (or your fork root)
  client/     Vite + React + TypeScript UI (bilingual i18n)
  server/     Express + TypeScript API
  shared/     Types, Zod schemas, pure logic
  outputs/    Generated audio, projects, voice registry (gitignored)
  uploads/    Uploaded reference audio (gitignored)
  temp/       Temporary merge/silence files (gitignored)
  docs/       This manual and other documentation
```

---

## 2. System requirements

Before install, ensure:

| Requirement | Notes |
|-------------|--------|
| **Node.js** | **18 or newer** (`node -v`) |
| **pnpm** | Project uses `pnpm` workspaces (`packageManager` field in root `package.json`) |
| **ffmpeg** | Must be on system `PATH` for multi-segment merge (Studio final queue) |
| **Network** | Outbound HTTPS to Fish Audio and DeepSeek APIs |
| **API keys** | `FISH_API_KEY` and `DEEPSEEK_API_KEY` (see §4) |

Optional but useful: a modern browser (Chrome, Edge, Firefox, Safari) for the Web UI.

---

## 3. Installation

### 3.1 Install Node.js and pnpm

1. Install Node.js 18+ from [https://nodejs.org](https://nodejs.org) or your OS package manager.  
2. Enable pnpm, for example:

```bash
corepack enable
corepack prepare pnpm@latest --activate
# or: npm install -g pnpm
```

3. Verify:

```bash
node -v    # v18.x or higher
pnpm -v
```

### 3.2 Clone or open the repository

```bash
cd /path/to/VoxWeaver
```

### 3.3 Install project dependencies

From the repository root:

```bash
pnpm install
pnpm -F @voxweaver/shared build
```

`pnpm install` links the monorepo packages (`client`, `server`, `shared`).  
Building `@voxweaver/shared` first ensures TypeScript shared types/schemas are available to the server and client.

### 3.4 Install ffmpeg

Audio merge (Studio **Final queue + merge**, and related multi-file audio work) requires ffmpeg.

| OS | Typical install |
|----|-----------------|
| **macOS** | `brew install ffmpeg` |
| **Ubuntu / Debian** | `sudo apt update && sudo apt install ffmpeg` |
| **Windows** | Download from [https://ffmpeg.org/download.html](https://ffmpeg.org/download.html) and add the `bin` folder to `PATH` |

Verify:

```bash
ffmpeg -version
```

If this command fails, the Settings health check for ffmpeg will also fail until ffmpeg is installed correctly.

---

## 4. Environment variables and API keys

### 4.1 Create your `.env` file

Copy the example file at the **repository root**:

```bash
cp .env.example .env
```

Edit `.env` with a text editor. **Do not commit** `.env` or real keys to git.

### 4.2 Required API keys

#### Fish Audio (`FISH_API_KEY`)

Used for all TTS, instant clone, and persistent clone operations.

1. Sign up at [https://fish.audio](https://fish.audio).  
2. Open the developer / API key area of your account.  
3. Create a key and set it in `.env`:

```env
FISH_API_KEY=your_fish_audio_key
```

#### DeepSeek (`DEEPSEEK_API_KEY`)

Used for AI optimize, multi-role split, coverage review, and related text features.  
You can still run pure TTS with AI mode **No optimization**, but features that call DeepSeek need this key.

1. Sign up at [https://platform.deepseek.com](https://platform.deepseek.com).  
2. Create an API key.  
3. Set it in `.env`:

```env
DEEPSEEK_API_KEY=your_deepseek_key
```

### 4.3 Full environment reference

Defaults match `.env.example`:

```env
FISH_API_KEY=your_fish_audio_key
DEEPSEEK_API_KEY=your_deepseek_key

FISH_BASE_URL=https://api.fish.audio
FISH_TTS_MODEL=s2.1-pro-free

DEEPSEEK_BASE_URL=https://api.deepseek.com
DEEPSEEK_DEFAULT_MODEL=deepseek-v4-flash

OUTPUT_DIR=outputs
UPLOAD_DIR=uploads
TEMP_DIR=temp

MAX_TXT_FILE_SIZE_MB=10
MAX_AUDIO_FILE_SIZE_MB=50
MAX_BATCH_FILES=50
MAX_PARALLEL_TTS=2
MAX_PARALLEL_AI=2

PORT=3001
CLIENT_URL=http://localhost:5173
```

| Variable | Meaning |
|----------|---------|
| `FISH_API_KEY` | Fish Audio bearer token (required for TTS/clone) |
| `DEEPSEEK_API_KEY` | DeepSeek API key (required for AI features) |
| `FISH_BASE_URL` | Fish API base URL |
| `FISH_TTS_MODEL` | TTS model header (default `s2.1-pro-free`) |
| `DEEPSEEK_BASE_URL` | DeepSeek API base URL |
| `DEEPSEEK_DEFAULT_MODEL` | Default chat model for optimize (`deepseek-v4-flash`) |
| `OUTPUT_DIR` | Relative dir for generated audio / registry (default `outputs`) |
| `UPLOAD_DIR` | Uploaded reference audio (default `uploads`) |
| `TEMP_DIR` | Temp files for merge/silence (default `temp`) |
| `MAX_TXT_FILE_SIZE_MB` | Max size per text upload |
| `MAX_AUDIO_FILE_SIZE_MB` | Max size per reference audio upload |
| `MAX_BATCH_FILES` | Cap on files per batch job |
| `MAX_PARALLEL_TTS` | Concurrent Fish TTS requests |
| `MAX_PARALLEL_AI` | Concurrent DeepSeek calls |
| `PORT` | Express server port (default `3001`) |
| `CLIENT_URL` | Frontend origin for CORS in dev (default `http://localhost:5173`) |

The server also loads `.env.local` if present (overrides / supplements). Keys are read **only on the server**.

### 4.4 Security notes

- Never put API keys in client code, screenshots, or public issues.  
- Rotate keys immediately if they leak.  
- Treat `outputs/`, `uploads/`, and `temp/` as sensitive if your scripts contain private content.  
- Persistent clones default to private visibility on Fish when created through the app’s normal flow.

---

## 5. Running the application

### 5.0 One-click activate (recommended)

**macOS:** double-click **`Start VoxWeaver.command`** in the project root (first time: right-click → **Open** if macOS blocks it).

Or:

```bash
pnpm activate
# equivalent: bash scripts/activate.sh
```

Behavior:

1. Loads Node / pnpm from nvm, Homebrew, or corepack  
2. Runs `pnpm install` if `node_modules` is missing  
3. Starts the full dev stack (or reuses it if already up)  
4. Waits until the UI answers on port **5173**  
5. Opens **http://localhost:5173** in your default browser  

Stop: **Ctrl+C** in the launcher window, or `pnpm stop`.

**Important:** In development, the app UI is **http://localhost:5173**.  
Port **3001** is the API only — a blank page at `http://localhost:3001` is expected during `pnpm dev`. Use `pnpm build && pnpm start` only when you want a single URL on 3001.

### 5.1 Development mode (hot reload)

Recommended while developing or daily local use:

```bash
cp .env.example .env   # once; then edit keys
pnpm dev
# or one-click: pnpm activate
```

What `pnpm dev` does (root script):

1. Builds `@voxweaver/shared`  
2. Starts shared watch, server dev, and client dev together  

After startup:

| Service | URL |
|---------|-----|
| **Frontend (Vite)** | [http://localhost:5173](http://localhost:5173) |
| **Backend API** | [http://localhost:3001/api](http://localhost:3001/api) |

Open the **frontend** URL in your browser for the full UI.

### 5.2 Production-style run

Build all packages, then serve the built client from Express:

```bash
pnpm build
pnpm start
```

Open [http://localhost:3001](http://localhost:3001) (same host/port as the API; static UI is served by the server).

Ensure `.env` is still present and keys are valid before `pnpm start`.

### 5.3 First-run checklist

1. `.env` has valid `FISH_API_KEY` and `DEEPSEEK_API_KEY`.  
2. `ffmpeg -version` works.  
3. Open UI → **Settings** → **Run health checks** (manual; does not auto-run on page load).  
4. Fish, DeepSeek, and ffmpeg should report healthy when keys and binaries are correct.

### 5.4 Stopping and restarting

- Dev: stop with `Ctrl+C` in the terminal running `pnpm dev`.  
- After changing `.env`, **restart the server** so new keys and limits load.

### 5.5 Tests (optional)

```bash
pnpm test
```

Integration tests mock Fish/DeepSeek and write to an isolated temp directory, not your project `outputs/`.

---

## 6. User interface overview

### 6.1 Layout

- **Left sidebar**: navigation — Workspace, Batch, Studio, Voices, History, Settings  
- **Main area**: page content  
- **Top-right of main**: **Language switcher** (中文 / English)

### 6.2 Routes

| Nav label | Path | Role |
|-----------|------|------|
| Workspace | `/` | Single-text TTS workspace |
| Batch | `/batch` | Multi-file TXT batch |
| Studio | `/studio` | Multi-role production |
| Voices | `/voices` | Clone history & voice library |
| History | `/history` | Recent jobs |
| Settings | `/settings` | Health + DeepSeek prompts |

### 6.3 Language switch

1. Look at the **top-right** of the main content header.  
2. Click **中文** or **English**.  
3. The UI strings switch immediately; preference is stored client-side (locale store).  

Default in the product is Chinese; English is available at any time.

### 6.4 Pending audio warning

Generated audio may be **ephemeral** (kept for playback until you leave the page). If you navigate away without downloading, the app may warn:

> You have audio that has not been downloaded. It will be lost if you leave.

**Always download** finished audio before leaving Workspace, Batch, Studio, or Voices preview flows.

---

## 7. Core workflow: Workspace (single text)

Path: **Workspace** `/`

### 7.1 Enter or upload text

1. Open **Workspace**.  
2. Type/paste into **Input text**, or use **Upload .txt**.  
3. Text size limits follow server `MAX_TXT_FILE_SIZE_MB` (default 10 MB).

### 7.2 Optional AI optimization

1. Choose **AI optimization mode**:  
   - **No optimization** — skip DeepSeek; TTS uses your text as-is  
   - **Light** / **Expressive** / **Narration** / **Multi-role split** / **Custom prompt**  
2. Optionally pick a **DeepSeek model**.  
3. For custom mode, fill **Custom prompt**.  
4. Click **AI Optimize**.  
5. Review **Optimized / TTS Text**; edit freely before synthesis.  
6. You can **Download optimized text** for archival.

Prompts for modes can be customized under **Settings** (see §12).

### 7.3 Emotion / style cues (Fish S2)

Use the emotion/style **bracket tag toolbar** when available to insert cues such as `[happy]`, `[sad]`, `[calm]` into TTS text. Fish S2 models respond to these tags; prefer tags at the start of lines/segments when following Settings prompt guidance.

### 7.4 Voice binding

Open **Voice Binding** and choose one type:

| Type | When to use |
|------|-------------|
| **Default voice** | Fish default voice (no custom clone) |
| **reference_id** | Paste a known Fish voice / model `_id` from Voices or Fish dashboard |
| **Instant clone** | Upload reference audio + accurate transcripts; sent via MessagePack at generate time |
| **Persistent clone** | Use a previously trained clone (`state === trained`) |

For **instant clone**:

1. Prepare short, clear sample audio.  
2. Provide **accurate transcripts** for each sample.  
3. Upload references before generating (server stores file ids).  

### 7.5 Fish TTS parameters

Expand **Fish TTS Parameters (s2.1-pro-free)** (collapsed by default).  

Presets (examples):

- High-quality narration  
- Quick preview  
- Real-time  
- Long-text stable  

Common parameters:

| Parameter | Role | Typical default |
|-----------|------|-----------------|
| `format` | mp3 / wav / pcm / opus | mp3 |
| `sample_rate` | Output sample rate | 44100 |
| `mp3_bitrate` | 64 / 128 / 192 | 128 |
| `latency` | normal / balanced / low | normal |
| `temperature` | Expression variation 0–1 | 0.7 |
| `top_p` | Nucleus sampling | 0.7 |
| `prosody.speed` | Speech speed | 1.0 |
| `chunk_length` | Chunk size 100–300 | 300 |
| `normalize` | Text normalization | true |

Use **Reset defaults** when needed. **Copy curl** can help debug the equivalent Fish request (never paste real keys into shared curl logs).

### 7.6 Generate and download

1. Click **Generate Audio**.  
2. Wait for the player; preview in-page.  
3. Click **Download audio** — filenames use a timestamp pattern like `YYYYMMDD-HHMMSS-first20chars.mp3`.  
4. Download before navigating away.

---

## 8. Core workflow: Batch (multiple TXT)

Path: **Batch** `/batch`

### 8.1 Upload files

1. Open **Batch**.  
2. **Upload multiple .txt files** (count capped by `MAX_BATCH_FILES`, default 50).  
3. Note: **AI optimization (light mode) runs on upload by default** (see UI hint).

### 8.2 Review optimized text per file

- Each file shows **Optimized / TTS text**.  
- You can download original text where offered.  
- Status line style: `AI: … · TTS: …`.

### 8.3 Voice binding

- Prefer **Use global voice binding** for one voice across all files.  
- Or configure binding **per file** when needed.  
- If a file uses instant clone / reference upload, upload that file’s reference audio **before** batch generate.

### 8.4 Generate ZIP

1. Click **Batch generate & ZIP**.  
2. Wait for generation; a download of `batch-output.zip` (or equivalent) should start.  
3. Use **Download ZIP** if you need to fetch again while still on the page.

---

## 9. Core workflow: Multi-Role Studio

Path: **Studio** `/studio`

This is the full multi-character pipeline: split → bind voices → preview → final merge.

### 9.1 Paste long text and split roles

1. Paste the script into **Long text**.  
2. Choose **AI role-split model**:  
   - `deepseek-v4-pro` (recommended)  
   - `deepseek-v4-flash`  
3. Optionally enable **Auto AI review after split**.  
4. Click **AI split roles**.  
5. Wait until roles and segments appear. Coverage may show as pre-split percentage; incomplete splits may be flagged.

### 9.2 AI review (coverage)

If auto-review is off, or after split:

1. Click **AI review** to look for missing segments.  
2. Check **Coverage check** readouts (before/after review, segment counts).

### 9.3 Per-role voice audition and lock

For each role:

1. Set **Sample text** (default sample line is available).  
2. **Audition** generates a short sample (style tags may be injected from role style).  
3. **Regenerate** if needed.  
4. **Lock as role voice** — creates/saves a **persistent** clone and records it in **Voices → Role clone history** (style + sample text preserved).  
5. Wait until clone **state is `trained`** before relying on it for final batch of segments.  
6. **Unlock & reselect** if you need to change the binding.  
7. Manual path: expand **Manual reference_id / upload reference audio** for advanced binding without locking.

Errors you may see:

- Upload reference audio for role before generating (if binding requires samples).  
- Role clone still training — wait until `trained`.

### 9.4 Preview queue vs Final queue

| Action | Purpose |
|--------|---------|
| **Preview queue** | Generate segment audio for listening; iterate faster |
| **Final queue + merge** | Generate final segments and **merge** with ffmpeg into one file |

For each queue:

- Watch segment status (role, segment, preview/download, regenerate).  
- Download individual segments if needed.  
- On final success: **Download merged audio** and any project exports listed under **Merged output & exports**.

### 9.5 Studio tips

- Use **pro** model for complex multi-speaker scripts.  
- Lock voices after you like the audition — history avoids re-cloning the same role repeatedly.  
- Incomplete coverage → run **AI review** before final merge.  
- Download merged audio before leaving the page.

---

## 10. Core workflow: Voices

Path: **Voices** `/voices`

### 10.1 Role clone history

- Populated when you **Lock as role voice** in Studio.  
- Stores clone id, style, and sample text.  
- **Refresh status** syncs training state (lists load in stages; status sync is manual).  
- **Remove record** deletes the **local registry entry only**, not the Fish cloud model.  
- Same `role_id` upserts to one history record (avoid duplicates by removing extras if you see old data).

### 10.2 My clones (Fish account)

- Lists personal clones from your Fish account.  
- **Refresh lists** to reload.  
- Only **`state=trained`** voices should be used for batch/studio generation.

### 10.3 Marketplace voices

- System/public voices returned by Fish (if any).  
- Select a voice to copy **reference_id** for binding elsewhere.

### 10.4 Create persistent clone from samples

1. Under **Create persistent clone from samples**, choose **Sample audio files**.  
2. Enter accurate **transcript** for each file.  
3. Click **Create clone (train_mode: fast)**.  
4. Poll / **Refresh status** / **Check training status** until trained.  
5. **Preview clone** with sample text; download preview if desired.

### 10.5 Update / delete

Where offered:

- **Update metadata** for title/description on Fish models.  
- **Delete voice** removes the remote model (use carefully).  
- Local **Remove record** is independent of Fish deletion.

### 10.6 Using a voice elsewhere

1. Copy `_id` / **reference_id**.  
2. In Workspace, Batch, or Studio manual binding, set type to **reference_id** and paste.  

---

## 11. Core workflow: History

Path: **History** `/history`

- Shows recent generation-related records.  
- **Only the latest 50** are kept; older entries are removed automatically.  
- Expand **Details** (collapsed by default) for more information.  
- **Delete** removes an individual record when available.

History is local to your server’s storage under the configured output/history paths—not a cloud account.

---

## 12. Core workflow: Settings

Path: **Settings** `/settings`

### 12.1 Health checks (manual)

Important: **Opening Settings does not auto-probe**.

1. Read configured model labels (Fish model, DeepSeek default).  
2. Click **Run health checks**.  
3. Wait for Fish, DeepSeek, and ffmpeg status.  
4. If not checked yet, the UI shows a pending message until you click the button.

Use this after install, after changing `.env`, or when TTS/AI fails unexpectedly.

### 12.2 DeepSeek prompts

Editable prompts:

- System prompt  
- Multi-role review extra rules  
- Light / Expressive / Narration / Multi-role split mode prompts  

Guidance in UI: `tts_text` should start with Fish S2 bracket tags such as `[happy]`, `[sad]`, or `[calm]` when the pipeline expects tagged speech.

Actions:

- **Save prompts** — applies on the next AI optimize / role split / batch optimize  
- **Restore defaults** — reset to built-in prompts  

### 12.3 Full config JSON

**Full config JSON** (if shown) is for inspection of non-secret runtime configuration. Secrets should never appear in the client; keys remain server-side.

---

## 13. Voice cloning concepts (summary)

| Mode | Persistence | How |
|------|-------------|-----|
| **Default** | N/A | Fish default voice |
| **reference_id** | Reuse existing model id | Paste `_id` |
| **Instant clone** | Per request / session style | Upload samples + transcript; MessagePack to Fish at generate |
| **Persistent clone** | Trained model on Fish | Voices page create, or Studio **Lock as role voice** (`train_mode: fast`) |

Best practices:

- Accurate transcripts improve clone quality.  
- Wait for `trained` before large batch/final jobs.  
- Keep sample audio clear, mono-friendly, moderate length.  
- Do not share sample audio or transcripts publicly if content is private.

---

## 14. Troubleshooting

| Symptom | What to do |
|---------|------------|
| `FISH_API_KEY is not configured` | Set key in `.env`, restart server |
| `DEEPSEEK_API_KEY is not configured` | Set key in `.env`, restart server |
| `ffmpeg is not installed` | Install ffmpeg; verify `ffmpeg -version`; re-run Settings health check |
| Fish **401** / **402** | Invalid key or insufficient account balance/quota |
| DeepSeek errors | Check key, model name, and network; try Settings health check |
| Clone stuck in `training` | Voices → **Refresh status**; wait; do not final-generate yet |
| Duplicate roles in clone history | Remove extras; same `role_id` should upsert one record |
| Audio missing after navigation | Ephemeral playback — always download first |
| Batch fails needing reference | Upload reference audio for the file/role before generate |
| Port in use | Change `PORT` or free 3001 / 5173 |
| CORS / blank API in dev | Ensure `CLIENT_URL=http://localhost:5173` and both `pnpm dev` processes run |
| UI loads but AI does nothing | AI mode may be “No optimization”, or DeepSeek key/health failed |
| `pnpm test` seems to add fake data | Tests use isolated temp dirs; should not pollute project `outputs/` |

### 14.1 Restart hygiene

After any of: new API key, new ffmpeg install, changed limits in `.env` → restart `pnpm dev` or `pnpm start`.

### 14.2 Getting support materials

From Settings, run health checks and note which of Fish / DeepSeek / ffmpeg fails.  
Do not paste full API keys into support tickets—only redacted error messages and HTTP status codes.

---

## 15. Security and privacy (English)

- Keep `.env` local; gitignore should exclude `.env*` except `.env.example`.  
- All Fish and DeepSeek traffic goes through the Express backend.  
- Generated media and registry JSON live under local `outputs/`.  
- Comply with [Fish Audio](https://fish.audio) and [DeepSeek](https://platform.deepseek.com) terms of service.  
- This tool is intended for **local** development and production of audio you have rights to process.

---

## 16. Quick reference commands

```bash
# Install
pnpm install
pnpm -F @voxweaver/shared build

# Configure
cp .env.example .env   # edit keys

# Dev
pnpm dev
# → http://localhost:5173  (UI)
# → http://localhost:3001/api  (API)

# Production-style
pnpm build && pnpm start
# → http://localhost:3001

# Tests
pnpm test

# ffmpeg check
ffmpeg -version
```

---

# 中文用户手册

## 1. 简介

VoxWeaver Studio 是一款**本地运行**的语音制作 Web 界面。程序在您的电脑上启动，并调用：

- **Fish Audio**（默认 TTS 模型 `s2.1-pro-free`）：语音合成、即时克隆、持久音色克隆  
- **DeepSeek**（默认 `deepseek-v4-flash`；多角色分镜常用 `deepseek-v4-pro`）：文本 AI 优化与多角色拆分  
- **ffmpeg**（系统 `PATH` 中的本地程序）：将多段音频合并为完整成品  

API 密钥**仅保存在服务端**，浏览器端无需、也不应写入 Fish / DeepSeek 密钥。

### 1.1 能做什么

| 模块 | 用途 |
|------|------|
| **工作台** | 单段文本（或单个 `.txt`）→ 可选 AI 优化 → TTS → 下载 |
| **批量生成** | 多个 `.txt` → 逐文件 AI + TTS → 打包 ZIP 下载 |
| **多角色工作室** | 长剧本 → AI 分角色 → 逐角色锁定音色 → 预览/终稿队列 → 合并 |
| **音色库** | 角色克隆历史、Fish 账户克隆、市场音色、创建持久克隆 |
| **历史记录** | 最近 50 条生成相关记录 |
| **设置** | 手动健康检查（Fish / DeepSeek / ffmpeg）与 DeepSeek 提示词编辑 |

### 1.2 项目结构（概览）

```
voxweaver-studio/   （或本仓库根目录）
  client/     Vite + React + TypeScript 前端（中英文 i18n）
  server/     Express + TypeScript API
  shared/     类型、Zod 校验、纯逻辑
  outputs/    生成音频、项目、音色注册表（已 gitignore）
  uploads/    上传的参考音频（已 gitignore）
  temp/       合并/静音等临时文件（已 gitignore）
  docs/       本手册及其他文档
```

---

## 2. 系统要求

安装前请确认：

| 要求 | 说明 |
|------|------|
| **Node.js** | **18 及以上**（`node -v`） |
| **pnpm** | 本项目为 pnpm monorepo（见根目录 `package.json` 的 `packageManager`） |
| **ffmpeg** | 需在系统 `PATH` 中，用于多片段合并（工作室终稿队列） |
| **网络** | 可访问 Fish Audio 与 DeepSeek 的 HTTPS API |
| **API 密钥** | `FISH_API_KEY` 与 `DEEPSEEK_API_KEY`（见第 4 节） |

建议使用现代浏览器（Chrome、Edge、Firefox、Safari）访问 Web 界面。

---

## 3. 安装

### 3.1 安装 Node.js 与 pnpm

1. 从 [https://nodejs.org](https://nodejs.org) 或系统包管理器安装 Node.js 18+。  
2. 启用 pnpm，例如：

```bash
corepack enable
corepack prepare pnpm@latest --activate
# 或：npm install -g pnpm
```

3. 验证：

```bash
node -v    # v18.x 或更高
pnpm -v
```

### 3.2 获取代码

```bash
cd /path/to/VoxWeaver
```

### 3.3 安装项目依赖

在仓库根目录执行：

```bash
pnpm install
pnpm -F @voxweaver/shared build
```

`pnpm install` 会安装并链接 monorepo 中的 `client`、`server`、`shared`。  
先构建 `@voxweaver/shared`，可确保前后端共享类型与校验逻辑可用。

### 3.4 安装 ffmpeg

多片段合并（工作室 **终稿队列 + 合并** 等）依赖 ffmpeg。

| 系统 | 常见安装方式 |
|------|----------------|
| **macOS** | `brew install ffmpeg` |
| **Ubuntu / Debian** | `sudo apt update && sudo apt install ffmpeg` |
| **Windows** | 从 [https://ffmpeg.org/download.html](https://ffmpeg.org/download.html) 下载，并将 `bin` 加入 `PATH` |

验证：

```bash
ffmpeg -version
```

若该命令失败，设置页中的 ffmpeg 健康检查也会失败，请先修好 PATH。

---

## 4. 环境变量与 API 密钥

### 4.1 创建 `.env` 文件

在**仓库根目录**复制示例：

```bash
cp .env.example .env
```

用文本编辑器填写密钥。**切勿**将 `.env` 或真实密钥提交到 git。

### 4.2 必需的 API 密钥

#### Fish Audio（`FISH_API_KEY`）

用于全部 TTS、即时克隆与持久克隆。

1. 注册 [https://fish.audio](https://fish.audio)。  
2. 在开发者/API 密钥区域创建密钥。  
3. 写入 `.env`：

```env
FISH_API_KEY=你的_fish_密钥
```

#### DeepSeek（`DEEPSEEK_API_KEY`）

用于 AI 优化、多角色拆分、覆盖复查等文本能力。  
若选择 AI 模式为 **不优化**，可直接 TTS，但所有调用 DeepSeek 的功能都需要此密钥。

1. 注册 [https://platform.deepseek.com](https://platform.deepseek.com)。  
2. 创建 API Key。  
3. 写入 `.env`：

```env
DEEPSEEK_API_KEY=你的_deepseek_密钥
```

### 4.3 环境变量一览

默认值与 `.env.example` 一致：

```env
FISH_API_KEY=your_fish_audio_key
DEEPSEEK_API_KEY=your_deepseek_key

FISH_BASE_URL=https://api.fish.audio
FISH_TTS_MODEL=s2.1-pro-free

DEEPSEEK_BASE_URL=https://api.deepseek.com
DEEPSEEK_DEFAULT_MODEL=deepseek-v4-flash

OUTPUT_DIR=outputs
UPLOAD_DIR=uploads
TEMP_DIR=temp

MAX_TXT_FILE_SIZE_MB=10
MAX_AUDIO_FILE_SIZE_MB=50
MAX_BATCH_FILES=50
MAX_PARALLEL_TTS=2
MAX_PARALLEL_AI=2

PORT=3001
CLIENT_URL=http://localhost:5173
```

| 变量 | 含义 |
|------|------|
| `FISH_API_KEY` | Fish Audio 令牌（TTS/克隆必需） |
| `DEEPSEEK_API_KEY` | DeepSeek 密钥（AI 功能必需） |
| `FISH_BASE_URL` | Fish API 根地址 |
| `FISH_TTS_MODEL` | TTS 模型（默认 `s2.1-pro-free`） |
| `DEEPSEEK_BASE_URL` | DeepSeek API 根地址 |
| `DEEPSEEK_DEFAULT_MODEL` | 默认对话模型（`deepseek-v4-flash`） |
| `OUTPUT_DIR` | 生成物目录（默认 `outputs`） |
| `UPLOAD_DIR` | 参考音频上传目录（默认 `uploads`） |
| `TEMP_DIR` | 临时合并目录（默认 `temp`） |
| `MAX_TXT_FILE_SIZE_MB` | 单个文本上传上限 |
| `MAX_AUDIO_FILE_SIZE_MB` | 单个参考音频上限 |
| `MAX_BATCH_FILES` | 单次批量文件数上限 |
| `MAX_PARALLEL_TTS` | 并行 Fish TTS 数 |
| `MAX_PARALLEL_AI` | 并行 DeepSeek 调用数 |
| `PORT` | Express 端口（默认 `3001`） |
| `CLIENT_URL` | 开发态前端来源（CORS，默认 `http://localhost:5173`） |

服务端若存在 `.env.local` 也会加载（可覆盖补充）。密钥**只在后端读取**。

### 4.4 安全提示

- 不要把密钥写进前端代码、截图或公开 Issue。  
- 一旦泄露，立即在 Fish / DeepSeek 控制台轮换密钥。  
- 若文稿涉密，请将 `outputs/`、`uploads/`、`temp/` 视为敏感数据。  
- 通过应用正常流程创建的持久克隆默认私有（private）可见性。

---

## 5. 运行应用

### 5.0 一键启动（推荐）

**macOS：** 在项目根目录双击 **`Start VoxWeaver.command`**（首次若系统拦截：右键 → **打开**）。

或：

```bash
pnpm activate
# 等同：bash scripts/activate.sh
```

行为：加载 Node/pnpm → 必要时安装依赖 → 启动开发栈（已运行则复用）→ 等待 **5173** 就绪 → 打开 **http://localhost:5173**。

停止：启动窗口 **Ctrl+C**，或 `pnpm stop`。

**重要：** 开发模式下界面地址是 **http://localhost:5173**。  
**3001** 只是 API；`http://localhost:3001` 白屏是正常现象。若需要单端口访问，使用 `pnpm build && pnpm start` 后再打开 3001。

### 5.1 开发模式（热更新）

日常本地使用推荐：

```bash
cp .env.example .env   # 首次；随后编辑密钥
pnpm dev
# 或一键：pnpm activate
```

根目录 `pnpm dev` 会：

1. 构建 `@voxweaver/shared`  
2. 同时启动 shared 监听、后端 dev、前端 dev  

启动后：

| 服务 | 地址 |
|------|------|
| **前端（Vite）** | [http://localhost:5173](http://localhost:5173) |
| **后端 API** | [http://localhost:3001/api](http://localhost:3001/api) |

请在浏览器打开**前端**地址使用完整界面。

### 5.2 生产式启动

先构建全部包，再由 Express 托管构建后的前端：

```bash
pnpm build
pnpm start
```

访问 [http://localhost:3001](http://localhost:3001)（与 API 同端口，由服务端提供静态页面）。

启动前请确认 `.env` 仍在且密钥有效。

### 5.3 首次运行检查清单

1. `.env` 中已填写有效的 `FISH_API_KEY` 与 `DEEPSEEK_API_KEY`。  
2. `ffmpeg -version` 可正常输出。  
3. 打开界面 → **设置** → **运行健康检查**（手动触发，进入页面不会自动探测）。  
4. 密钥与二进制正确时，Fish、DeepSeek、ffmpeg 应显示健康。

### 5.4 停止与重启

- 开发：在运行 `pnpm dev` 的终端按 `Ctrl+C`。  
- 修改 `.env` 后需**重启服务端**，新密钥与限额才会生效。

### 5.5 测试（可选）

```bash
pnpm test
```

集成测试使用 mock，输出写入系统临时目录，不会污染项目 `outputs/`。

---

## 6. 界面总览

### 6.1 布局

- **左侧边栏**：导航 — 工作台、批量生成、多角色工作室、音色库、历史记录、设置  
- **主内容区**：各功能页  
- **主区域右上角**：**语言切换**（中文 / English）

### 6.2 路由

| 导航文案 | 路径 | 作用 |
|----------|------|------|
| 工作台 | `/` | 单文本 TTS |
| 批量生成 | `/batch` | 多 TXT 批量 |
| 多角色工作室 | `/studio` | 多角色制作 |
| 音色库 | `/voices` | 克隆历史与音色库 |
| 历史记录 | `/history` | 近期任务 |
| 设置 | `/settings` | 健康检查 + 提示词 |

### 6.3 切换语言

1. 查看主内容区**右上角**。  
2. 点击 **中文** 或 **English**。  
3. 界面文案即时切换；偏好保存在客户端（locale store）。  

产品默认中文，可随时切换为英文。

### 6.4 未下载音频提示

生成的音频可能为**临时播放**用途。若未下载就离开页面，应用可能提示：

> 你还有未下载的音频，离开页面后将无法再次获取。

请在离开工作台、批量、工作室或音色预览流程前**务必下载**成品音频。

---

## 7. 核心流程：工作台（单文本）

路径：**工作台** `/`

### 7.1 输入或上传文本

1. 打开 **工作台**。  
2. 在 **输入文本** 中键入/粘贴，或 **上传 .txt**。  
3. 大小受 `MAX_TXT_FILE_SIZE_MB` 限制（默认 10 MB）。

### 7.2 可选 AI 优化

1. 选择 **AI 优化模式**：  
   - **不优化** — 不调用 DeepSeek，原文直接 TTS  
   - **轻度优化** / **表现力增强** / **旁白模式** / **多角色拆分** / **自定义提示词**  
2. 可选择 **DeepSeek 模型**。  
3. 自定义模式请填写 **自定义提示词**。  
4. 点击 **AI 优化**。  
5. 在 **优化后 / TTS 文本** 中审阅并修改。  
6. 可 **下载优化文本** 存档。

各模式提示词可在 **设置** 中修改（见第 12 节）。

### 7.3 情绪 / 风格标签（Fish S2）

使用情绪/风格**方括号标签工具栏**（若显示），可向 TTS 文本插入如 `[happy]`、`[sad]`、`[calm]` 等标签。Fish S2 模型会响应这些标签；按设置页提示，建议在需要时把标签放在句首/段首。

### 7.4 音色绑定

打开 **音色绑定**，选择类型：

| 类型 | 适用场景 |
|------|----------|
| **默认音色** | 使用 Fish 默认音色 |
| **reference_id** | 粘贴音色库或 Fish 后台中的模型 `_id` |
| **即时克隆** | 上传参考音频 + 准确转写；生成时通过 MessagePack 提交 |
| **持久克隆** | 使用已训练完成（`state === trained`）的克隆 |

**即时克隆**步骤：

1. 准备清晰的短样本音频。  
2. 为每个样本填写**准确转写**。  
3. 生成前完成上传（服务端保存 file id）。  

### 7.5 Fish TTS 参数

展开 **Fish TTS 参数 (s2.1-pro-free)**（默认折叠）。

预设示例：

- 高质量旁白  
- 快速预览  
- 实时  
- 长文本稳定  

常用参数：

| 参数 | 作用 | 典型默认 |
|------|------|----------|
| `format` | mp3 / wav / pcm / opus | mp3 |
| `sample_rate` | 采样率 | 44100 |
| `mp3_bitrate` | 64 / 128 / 192 | 128 |
| `latency` | normal / balanced / low | normal |
| `temperature` | 表现力 0–1 | 0.7 |
| `top_p` | 核采样 | 0.7 |
| `prosody.speed` | 语速 | 1.0 |
| `chunk_length` | 分块 100–300 | 300 |
| `normalize` | 文本标准化 | true |

可用 **恢复默认**。**复制 curl** 便于对照调试（切勿在公开处粘贴真实密钥）。

### 7.6 生成与下载

1. 点击 **生成音频**。  
2. 在页面播放器中试听。  
3. 点击 **下载音频** — 文件名含时间戳，形如 `YYYYMMDD-HHMMSS-文本前20字.mp3`。  
4. 离开页面前完成下载。

---

## 8. 核心流程：批量生成（多 TXT）

路径：**批量生成** `/batch`

### 8.1 上传文件

1. 打开 **批量生成**。  
2. **上传多个 .txt 文件**（数量受 `MAX_BATCH_FILES` 限制，默认 50）。  
3. 注意界面提示：默认会在上传时做 **AI 轻度优化**。

### 8.2 查看每文件优化文本

- 每个文件显示 **优化后 / TTS 文本**。  
- 可下载原文（若提供）。  
- 状态类似：`AI: … · TTS: …`。

### 8.3 音色绑定

- 推荐开启 **使用全局音色绑定**，统一音色。  
- 也可按需为单文件单独配置。  
- 若使用即时克隆/参考上传，请在批量生成前为该文件上传参考音频。

### 8.4 生成 ZIP

1. 点击 **批量生成并打包 ZIP**。  
2. 等待完成后自动下载 ZIP（如 `batch-output.zip`）。  
3. 仍在当前页时可使用 **下载 ZIP** 再次获取。

---

## 9. 核心流程：多角色工作室

路径：**多角色工作室** `/studio`

完整链路：分角色 → 绑定音色 → 预览 → 终稿合并。

### 9.1 粘贴长文本并分角色

1. 将剧本粘贴到 **长文本**。  
2. 选择 **AI 分角色模型**：  
   - `deepseek-v4-pro`（推荐）  
   - `deepseek-v4-flash`  
3. 可选开启 **分角色后自动 AI 复查**。  
4. 点击 **AI 分角色**。  
5. 等待角色与片段列表；可查看覆盖率，不完整时会有提示。

### 9.2 AI 复查（覆盖）

若未自动复查，或需要再次检查：

1. 点击 **AI 复查** 查找遗漏片段。  
2. 阅读 **覆盖检查**（复查前后百分比、片段数）。

### 9.3 按角色试听并锁定音色

对每个角色：

1. 填写 **试听文本**（可有默认示例句）。  
2. **试听** 生成短音频（可能按角色 Style 注入风格标签）。  
3. 需要时 **重新生成**。  
4. **锁定为角色音色** — 创建/保存**持久**克隆，并写入 **音色库 → 角色克隆历史**（保留 Style 与试听文本）。  
5. 等待克隆 **state 为 `trained`** 后再做终稿大批量生成。  
6. 需要更换时用 **解锁并重选**。  
7. 进阶：展开 **手动 reference_id / 上传参考音频**。

常见错误：

- 生成前需为角色上传参考音频。  
- 克隆仍在训练 — 请等待 `trained`。

### 9.4 预览队列与终稿队列

| 操作 | 用途 |
|------|------|
| **预览队列** | 生成片段便于试听、快速迭代 |
| **终稿队列 + 合并** | 生成终稿片段，并用 **ffmpeg 合并** 为整轨 |

队列中可查看片段状态，下载单段，对失败段 **重新生成**。  
终稿成功后：在 **合并输出与导出** 中 **下载合并音频** 及导出文件。

### 9.5 工作室使用建议

- 复杂多说话人剧本优先用 **pro** 模型分角色。  
- 满意试听后再锁定，历史记录可避免重复克隆。  
- 覆盖率不足时先 **AI 复查** 再终稿合并。  
- 离开页面前下载合并音频。

---

## 10. 核心流程：音色库

路径：**音色库** `/voices`

### 10.1 角色克隆历史

- 在工作室 **锁定为角色音色** 后自动写入。  
- 保存克隆 ID、Style 与试听文本。  
- **刷新状态** 同步训练状态（列表分段加载；状态同步为手动）。  
- **移除记录** 只删**本地注册表**，不删除 Fish 云端模型。  
- 同一 `role_id` 会合并为一条；若见旧重复项可手动删除多余记录。

### 10.2 我的克隆（Fish 账户）

- 列出 Fish 账户下的个人克隆。  
- **刷新列表** 重新拉取。  
- 仅 **`state=trained`** 的音色适合批量/工作室正式生成。

### 10.3 市场音色

- Fish 返回的系统/公开音色（若有）。  
- 可选中后复制 **reference_id** 用于其他页面绑定。

### 10.4 从样本创建持久克隆

1. 在 **从样本创建持久克隆** 中选择 **样本音频文件**。  
2. 为每个文件填写准确 **转写**。  
3. 点击 **创建克隆（train_mode: fast）**。  
4. 使用轮询 / **刷新状态** / **检查训练状态** 直至 trained。  
5. **预览克隆音色** 并可下载预览。

### 10.5 更新 / 删除

在提供的操作中：

- **更新元数据** 修改标题/描述等。  
- **删除音色** 会删除远端模型（请谨慎）。  
- 本地 **移除记录** 与 Fish 删除相互独立。

### 10.6 在其他页面使用音色

1. 复制 `_id` / **reference_id**。  
2. 在工作台、批量或工作室手动绑定中，类型选 **reference_id** 并粘贴。  

---

## 11. 核心流程：历史记录

路径：**历史记录** `/history`

- 展示近期生成相关记录。  
- **仅保留最近 50 条**，更早记录会自动清理。  
- **详情** 默认折叠，可展开查看。  
- 可用 **删除** 移除单条（若提供）。

历史数据保存在本机服务端存储中，不是云端账号同步。

---

## 12. 核心流程：设置

路径：**设置** `/settings`

### 12.1 健康检查（手动）

重要：**进入设置页不会自动探测**。

1. 查看已配置的模型标签（Fish 模型、DeepSeek 默认模型）。  
2. 点击 **运行健康检查**。  
3. 等待 Fish、DeepSeek、ffmpeg 结果。  
4. 未检测前界面会提示需手动点击按钮。

建议在安装后、修改 `.env` 后、或 TTS/AI 异常时运行。

### 12.2 DeepSeek 提示词

可编辑：

- 系统提示词  
- 多角色复查附加规则  
- 轻度 / 表现力 / 旁白 / 多角色拆分 各模式提示词  

界面提示：当流水线需要带标签语音时，`tts_text` 应以 `[happy]`、`[sad]`、`[calm]` 等 Fish S2 方括号标签开头。

操作：

- **保存提示词** — 下次 AI 优化 / 分角色 / 批量优化生效  
- **恢复默认** — 还原内置提示词  

### 12.3 完整配置 JSON

**完整配置 JSON**（若显示）用于查看非密钥运行配置。密钥不应出现在客户端，仅服务端持有。

---

## 13. 音色克隆概念（小结）

| 模式 | 持久性 | 方式 |
|------|--------|------|
| **默认** | 无 | Fish 默认音色 |
| **reference_id** | 复用已有模型 | 粘贴 `_id` |
| **即时克隆** | 按请求提交样本 | 上传样本 + 转写；生成时 MessagePack 调 Fish |
| **持久克隆** | Fish 上训练模型 | 音色库创建，或工作室 **锁定为角色音色**（`train_mode: fast`） |

实践建议：

- 转写越准确，克隆质量越好。  
- 大批量/终稿前务必等待 `trained`。  
- 样本音频清晰、时长适中。  
- 涉密样本与转写勿公开传播。

---

## 14. 常见问题排查

| 现象 | 处理 |
|------|------|
| `FISH_API_KEY is not configured` | 在 `.env` 填写密钥并重启后端 |
| `DEEPSEEK_API_KEY is not configured` | 同上 |
| `ffmpeg is not installed` | 安装 ffmpeg，验证 `ffmpeg -version`，再跑设置健康检查 |
| Fish **401** / **402** | 密钥无效或账户余额/额度不足 |
| DeepSeek 报错 | 检查密钥、模型名与网络；用设置健康检查定位 |
| 克隆一直 `training` | 音色库 **刷新状态**；等待完成后再终稿 |
| 克隆历史角色重复 | 删除多余项；同 `role_id` 应合并为一条 |
| 离开页面后音频没了 | 临时播放机制 — 请先下载 |
| 批量因参考音频失败 | 生成前为文件/角色上传参考音频 |
| 端口占用 | 修改 `PORT` 或释放 3001 / 5173 |
| 开发态 CORS / API 异常 | 确认 `CLIENT_URL=http://localhost:5173` 且 `pnpm dev` 前后端都在跑 |
| 界面正常但 AI 无效果 | 可能选了「不优化」，或 DeepSeek 密钥/健康检查失败 |
| 跑 `pnpm test` 出现假数据错觉 | 测试使用隔离临时目录，不应写入项目 `outputs/` |

### 14.1 重启习惯

更换 API 密钥、新装 ffmpeg、修改 `.env` 限额后，请重启 `pnpm dev` 或 `pnpm start`。

### 14.2 反馈信息准备

在设置中运行健康检查，记录 Fish / DeepSeek / ffmpeg 哪一项失败。  
工单中不要粘贴完整 API 密钥，只提供脱敏错误信息与 HTTP 状态码。

---

## 15. 安全与隐私（中文）

- `.env` 仅本地使用；`.gitignore` 应忽略除 `.env.example` 外的 `.env*`。  
- 所有 Fish / DeepSeek 流量经 Express 后端转发。  
- 生成媒体与注册表 JSON 位于本地 `outputs/`。  
- 请遵守 Fish Audio 与 DeepSeek 的服务条款。  
- 本工具面向**本地**开发与您有权处理的音频制作场景。

---

## 16. 命令速查

```bash
# 安装
pnpm install
pnpm -F @voxweaver/shared build

# 配置
cp .env.example .env   # 编辑密钥

# 开发
pnpm dev
# → http://localhost:5173  （界面）
# → http://localhost:3001/api  （API）

# 生产式
pnpm build && pnpm start
# → http://localhost:3001

# 测试
pnpm test

# ffmpeg
ffmpeg -version
```

---

*End of user manual / 用户手册结束*  
*VoxWeaver Studio — local voice production WebUI*
