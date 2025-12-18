# 🧙‍♂️ Tu Tiên Game (Playouu)

> **Flutter + Flame MMO Cultivation Game**  
> A 2D cultivation MMORPG built with Flutter & Flame Engine — featuring **realm cultivation**, **Rive animations**, **BLoC-based UI**, and **cross-platform support**.

## 🎯 Overview

Tu Tiên Game is a 2D **cultivation RPG** where players train, break realms, fight beasts, and collect treasures to ascend through the heavens.  
The project uses a **clean architecture** separating *gameplay logic*, *UI state management*, and *Flame rendering*.

## ⚙️ Tech Stack

| Layer | Tech |
|-------|------|
| **Game Engine** | [Flame](https://flame-engine.org), `flame_tiled`, `flame_rive` |
| **UI Framework** | Flutter SDK (>=3.8.1) |
| **Animation** | Rive + Lottie |
| **State Management** | BLoC + Stream Managers |
| **Networking** | Socket.IO, LiveKit (WebRTC) |
| **Backend (optional)** | Firebase Auth + Firestore |
| **Storage** | SharedPreferences / Secure Storage |
| **Testing** | Unit, Widget, and Integration Tests |

## 🏗️ Architecture Overview

```
Flutter UI (Widgets/Overlays)
     ▲     (listen)
     │   BLoC (PlayerBloc, CombatBloc)
     │      (uses)
 Managers (PlayerManager, CombatManager, GameManager)
     ▲
   Models (Player, RealmLevel, Monster)
```

- **Managers** → Core gameplay logic (independent of UI)
- **BLoC** → Connect UI to Managers (events → states)
- **Flame Components** → Render visuals & call Managers directly for performance

## 📂 Folder Structure (simplified)

```
lib/
├─ blocs/                      # BLoC cho UI (Flutter widgets/overlays)
│  ├─ player/                  # PlayerBloc (EXP, realm, speed)
│  └─ combat/                  # CombatBloc (kết quả trận đấu)
│
├─ managers/                   # DOMAIN LOGIC (được Flame & BLoC dùng chung)
│  ├─ game_manager.dart        # Dây nối managers + tick EXP/s
│  ├─ player_manager.dart      # EXP, thăng tầng, thăng cảnh giới, speed
│  └─ combat_manager.dart      # Tính chiến đấu + trả kết quả
│
├─ models/                     # Data models (thuần dữ liệu)
│  ├─ player/
│  │  ├─ player.dart           # Player(id, name, realm, stage, exp,...)
│  │  └─ realm_level.dart      # Enum RealmLevel (Luyện Khí → Hóa Thần)
│  └─ combat/
│     └─ monster.dart          # Monster(id, name, level, hp, attack, expReward)
│
├─ screens/                    # Màn Flutter (có thể nhúng Flame)
│  ├─ start_screen.dart
│  └─ home/
│     └─ home_page_screen.dart
│
├─ screens/map/overplay/huyencanh/      # Mini-game Huyền Cảnh (Flame scene)
│  ├─ huyen_canh_game.dart      # Game scene, background, host vùng content
│  ├─ huyen_canh_home.dart      # HomeScreen (header + nhét HomeComponent vào host)
│  ├─ base_menu_screen.dart     # Layout base cho các trang con (có Back)
│  └─ pages/
│     ├─ archievement.dart      # Thành Tích
│     ├─ five_element.dart      # Ngũ Hành
│     ├─ rank.dart              # Xếp Hạng
│     ├─ beast_hunting.dart     # Diệt Thú
│     └─ fate_cycle.dart        # Vị Đồ / Chu Kỳ
│
├─ components/                  # Flame Components (vẽ, input,…)
│  ├─ .../exp_bar.dart          # Thanh EXP
│  ├─ .../bot_menu.dart         # Menu đáy (tap → gọi open page vào host)
│  ├─ .../circle_avatar.dart    # Avatar nhân vật
│  └─ .../header_setting_component.dart # Header top
│
├─ services/                    # Dịch vụ (fake/real API, lưu local)
├─ utils/                       # Helpers (màu, sprite, random,…)
└─ main.dart                    # Khởi động app, MultiBlocProvider, route
```

## 🧩 Game Systems

### 🧘 Cultivation
- Realms: *Luyện Khí → Trúc Cơ → Kim Đan → Nguyên Anh → Hóa Thần → ...*
- Gain EXP automatically every tick (`+EXP/s`)
- Realm upgrade thresholds scale exponentially
- Breakthrough stages grant multipliers

### ⚔️ Combat
- Turn-based battle vs monsters
- EXP rewards and damage formula from realm level & stats
- `CombatManager` handles logic; `CombatBloc` updates UI

### 🎒 Inventory
- Item rarity (common → legendary)
- Stackable consumables (elixirs, pills)
- Equipment slots for weapon/armor
- Local + cloud storage (Firebase optional)

### 👤 Character
- Gender, name, avatar, realm level
- Level progression and power stats
- EXP curve balanced with realm scaling

## 🧱 Code Snippet Highlights

### RealmLevel Enum
```dart
enum RealmLevel { luyenKhi, trucCo, kimDan, nguyenAnh, hoaThan }
```

### PlayerManager (auto cultivation logic)
```dart
class PlayerManager {
  final _controller = StreamController<Player>.broadcast();
  Player _state = Player.initial();

  Stream<Player> get stream => _controller.stream;

  void gainExpPerTick() {
    _state = _state.addExp(_state.speed.floor());
    _controller.add(_state);
  }

  void setSpeed(double speed) => _state = _state.copyWith(speed: speed);
}
```

### CombatManager (simplified)
```dart
class CombatManager {
  final PlayerManager player;
  CombatManager(this.player);

  Future<void> fight(Monster m) async {
    final pwr = player.snapshot.stage + player.snapshot.speed ~/ 5;
    final win = pwr >= m.level + m.attack ~/ 2;
    player.addExp(win ? m.expReward : m.expReward ~/ 5);
  }
}
```

## 🧪 Testing

```bash
flutter test                # All tests
flutter test test/bloc_test.dart
flutter test --coverage     # Coverage report
```

Covers:
- **Unit Tests** (gameplay logic)
- **Widget Tests** (UI behavior)
- **BLoC Tests** (state handling)
- **Integration Tests** (end-to-end)

## 🖥️ Platform Support

✅ Android 21+  
✅ iOS 11+  
✅ Web (modern browsers)  
✅ Windows / macOS / Linux

## 🚀 Run & Build

```bash
git clone https://github.com/your-username/tu_tien_game.git
cd tu_tien_game
flutter pub get
flutter run
```

If Android build fails with *“Failed to extract manifest”*:
```bash
rm -rf build/
edit android/build.gradle → buildToolsVersion "34.0.0"
flutter clean && flutter pub get && flutter run
```

## 🔮 Roadmap

- [ ] Skills, passives, equipment
- [ ] Leaderboards + shared data minigames
- [ ] Local save + Firebase sync
- [ ] PvP / Co-op battles
- [ ] Guilds & social events

## 💡 Key Principles

- **Managers** = gameplay logic core (stream-based)
- **BLoC** = UI state flow (decoupled logic)
- **Flame Components** = optimized rendering
- **Clean Separation** between UI ↔ domain logic

## 🧠 Performance Metrics

| Metric | Typical |
|--------|----------|
| Startup Time | < 3s |
| Memory Usage | < 150MB |
| Frame Rate | 60 FPS |
| Asset Loading | < 2s |

## 🪙 License

**© Playouu Studio – Internal Development Use Only**  
All assets and code are under internal license. Do not redistribute.

### 🐉 Made with Flutter + Flame
> "Cultivate, Ascend, and become Immortal."
"# tu_tien_game" 
"# tu_tien_game" 
