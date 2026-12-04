const fs = require('fs');

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/**
 * Zero-Photo-Library iOS Pasteboard + Hardware HID (Cmd+V) Media Sync
 *
 * iOS 16+ restricts background processes from writing to UIPasteboard.generalPasteboard.
 * This helper briefly activates the WDA runner container (~300ms), writes the raw PNG
 * buffer into the iOS system pasteboard via `/wda/setPasteboard`, returns to the target
 * foreground app, and injects a hardware HID Command+V key event (`modifierFlags: 16`)
 * so rich-text/note editors mount the image directly from memory without ever opening
 * the user's Photo Library (`PHPhotoLibrary`).
 */
async function preloadImageToIosPasteboard({ wdaUrl, runnerBundleId, imagePath }) {
  const b64 = fs.readFileSync(imagePath).toString('base64');

  await fetch(`${wdaUrl}/wda/fastLaunch`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ bundleId: runnerBundleId }),
    signal: AbortSignal.timeout(8000),
  }).catch(() => {});

  await sleep(300);

  await fetch(`${wdaUrl}/wda/setPasteboard`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ contentType: 'image', content: b64 }),
    signal: AbortSignal.timeout(10000),
  });

  return { kbSize: Math.round(b64.length / 1024) };
}

/**
 * Sends a hardware HID Command+V (`key: "v", modifierFlags: 16`) event to the active
 * responder in the current WDA session.
 */
async function triggerHardwarePaste({ wdaUrl, sessionId }) {
  await fetch(`${wdaUrl}/session/${sessionId}/wda/element/0/keyboardInput`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      keys: [{ key: 'v', modifierFlags: 16 }], // XCUIKeyModifierCommand = 1 << 4 = 16
    }),
    signal: AbortSignal.timeout(10000),
  });
}

module.exports = {
  preloadImageToIosPasteboard,
  triggerHardwarePaste,
};
