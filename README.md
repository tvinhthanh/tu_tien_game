# tu_tien_game

A 2D cultivation RPG built in Flutter on the Flame engine — the *tu tiên*
(immortal cultivation) genre, where the loop is meditate, gather herbs, refine
pills, and break through to the next realm.

## Structure

```
lib/
├── blocs/inventory/      BLoC state management for the inventory
├── components/
│   ├── characters/       loading, asset binding, effects, cultivation log
│   └── items/            slot widgets, equipment, skill books, islands,
│                         platforms, the cultivation component itself
└── core/
    ├── config/game_constants.dart   tunable game values in one place
    └── error/error_handler.dart
```

Two decisions worth pointing at:

**Game state runs through BLoC, not setState.** Inventory changes have to be
observable from several components at once — a slot widget, the character panel,
the cultivation log — so the state lives outside the widget tree.

**Balance values live in `game_constants.dart`.** Cultivation rate, breakthrough
thresholds and item yields are configuration, not literals scattered through
components. Tuning a game means changing those numbers constantly, and hunting
them across files is how balance bugs happen.

## Stack

Flutter · Flame · BLoC

```bash
flutter pub get && flutter run
```
