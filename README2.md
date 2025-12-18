# 🧙‍♂️ Tu Tiên Game

A Flutter-based cultivation MMO game built with Flame engine, featuring Rive animations and comprehensive state management.

## 🎮 Game Features

- **Cultivation System**: Deep progression mechanics with realms, levels, and items
- **Character Management**: Create and customize your cultivation character
- **Real-time Multiplayer**: WebRTC-powered voice/video chat
- **Rich Animations**: Rive and Lottie animations for immersive gameplay
- **State Management**: BLoC pattern for predictable state handling
- **Offline Support**: Local storage with cloud synchronization

## 🏗️ Architecture

```
lib/
├── blocs/              # State management (BLoC pattern)
│   ├── player/         # Player state management
│   ├── inventory/      # Inventory system
│   ├── combat/         # Combat mechanics
│   └── stage/          # Stage progression
├── components/         # Game components
│   ├── characters/     # Character system
│   ├── items/          # Item management
│   └── skills/         # Skill system
├── core/              # Core game systems
│   ├── combat/        # Combat engine
│   ├── cultivation/   # Cultivation mechanics
│   ├── error/         # Error handling
│   ├── performance/   # Performance optimization
│   └── config/        # Game configuration
├── data/              # Game data
├── models/            # Data models
├── screens/           # UI screens
├── services/          # Business logic
├── utils/             # Utility functions
└── widgets/           # Reusable UI components
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK ^3.8.1
- Dart SDK
- Android Studio / VS Code
- Firebase project (for backend features)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/tu_tien_game.git
   cd tu_tien_game
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run code generation** (for JSON serialization and mocks)
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 🧪 Testing

The project includes comprehensive testing:

- **Unit Tests**: Game logic and business rules
- **Widget Tests**: UI component testing
- **BLoC Tests**: State management testing
- **Integration Tests**: End-to-end testing

Run tests:
```bash
# Run all tests
flutter test

# Run specific test files
flutter test test/game_logic_test.dart
flutter test test/bloc_test.dart

# Run with coverage
flutter test --coverage
```

## 🎨 Game Systems

### Cultivation System
- **Realms**: 10 cultivation realms from Luyện khí to Tiên nhân
- **Items**: Various pills and elixirs for progression
- **Efficiency**: Dynamic item absorption based on realm difference
- **Logs**: Detailed cultivation history tracking

### Character System
- **Creation**: Customizable character creation with gender selection
- **Progression**: Level-based advancement with stat growth
- **Equipment**: Weapon and armor system
- **Skills**: Active and passive abilities

### Inventory Management
- **Items**: Categorized item system (cultivation, equipment, consumables)
- **Quality**: Item rarity system affecting effectiveness
- **Storage**: Efficient item storage and retrieval
- **Trading**: Player-to-player item exchange

## 🔧 Development

### Code Quality
- **Linting**: Flutter lints with custom rules
- **Formatting**: Automatic code formatting
- **Documentation**: Comprehensive inline documentation
- **Error Handling**: Global error handling with user-friendly messages

### Performance
- **Asset Management**: Optimized asset loading and caching
- **Memory Management**: Efficient memory usage for mobile devices
- **Performance Monitoring**: Built-in performance tracking
- **Lazy Loading**: On-demand resource loading

### State Management
- **BLoC Pattern**: Predictable state management
- **Event Sourcing**: Complete event history
- **Side Effects**: Proper handling of async operations
- **Testing**: Comprehensive state testing

## 📱 Platform Support

- **Android**: API level 21+
- **iOS**: iOS 11.0+
- **Web**: Modern browsers
- **Desktop**: Windows, macOS, Linux

## 🛠️ Dependencies

### Core Game Engine
- `flame: ^1.20.0` - 2D game engine
- `flame_rive: ^1.10.19` - Rive animations
- `flame_tiled: ^3.0.7` - Tile map support

### State Management
- `flutter_bloc: ^9.1.1` - BLoC pattern
- `equatable: ^2.0.5` - Value equality

### Backend & Storage
- `firebase_core: ^3.13.1` - Firebase integration
- `firebase_auth: ^5.5.4` - Authentication
- `flutter_secure_storage: ^9.2.4` - Secure storage
- `shared_preferences: ^2.2.2` - Local preferences

### Networking & Real-time
- `dio: ^5.7.0` - HTTP client
- `socket_io_client: ^3.1.2` - Real-time communication
- `livekit_client: ^2.4.9` - WebRTC for voice/video

### Animations & UI
- `rive: ^0.13.15` - Advanced animations
- `lottie: 3.3.1` - Lottie animations
- `flutter_svg: ^2.0.9` - SVG support

## 📊 Performance Metrics

- **Startup Time**: < 3 seconds on mid-range devices
- **Memory Usage**: < 150MB typical usage
- **Frame Rate**: 60 FPS on supported devices
- **Asset Loading**: < 2 seconds for critical assets

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🎯 Roadmap

- [ ] **Combat System**: Turn-based and real-time combat
- [ ] **Multiplayer**: PvP and cooperative gameplay
- [ ] **Guild System**: Player organizations and alliances
- [ ] **Events**: Seasonal events and challenges
- [ ] **Monetization**: In-app purchases and premium features
- [ ] **Analytics**: Player behavior and game balance analytics

## 🆘 Support

- **Documentation**: [Wiki](https://github.com/your-username/tu_tien_game/wiki)
- **Issues**: [GitHub Issues](https://github.com/your-username/tu_tien_game/issues)
- **Discussions**: [GitHub Discussions](https://github.com/your-username/tu_tien_game/discussions)

---

Made with ❤️ using Flutter and Flame

Tuyệt vời. Dưới đây là **README.md tinh gọn – đủ sâu để người mới đọc hiểu trong 5 phút**, không trùng lặp, có sẵn **cấu trúc thư mục chú thích**, **kiến trúc Managers + BLoC**, và **mẫu code rút gọn** (để bạn triển khai/đối chiếu). Bạn có thể **copy/paste** nguyên khối vào `/README.md`.

---

# 🌸 Tu Tiên Game (Playouu)

> Game tu tiên 2D xây bằng **Flutter + Flame**. Người chơi tu luyện—bức phá—diệt thú—thu thập bảo vật—leo cảnh giới.

---

## 📌 Mục tiêu dự án

* **Gameplay:** Cultivation (EXP/s), bức phá cảnh giới/tầng, diệt thú lấy EXP & thưởng.
* **Kiến trúc:** Flame Components (render) + Managers (domain logic) + BLoC (UI state).
* **Mở rộng:** Mini-games chia sẻ ~60% dữ liệu với nhân vật chính, leaderboard có thưởng dùng được trong game chính.

---

## ⚙️ Công nghệ

* **Flutter** + **Flame Engine** (game 2D)
* **BLoC** (quản lý state cho UI)
* **Rive/Lottie** (animation)
* **Firebase** (tùy chọn backend)
* **WebRTC / Socket.IO** (tùy chọn realtime)

---

## 🧱 Cấu trúc thư mục (có chú thích)

```text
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

**Tư duy đọc nhanh:**

* **Managers** = “bộ não gameplay” (không phụ thuộc UI).
* **BLoC** = “cầu nối UI” (Widgets ↔ Managers).
* **Flame Components** = “render & input” (gọi thẳng Managers khi cần).

---

## 🧠 Kiến trúc cốt lõi (1 phút hiểu)

```
 Flutter UI (Widgets/Overlays)
         ▲     (listen)
         │  BLoC (PlayerBloc/CombatBloc)
         │     (uses)
   Managers (Player/Combat/Game)  ←─ Flame Components cũng gọi trực tiếp
         ▲
       Models
```

* **Managers** xử lý EXP/s, thăng tầng, combat… và **phát Stream**.
* **BLoC** nhận **event** từ UI → gọi Managers → **emit state** cho UI.
* **Flame** gọi Managers **trực tiếp** để giảm rebuild, UI vẫn xài **BLoC**.

---

## 🧩 Mẫu code rút gọn (đủ dùng/triển khai)

> **Mẹo:** Giữ logic ở **Managers**, UI chỉ lắng nghe **BLoC**.
> Bên dưới là API rút gọn—triển khai file đầy đủ theo đúng path ở “Cấu trúc”.

### `models/player/realm_level.dart`

```dart
enum RealmLevel { luyenKhi, trucCo, kimDan, nguyenAnh, hoaThan }
```

### `models/player/player.dart`

```dart
import 'realm_level.dart';

class Player {
  final String id, name;
  final bool male;
  final RealmLevel realm;
  final int stage, exp, expToNext;     // exp/tầng & ngưỡng
  final double speed;                  // EXP/s

  const Player({
    required this.id, required this.name, required this.male,
    required this.realm, required this.stage,
    required this.exp, required this.expToNext, required this.speed,
  });

  Player copyWith({
    String? id, String? name, bool? male, RealmLevel? realm,
    int? stage, int? exp, int? expToNext, double? speed,
  }) => Player(
    id: id ?? this.id, name: name ?? this.name, male: male ?? this.male,
    realm: realm ?? this.realm, stage: stage ?? this.stage,
    exp: exp ?? this.exp, expToNext: expToNext ?? this.expToNext,
    speed: speed ?? this.speed,
  );

  double get progress => expToNext == 0 ? 0 : exp / expToNext;
}
```

### `models/combat/monster.dart`

```dart
class Monster {
  final String id, name;
  final int level, hp, attack, expReward;
  const Monster({required this.id, required this.name, required this.level,
    required this.hp, required this.attack, required this.expReward});

  static const wolf = Monster(
    id: 'wolf', name: 'Hoang Sói', level: 1, hp: 20, attack: 3, expReward: 10);
}
```

### `managers/player_manager.dart`

```dart
import 'dart:async';
import 'package:tu_tien_game/models/player/player.dart';
import 'package:tu_tien_game/models/player/realm_level.dart';

class PlayerManager {
  final _controller = StreamController<Player>.broadcast();
  Player _state = const Player(
    id: 'p1', name: 'Thiên Vận', male: true, realm: RealmLevel.luyenKhi,
    stage: 1, exp: 0, expToNext: 800, speed: 3.0,
  );

  Stream<Player> get stream => _controller.stream;
  Player get snapshot => _state;

  Future<void> load() async => _emit();

  void setSpeed(double v) { _state = _state.copyWith(speed: v); _emit(); }
  void gainExpFromSpeed() => addExp(_state.speed.floor());

  void addExp(int amt) {
    var exp = _state.exp + amt, stage = _state.stage, realm = _state.realm;
    var need = _need(realm, stage);
    while (exp >= need) {
      exp -= need; stage++;
      if (stage > 10) { stage = 1; realm = _nextRealm(realm); }
      need = _need(realm, stage);
    }
    _state = _state.copyWith(exp: exp, stage: stage, realm: realm, expToNext: need);
    _emit();
  }

  int _need(RealmLevel r, int s) {
    final base = switch (r) {
      RealmLevel.luyenKhi => 800, RealmLevel.trucCo => 1400,
      RealmLevel.kimDan => 2200, RealmLevel.nguyenAnh => 3500,
      RealmLevel.hoaThan => 5200,
    };
    return (base * (1 + (s - 1) * 0.15)).round();
  }

  RealmLevel _nextRealm(RealmLevel r) {
    final a = RealmLevel.values; final i = a.indexOf(r);
    return a[(i + 1).clamp(0, a.length - 1)];
  }

  void _emit() => _controller.add(_state);
  void dispose() => _controller.close();
}
```

### `managers/combat_manager.dart`

```dart
import 'dart:async';
import 'package:tu_tien_game/models/combat/monster.dart';
import 'package:tu_tien_game/managers/player_manager.dart';

class CombatResult {
  final Monster monster; final bool playerWin; final int damageTaken, expGained;
  const CombatResult({required this.monster, required this.playerWin,
    required this.damageTaken, required this.expGained});
}

class CombatManager {
  final PlayerManager player; final _results = StreamController<CombatResult>.broadcast();
  CombatManager({required this.player});
  Stream<CombatResult> get results => _results.stream;

  Future<void> fight(Monster m) async {
    final p = player.snapshot;
    final pwr = (p.stage + p.speed ~/ 5).clamp(1, 999);
    final mwr = (m.level + m.attack ~/ 2).clamp(1, 999);
    final win = pwr >= mwr; final exp = win ? m.expReward : (m.expReward * .2).round();
    player.addExp(exp);
    _results.add(CombatResult(monster: m, playerWin: win,
      damageTaken: win ? (m.attack ~/ 2) : m.attack, expGained: exp));
  }
  void dispose() => _results.close();
}
```

### `managers/game_manager.dart`

```dart
import 'dart:async';
import 'player_manager.dart';
import 'combat_manager.dart';

class GameManager {
  GameManager._(); static final instance = GameManager._();
  late final PlayerManager player; late final CombatManager combat;
  Timer? _tick;

  Future<void> init() async {
    player = PlayerManager(); await player.load();
    combat = CombatManager(player: player);
  }

  void startCultivationTick() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => player.gainExpFromSpeed());
  }

  void dispose() { _tick?.cancel(); player.dispose(); combat.dispose(); }
}
```

### BLoC rút gọn (UI Flutter)

`blocs/player/…`

```dart
// event
abstract class PlayerEvent {}
class PlayerStarted extends PlayerEvent {}
class PlayerSetSpeed extends PlayerEvent { final double v; PlayerSetSpeed(this.v); }

// state
class PlayerState {}
class PlayerLoaded extends PlayerState { final Player p; PlayerLoaded(this.p); }

// bloc
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  late final StreamSubscription _sub;
  PlayerBloc(): super(PlayerLoaded(GameManager.instance.player.snapshot)) {
    on<PlayerStarted>((e,emit) async {
      final gm = GameManager.instance; await gm.init();
      emit(PlayerLoaded(gm.player.snapshot));
      _sub = gm.player.stream.listen((p) => emit(PlayerLoaded(p)));
      gm.startCultivationTick();
    });
    on<PlayerSetSpeed>((e,emit){ GameManager.instance.player.setSpeed(e.v); });
  }
  @override Future<void> close(){ _sub.cancel(); GameManager.instance.dispose(); return super.close(); }
}
```

`blocs/combat/…`

```dart
// event
class CombatStartFight { final Monster m; CombatStartFight(this.m); }

// state
class CombatState {}
class CombatResultState extends CombatState { final CombatResult r; CombatResultState(this.r); }

// bloc
class CombatBloc extends Bloc<dynamic, CombatState> {
  late final StreamSubscription _sub;
  CombatBloc(): super(CombatState()) {
    on<CombatStartFight>((e, emit) async => GameManager.instance.combat.fight(e.m));
    _sub = GameManager.instance.combat.results.listen((r) => emit(CombatResultState(r)));
  }
  @override Future<void> close(){ _sub.cancel(); return super.close(); }
}
```

**UI ví dụ**

```dart
// main.dart
MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => PlayerBloc()..add(PlayerStarted())),
    BlocProvider(create: (_) => CombatBloc()),
  ],
  child: MaterialApp(home: HomePage()),
);

// dùng
context.read<CombatBloc>().add(CombatStartFight(Monster.wolf));
```

---

## 🧩 Huyễn Cảnh (host content)

* **`HuyenCanhGame`** giữ background & một **`contentHost`** (vùng đặt nội dung).
* **`HomeScreen`** & **`BaseMenuScreen`** đều **nhét component vào `contentHost`** để **thay thế HomeComponent** khi mở trang con, **không đổi scene**.

> Mẹo: trên resize, set:
>
> ```dart
> contentHost.size = Vector2(gameRef.size.x, 400);
> contentHost.position = Vector2(0, gameRef.size.y - 550);
> ```
>
> để tránh “mở nửa màn”.

---

## 🚀 Chạy & build

```bash
flutter clean
flutter pub get
flutter run
```

**Nếu Android báo** *“Error opening archive / Failed to extract manifest”*:

1. Xoá `build/`
2. Sửa `android/build.gradle` → `buildToolsVersion "34.0.0"`
3. `flutter pub get && flutter run`

---

## 🗺️ Lộ trình

* [ ] Skill/Passive/Equip
* [ ] Mini-games chia sẻ dữ liệu
* [ ] Leaderboard + thưởng chuyển hoá vào main
* [ ] Lưu local (Hive/SharedPrefs) + đồng bộ Firebase
* [ ] PvP/Coop (WebRTC/Socket.IO)

---

## 📜 License

Nội bộ **Playouu Studio**.

---

### Ghi chú cuối

* **Managers** chứa gameplay cốt lõi, có **Stream** → dùng chung cho Flame/UI.
* **BLoC** giúp UI sạch & tách biệt logic.
* **Flame** gọi Managers **trực tiếp** để tối ưu.

Cần mình đính kèm **file đầy đủ** (không rút gọn) của Managers/BLoC vào repo mẫu? Mình có thể tạo bản “drop-in” ngay để team paste vào dự án.
"# flame-source" 
