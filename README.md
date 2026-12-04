# ⚡ `ios-quant-agent` — Zero-Cable Mac-to-iPhone Quant Research Pipeline

<p align="center">
  <a href="assets/demo.mp4">
    <img src="assets/demo-preview.gif" alt="Live Demo — Wireless Mac-to-iPhone Quant Pipeline" width="360" />
  </a>
</p>
<p align="center">
  🎬 <b>Live Hardware Shoot:</b> <a href="assets/demo.mp4">Watch HD MP4 (5.9 MB)</a> · <a href="assets/demo.mov">Download Original MOV (21 MB)</a>
</p>

![Zero-Cable Mac-to-iPhone Agent Runtime Architecture](assets/architecture-banner.png)

An end-to-end wireless workflow that orchestrates a **physical iPhone over local Wi-Fi 6** (`<8ms RTT`, zero USB cables) from a single MacBook terminal command:

1. **Wireless Wake (`00:00`)**: Wakes a physical iPhone from cold standby over local Wi-Fi via a patched `WebDriverAgent (XCUITest)` daemon (`turbotap`).
2. **60fps Mobile Code Synthesis (`00:04`)**: Streams live AST-verified Python/MLX simulation code (`quant_gpu_backtest.py`) to a full-screen mobile HUD via **Node.js Server-Sent Events (`text/event-stream`)**.
3. **32,768-GPU Monte Carlo Backtest (`00:15`)**: Runs a B200 NVL72 cluster duty-cycle simulation modeling HBM3e bandwidth and cross-rack NVLink AllReduce bottlenecks (`41.8%` net billable token yield).
4. **Native `CoreGraphics` Chart Engine (`00:18`)**: Compiles a `1200×675` dark-mode institutional chart card in `<120ms` using native macOS Swift `CoreGraphics` (`src/render-analyst-card.swift`).
5. **Zero-Photo-Library Pasteboard + HID `Cmd+V` Mount (`00:24`)**: Buffers the rendered PNG directly into iOS `UIPasteboard` memory and injects a hardware HID `Cmd+V` event (`modifierFlags: 16`) into the mobile composer—**without ever opening or polluting the user's `Photos.app` library**.

---

## 🏗️ Architecture Under the Hood

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                        MacBook Host (Node.js + Swift)                   │
│                                                                         │
│  ┌──────────────────────────┐       ┌────────────────────────────────┐  │
│  │ Swift CoreGraphics CLI   │       │ Node.js SSE Telemetry Server   │  │
│  │ render-analyst-card.swift│       │ text/event-stream (:18899/hud) │  │
│  │ -> 1200x675 PNG (<120ms) │       │ -> 60fps Code & Sim Stream     │  │
│  └────────────┬─────────────┘       └───────────────┬────────────────┘  │
└───────────────┼─────────────────────────────────────┼───────────────────┘
                │ Wi-Fi 6 (<8ms RTT)                  │ Wi-Fi 6 SSE
                ▼                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│               Physical iPhone (Patched WebDriverAgent + turbotap)       │
│                                                                         │
│  1. /wda/unlock & /wda/fastLaunch   -> Instant XPC app context switch   │
│  2. /wda/setPasteboard (image/png)  -> In-memory UIPasteboard buffer    │
│  3. Mobile HUD (60fps DOM)          -> Live AST code & holographic chart│
│  4. /wda/fastKeys + HID Cmd+V (16)  -> Direct pasteboard image mount    │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Technical Highlights

- **Patched `WebDriverAgent` + [`turbotap`](https://github.com/Maxteabag/turbotap) Fast-Paths**:
  - `/wda/fastLaunch`: Direct async `testmanagerd` XPC + `LSApplicationWorkspace` app switching in `~110–390ms` (`16×` faster than stock WDA).
  - `/wda/fastTap`: Direct `XCSynthesizedEventRecord` + `CFRunLoopWakeUp` (`~260ms` vs `1,200ms` stock quiescence wait).
  - `/wda/fastUI`: On-device AX snapshot pruning in `~158ms` (`13×` faster than stock `/source`).
- **Zero-Photo-Library iOS Media Injection (`src/ios-pasteboard-hid.js`)**:
  - iOS 16+ restricts background processes from mutating `UIPasteboard.generalPasteboard`.
  - Our helper briefly foregrounds the runner container for `300ms`, writes the raw PNG into `UIPasteboard`, switches back to the target app, and sends a hardware HID `Command + V` keystroke (`{"key": "v", "modifierFlags": 16}`) so the image mounts straight from RAM.
- **Native Offscreen Chart Compiler (`src/render-analyst-card.swift`)**:
  - Pure Swift `AppKit` + `CoreGraphics` bitmap context (`NSBitmapImageRep`) that renders crisp typography, grid lines, metric callouts, and horizontal bars from any JSON spec in `<120ms`.

---

## 🚀 Quickstart

### 1. Install `turbotap` & Deploy Patched `WebDriverAgent` to iPhone
This project uses [**`turbotap`**](https://github.com/Maxteabag/turbotap) as the underlying Rust iOS runtime and `wda-turbo` (patched `WebDriverAgent`) on the physical iPhone:

```bash
# 1) Install the turbotap Rust CLI & daemon from source
cargo install --force --git https://github.com/Maxteabag/turbotap.git

# 2) Patch, sign, and deploy wda-turbo (WebDriverAgent) to your physical iPhone
turbotap deploy

# 3) Verify wireless Wi-Fi link & iPhone readiness
turbotap preflight --require-ready
```

*(Also requires macOS with Xcode / Swift toolchain `swiftc --version` and Node.js `>= 18`.)*

### 2. Clone & Render a Standalone Institutional Chart Card
```bash
git clone https://github.com/www222fff/ios-quant-agent.git
cd ios-quant-agent

# Compile the native Swift CoreGraphics chart renderer (<50ms execution)
mkdir -p bin && npm run build:renderer
./bin/render-analyst-card examples/b200-spec.json /tmp/b200-card.png
```

### 3. Run the Wireless Mac-to-iPhone Pipeline
```bash
# Rehearsal mode (runs full 5-stage pipeline on iPhone without final submit)
WDA_URL="http://<IPHONE_LAN_IP>:8100" npm run demo:dry

# Live end-to-end execution
WDA_URL="http://<IPHONE_LAN_IP>:8100" npm run demo
```

---

## 📂 Repository Structure

```text
ios-quant-agent/
├── assets/
│   ├── architecture-banner.png    # System architecture & WDA-Turbo benchmark card
│   ├── demo-preview.gif           # Inline auto-playing hardware shoot preview
│   ├── demo.mp4                   # HD H.264 hardware shoot video
│   └── demo.mov                   # Original lossless hardware shoot video
├── examples/
│   └── b200-spec.json             # Declarative JSON spec for B200 cluster analysis
├── src/
│   ├── cyber-demo.js              # 5-stage Mac + iPhone SSE telemetry orchestrator
│   ├── ios-pasteboard-hid.js      # Zero-Photo-Library UIPasteboard + HID Cmd+V injector
│   └── render-analyst-card.swift  # Native macOS CoreGraphics 1200x675 chart compiler
└── package.json
```

---

## 📄 License

MIT © [@BlockInsight214](https://x.com/BlockInsight214)
