# NTimer

A structured interval timer and recurring reminders app built with Flutter.

## Screenshots

| Timer Setup | Active Workout | Reminders |
| :---: | :---: | :---: |
| <img src="images/screenshot_setup.png" width="240" alt="Timer Setup"> | <img src="images/screenshot_timer.png" width="240" alt="Active Workout"> | <img src="images/screenshot_reminders.png" width="240" alt="Reminders"> |

## Features

- **Interval Timer Setup**: Configure custom segments with inline names, colors, durations (shifting numeric keypad with keyboard support), drag-and-drop reordering, and repeat counts.
- **Presets**: Save, update, save-as, rename, load, and delete timer presets with dynamic unsaved-change tracking.
- **Live Workout Timer**: Dual-ring `CustomPainter` progress visualization, 3-second preparation phase, pause/resume, wakelock, and programmatic WAV audio beeps that mix with background audio.
- **Recurring Reminders**: Daily, weekly (selected weekdays), monthly (day of month, nth weekday, last weekday), and yearly schedules with optional end dates and local notifications.
- **Localization**: Full English (`en`) and French (`fr`) support with safe fallback to English on unsupported device locales.

## Development

Use `flutter` directly if it is on your `PATH`, or the repository wrapper script:

```bash
./flutter analyze
./flutter test
./flutter gen-l10n
```

### Helper Script Overrides

`./flutter` and `./update-android.sh` default to the original local SDK paths, and can be overridden via environment variables:

```bash
FLUTTER_BIN=/path/to/flutter CHROME_EXECUTABLE=/path/to/chrome ./flutter test
FLUTTER_BIN=/path/to/flutter ADB_BIN=/path/to/adb ./update-android.sh
```

## Notes

- Audio beeps are synthesized programmatically as WAV byte buffers in `lib/services/audio_service.dart` (no audio asset files).
- Android release builds currently use the debug signing config and `com.example.ntimer` application ID until production signing is configured.
