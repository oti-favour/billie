# Billr — Flutter Export

A drop-in Flutter implementation of the Billr UI (Dashboard, Bills, Insights, Settings + 9-screen onboarding).

## Setup

```bash
flutter create billr
cd billr
# Copy everything from this folder's `lib/` into your project's `lib/`
# Merge pubspec.yaml deps below
flutter pub get
flutter run
```

## pubspec.yaml additions

```yaml
dependencies:
  flutter:
    sdk: flutter
  google_fonts: ^6.2.1
  lucide_icons: ^0.257.0
```

## Entry point

`lib/main.dart` launches a gallery showing all screens in phone frames (like the React preview). For a real app, wire `DashboardScreen()` as your home and use `Navigator` for onboarding.

## Prompt to hand Cursor

> This is a Flutter port of a Figma design for Billr, a dark-themed bill tracker.
> Design tokens live in `lib/theme.dart`. Reusable widgets in `lib/widgets/`.
> Screens in `lib/screens/`. Match existing style: deep purple #7C3AED on #0D0D14,
> rounded >=16px, Plus Jakarta Sans, generous whitespace, bold hero numbers.
> When adding screens, reuse `PillButton`, `SummaryCard`, `BillRow`, `SectionHeader`.
> Never hardcode colors — use `AppColors`. Never hardcode text styles — use `Theme.of(context).textTheme` or `AppText`.

## File map

- `lib/theme.dart` — colors, text styles, theme data
- `lib/widgets/phone_frame.dart` — iPhone frame (demo only, remove for production)
- `lib/widgets/bottom_nav.dart`
- `lib/widgets/common.dart` — PillButton, BillRow, SectionHeader
- `lib/screens/dashboard_screen.dart`
- `lib/screens/bills_screen.dart`
- `lib/screens/insights_screen.dart`
- `lib/screens/settings_screen.dart`
- `lib/screens/onboarding.dart` — all 9 onboarding screens
- `lib/main.dart` — gallery entry point
