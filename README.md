# تسبيح — Tasbih (Flutter)

Flutter version of the Tasbih dhikr counter — a **design showcase** of what
Flutter can do with animation and custom painting, built side by side with
the Kotlin + Compose version (repo `Ghidan1/tasbih`, package
`com.ahmed.tasbih`). This app uses package `com.ahmed.tasbihflutter`, so both
install and run on the same phone.

Arabic RTL, Amiri font for dhikr names (bundled, offline), local-only:
no backend, no network, no ads, no accounts. Only permission is VIBRATE.

## Features

- Tap anywhere to count, with haptic tick, a scale pop, and a ripple from
  the exact touch point
- Huge gold counter with a glowing shadow
- **33-bead tasbih ring** around the counter: beads light up one by one,
  with a smooth gold gradient progress arc (all `CustomPainter`)
- **Living sky**: a sun that descends as progress grows and stars that fade
  in as it sets; the night theme uses a moon and stars instead
- 3 persisted sunset themes with a home-screen picker and smooth animated
  transitions: غروب برتقالي (default), شفق بنفسجي, ليل بنجوم — palettes
  copied exactly from the Kotlin app
- Golden completion card with the exact virtue (hadith) text per preset
  dhikr; custom adhkar show "تقبل الله" only
- 10 preset adhkar with targets (33 / 100), custom adhkar add/edit/delete,
  per-dhikr reset, daily total that auto-resets each new day
- Counts persist on-device via `shared_preferences`
- Staggered card entrances on the home screen, elastic completion card

## Build

```sh
flutter pub get
flutter build apk --release
```

CI (GitHub Actions, `subosito/flutter-action`, stable channel) builds the
release APK on every push to `main` and publishes it as release `v1.0.0`.
