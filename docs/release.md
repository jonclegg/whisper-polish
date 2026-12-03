# Release log

## 2026-12-02 — Mac app: second dictation works again

- **What changed for users:** After a dictation pasted its text, the next press of the dictation key did nothing. The paste left macOS thinking ⌘ was still held, so the key read as a different shortcut. The paste now presses and releases ⌘ properly. The fix shortcut's ⌘C uses the same path and is fixed too.
- **Operator steps:** Rebuild and reinstall the Mac app (`mac/scripts/build-mac.sh`). No settings or data change.
- **Cost:** None.
