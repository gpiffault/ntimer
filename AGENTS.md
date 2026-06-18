# Agent Notes

- Use `Color.withValues(alpha: x)` not `Color.withOpacity(x)` — the latter is deprecated in this SDK version.
- Audio beeps are generated programmatically as WAV byte buffers in `AudioService` — there are no audio asset files.
