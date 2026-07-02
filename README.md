# ⚔ Pokemon Champions Battle Helper — Flutter

This is a Flutter port of the original Tkinter desktop app, built for phones.

## What's included

- **Live Battle Helper** — build your lineup, reveal opponents (up to 6 at once), get
  counter-pick recommendations with an estimated win % for each of your remaining
  Pokemon, plus an aggregate "overall best pick" when multiple opponents are revealed.
- **Team Preview Synergy Analyzer** — pick your team and the enemy's revealed team,
  then get a report: shared weaknesses across the enemy team, threat types your team
  has no answer for, and your top 3 recommended leads.
- **Gacha Core Draft Wheel** — roll a random pool of 3-4 candidates, see a
  synergy-scored recommendation (type coverage + stat balance), draft into a 6-mon core.
- **Saved lineups** — up to 3 saved teams, persisted locally on-device via
  `shared_preferences`, available from the Battle Helper and Team Preview screens.
  This works out of the box on Android, iOS, web, and desktop (an earlier version
  used `sqflite`, which needs extra native setup on web/desktop and was swapped out).

All the type-effectiveness math, win% heuristic, shared-weakness/threat-matrix/best-leads
logic, and gacha synergy scoring are a line-for-line port of the original Python
(`lib/services/battle_calc.dart`).

## ⚠️ Important: add your real Pokemon data

`assets/pokedex.json` currently ships with only **8 sample Pokemon** so the app runs
out of the box. Replace this file with your real `pokedex.json` (same schema as the
original Python app expects):

```json
{
  "Pokemon Name": {
    "types": ["Type1", "Type2"],
    "base_stats": {"hp": 0, "attack": 0, "defense": 0, "sp_atk": 0, "sp_def": 0, "speed": 0},
    "meta_moves": [
      {"name": "Move Name", "type": "Type", "usage_percentage": "50.0%"}
    ]
  }
}
```

Just drop your file in at `assets/pokedex.json` (same filename, same location) and
rebuild.

## Running it on your phone

You'll need the [Flutter SDK](https://docs.flutter.dev/get-started/install) installed
on a computer (Flutter apps can't be built directly on a phone).

```bash
cd pokemon_battle_helper
flutter pub get
flutter devices        # confirm your phone shows up (USB debugging / trust prompt)
flutter run             # installs & launches on the connected device
```

To build a standalone installable APK (Android):

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
# copy this file to your phone and open it to install (allow "install unknown apps")
```

For iOS you'll need a Mac with Xcode and an Apple developer account to install
(`flutter build ios`), since Apple doesn't allow sideloading without one.

## Project structure

```
lib/
  data/type_chart.dart          - type effectiveness chart, colors, emoji, palette
  models/pokemon.dart           - Pokemon / Move / BaseStats models
  services/pokedex_service.dart - loads assets/pokedex.json
  services/team_storage_service.dart - SQLite-backed saved lineups (3 slots)
  services/battle_calc.dart     - all the pure calculation logic (ported 1:1)
  widgets/                      - reusable UI: type chips, log lines, team builder, saved lineups card
  screens/                      - main menu, battle screen, team preview report, gacha screen
  main.dart                     - entry point / pokedex loader
```
