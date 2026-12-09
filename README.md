# ✈️ SkyVerse

An open-source, artistic flight-booking app built with Flutter. Every image is painted in code, every screen is animated.

| Screen | What happens |
|---|---|
| Splash | A plane flies bottom-left → top-right, pulling layers of coloured fabric over the screen |
| Home | Painted sunset banner, glass search bar, filter chips, animated travel cards |
| Login | Slide-up route, floating gradient blobs, plane orbiting a globe, morphing sign-in button |

## Run it
```bash
flutter pub get
flutter run
```
Requires Flutter 3.27+ (Dart 3.6+). No third-party packages.

## Structure
```
lib/
  main.dart · theme.dart · auth.dart
  data/destinations.dart        sample trips
  widgets/scenery.dart          procedural landscapes (mountains / sea / city)
  widgets/destination_card.dart
  screens/splash_screen.dart · home_screen.dart · login_screen.dart
```

## Roadmap (pick one!)
See issues labelled `good first issue`. Ideas: real flights API, real auth, search by dates, seat picker,
boarding-pass screen, dark/light themes, localisation, more scene styles.

## Contributing
Read [CONTRIBUTING.md](CONTRIBUTING.md). Licensed under MIT.
