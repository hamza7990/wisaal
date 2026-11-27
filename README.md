# Wisaal (وصال)

A conversation helper for deaf and hard-of-hearing people. The person types,
speaks or signs, and the other person reads the turns on one screen.

This repository holds the Flutter UI for the Wisaal design. It is a UI build
only: there is no backend, the data is mock data, and nothing is saved between
runs.

## Layout

- `app/`: the Flutter app (Android and iOS).
- `design-src/`: the React design this app reproduces (`src/App.tsx`,
  `src/ManagementScreens.tsx`, `src/index.css`, `src/management.css`) and its
  brand files.

Inside `app/lib`:

- `theme/`: colour tokens taken from `index.css` and `management.css`.
- `data/`: models, mock data and the in-memory `AppStore`.
- `screens/`: the splash, the conversation home, settings and the two managers.
- `widgets/`: shared widgets, the conversation parts and the management parts.

## Screens

| # | Screen | Where it lives |
|---|--------|----------------|
| 1 | Splash | `screens/splash_screen.dart` |
| 2 | Conversation home, with mock turns | `screens/conversation_screen.dart` |
| 3 | Modality picker (Text, Speech, Sign) | popover on the home screen |
| 4 | Context selector | popover on the home screen (suggestions panel) |
| 5 | Quick statements menu, nested groups | sheet on the home screen |
| 6 | "One Device" QR pairing, "Connect a Second Device" | sheet on the home screen |
| 7 | Settings, with Account, Log in / Create account, Plan and Sign language pages | `screens/settings_screen.dart` |
| 8 | Quick statements manager: groups, entries, editor | `screens/quick_statements_screen.dart` |
| 9 | Contexts manager: groups, entries, editor | `screens/contexts_screen.dart` |
| 10 | Microphone and camera permission states | merged into the home screen: the Speech and Sign composers |

The home screen also holds the setup menu, the end-conversation sheet and the
suggestions panel, which are in the design's `App.tsx`.

## Interaction

- Turn: the send button adds the message and changes the turn. Holding it for
  650 ms asks to end the conversation.
- Modality: picking a modality changes the composer.
- Menus and sheets open and close, and tapping outside them closes them.
- Settings switches (quick statements, and the suggestions feature) change the
  home screen.
- Managers: add, edit (long-press or the more button), delete, create groups and
  subgroups, and rearrange with the Arrange button. Tapping a quick statement in
  the manager sends it to the conversation.

## Running

```sh
cd app
flutter pub get
flutter run          # on a connected Android or iOS device, or an emulator
flutter analyze
flutter test
```

The tests pump each screen and check a key piece of text or a semantic label.
`flutter analyze` must report no issues.

## Notes

- The design names "Google Sans" in `index.css`. That family is not in the
  `google_fonts` catalogue, so the app uses the platform sans-serif font.
- Icons come from `material_symbols_icons`.
- The microphone and camera requests are mocked. The denied state can be shown
  in the tests and by passing a denied `initialMicrophone` or `initialCamera`.
- The design's animated splash file (`/brand/logo-animation.html`) is not in
  `design-src/`, so the splash fades in the static logo instead.

## Screenshots

Rendered from the Flutter widgets at 390 x 844 (phone size).

| | |
|---|---|
| ![Splash](docs/screenshots/01_splash.png) | ![Conversation](docs/screenshots/02_home.png) |
| ![Modality](docs/screenshots/03_modality.png) | ![Speech permission](docs/screenshots/04_speech_permission.png) |
| ![Settings](docs/screenshots/05_settings.png) | ![Quick statements](docs/screenshots/06_quick_manager.png) |
| ![Contexts](docs/screenshots/07_contexts_manager.png) | |
