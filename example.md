tuyệt vời. dưới đây là gói “mẫu chạy được” cho **GameManager + PlayerManager + CombatManager** kèm **BLoC** và một **sơ đồ quan hệ**. bạn có thể **copy nguyên khối vào README** (hoặc tách file như đường dẫn mình ghi). mẫu này đủ để:

* lưu & cập nhật trạng thái nhân vật (EXP, cảnh giới, tốc độ tu luyện)
* xử lý chiến đấu đơn giản với quái (tính sát thương, thưởng EXP)
* bắc cầu giữa **Flame** (managers) ↔ **Flutter UI** (BLoC)

---

# 🧩 Core Managers + BLoC (mẫu hoàn chỉnh)

## 🗺️ Tổng quan kiến trúc

```
           ┌──────────────────────────┐
           │        Flutter UI        │  (Widgets)
           │   (screens, overlays)    │
           └───────────▲──────────────┘
                       │  (listen)
                 ┌─────┴─────┐   emits states
                 │   BLoC    │  (PlayerBloc / CombatBloc)
                 └─────▲─────┘
                       │  (uses)
               ┌───────┴─────────┐
               │   Managers      │  (Game/Player/Combat)
               │  (domain logic) │
               └───▲────────▲────┘
                   │        │
             ┌─────┴─┐  ┌──┴─────┐
             │Models │  │ Services│ (storage/network - optional)
             └───────┘  └─────────┘
```

* **Managers**: nơi xử lý **logic game cốt lõi** (tu luyện, exp, chiến đấu) + phát sự kiện (stream) cho UI.
* **BLoC**: chuyển đổi **event từ UI** thành **state** dựa trên dữ liệu/luồng từ Managers → UI render mượt & tách biệt.
* **Flame Components** thường gọi **Managers** trực tiếp (ít “widget tree”), còn **UI Flutter** (overlay, menu) lắng nghe **BLoC**.

---

## 📦 Models (đặt trong `lib/models/`)

### `models/player/realm_level.dart`

```dart
enum RealmLevel {
  luyenKhi, trucCo, kimDan, nguyenAnh, hoaThan;

  String get nameVi => switch (this) {
        RealmLevel.luyenKhi => 'Luyện Khí',
        RealmLevel.trucCo  => 'Trúc Cơ',
        RealmLevel.kimDan  => 'Kim Đan',
        RealmLevel.nguyenAnh => 'Nguyên Anh',
        RealmLevel.hoaThan => 'Hóa Thần',
      };
}
```

### `models/player/player.dart`

```dart
import 'realm_level.dart';

class Player {
  final String id;
  final String name;
  final bool male;
  final RealmLevel realm;
  final int stage;         // tầng trong cảnh giới
  final int exp;           // exp hiện tại của tầng
  final int expToNext;     // exp cần để lên tầng tiếp theo
  final double speed;      // tốc độ tu luyện (EXP/s), có thể là base + bonus

  const Player({
    required this.id,
    required this.name,
    required this.male,
    required this.realm,
    required this.stage,
    required this.exp,
    required this.expToNext,
    required this.speed,
  });

  Player copyWith({
    String? id,
    String? name,
    bool? male,
    RealmLevel? realm,
    int? stage,
    int? exp,
    int? expToNext,
    double? speed,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      male: male ?? this.male,
      realm: realm ?? this.realm,
      stage: stage ?? this.stage,
      exp: exp ?? this.exp,
      expToNext: expToNext ?? this.expToNext,
      speed: speed ?? this.speed,
    );
  }

  double get progress => expToNext == 0 ? 0 : exp / expToNext;
}
```

### `models/combat/monster.dart`

```dart
class Monster {
  final String id;
  final String name;
  final int level;       // cấp quái
  final int hp;
  final int attack;
  final int expReward;

  const Monster({
    required this.id,
    required this.name,
    required this.level,
    required this.hp,
    required this.attack,
    required this.expReward,
  });

  static const wolf = Monster(
    id: 'wolf', name: 'Hoang Sói', level: 1, hp: 20, attack: 3, expReward: 10);
}
```

---

## ⚙️ Managers (đặt trong `lib/managers/`)

### `managers/game_manager.dart`

```dart
import 'dart:async';
import 'package:tu_tien_game/managers/player_manager.dart';
import 'package:tu_tien_game/managers/combat_manager.dart';

/// Quản lý vòng đời game + “cục dây nối” giữa các manager.
class GameManager {
  GameManager._();
  static final instance = GameManager._();

  late final PlayerManager player;
  late final CombatManager combat;

  Future<void> init() async {
    player = PlayerManager();
    await player.load(); // load từ storage/network nếu có

    combat = CombatManager(playerManager: player);
  }

  /// tiện ích tick tu luyện theo thời gian (AFK/online)
  Timer? _tickTimer;
  void startCultivationTick() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      player.gainExpFromSpeed();
    });
  }

  void dispose() {
    _tickTimer?.cancel();
    player.dispose();
    combat.dispose();
  }
}
```

### `managers/player_manager.dart`

```dart
import 'dart:async';
import 'package:tu_tien_game/models/player/player.dart';
import 'package:tu_tien_game/models/player/realm_level.dart';

/// Nơi xử lý logic EXP, thăng tầng, thăng cảnh giới, tốc độ tu luyện...
class PlayerManager {
  final _controller = StreamController<Player>.broadcast();
  Player _state = const Player(
    id: 'p1',
    name: 'Thiên Vận',
    male: true,
    realm: RealmLevel.luyenKhi,
    stage: 1,
    exp: 0,
    expToNext: 800,
    speed: 3.0, // EXP/s
  );

  Stream<Player> get stream => _controller.stream;
  Player get snapshot => _state;

  Future<void> load() async {
    // TODO: load from storage/server if needed
    _emit();
  }

  void setSpeed(double speed) {
    _state = _state.copyWith(speed: speed);
    _emit();
  }

  void addExp(int amount) {
    var exp = _state.exp + amount;
    var stage = _state.stage;
    var expToNext = _state.expToNext;
    var realm = _state.realm;

    while (exp >= expToNext) {
      exp -= expToNext;
      stage += 1;

      // ví dụ đổi cảnh giới mỗi 10 tầng
      if (stage > 10) {
        stage = 1;
        realm = _nextRealm(realm);
      }

      expToNext = _nextExpThreshold(realm, stage);
    }

    _state = _state.copyWith(exp: exp, stage: stage, realm: realm, expToNext: expToNext);
    _emit();
  }

  void gainExpFromSpeed() {
    addExp(_state.speed.floor()); // mỗi tick 1s
  }

  int _nextExpThreshold(RealmLevel realm, int stage) {
    // đơn giản hoá: base theo realm + stage
    final realmBase = switch (realm) {
      RealmLevel.luyenKhi => 800,
      RealmLevel.trucCo  => 1400,
      RealmLevel.kimDan  => 2200,
      RealmLevel.nguyenAnh => 3500,
      RealmLevel.hoaThan => 5200,
    };
    return (realmBase * (1 + (stage - 1) * 0.15)).round();
  }

  RealmLevel _nextRealm(RealmLevel r) {
    final values = RealmLevel.values;
    final idx = values.indexOf(r);
    return values[(idx + 1).clamp(0, values.length - 1)];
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
  final Monster monster;
  final bool playerWin;
  final int damageTaken;
  final int expGained;

  const CombatResult({
    required this.monster,
    required this.playerWin,
    required this.damageTaken,
    required this.expGained,
  });
}

/// Combat đơn giản: so cấp, tính dmg, thưởng EXP.
class CombatManager {
  final PlayerManager playerManager;
  final _resultController = StreamController<CombatResult>.broadcast();

  CombatManager({required this.playerManager});
  Stream<CombatResult> get results => _resultController.stream;

  Future<void> fight(Monster m) async {
    // mô phỏng: nếu speed càng cao => “chiến lực” cao hơn xíu
    final player = playerManager.snapshot;
    final playerPower = (player.stage + player.speed ~/ 5).clamp(1, 999);
    final monsterPower = (m.level + m.attack ~/ 2).clamp(1, 999);

    final win = playerPower >= monsterPower;
    final exp = win ? m.expReward : (m.expReward * 0.2).round();

    // cập nhật EXP cho player
    playerManager.addExp(exp);

    _resultController.add(
      CombatResult(
        monster: m,
        playerWin: win,
        damageTaken: win ? (m.attack ~/ 2) : m.attack,
        expGained: exp,
      ),
    );
  }

  void dispose() => _resultController.close();
}
```

---

## 🧠 BLoC (đặt trong `lib/blocs/`)

### `blocs/player/player_event.dart`

```dart
import 'package:equatable/equatable.dart';

abstract class PlayerEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class PlayerStarted extends PlayerEvent {}
class PlayerGainExp extends PlayerEvent {
  final int amount;
  PlayerGainExp(this.amount);
  @override
  List<Object?> get props => [amount];
}
class PlayerSetSpeed extends PlayerEvent {
  final double speed;
  PlayerSetSpeed(this.speed);
  @override
  List<Object?> get props => [speed];
}
```

### `blocs/player/player_state.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:tu_tien_game/models/player/player.dart';

abstract class PlayerState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PlayerInitial extends PlayerState {}
class PlayerLoaded extends PlayerState {
  final Player player;
  PlayerLoaded(this.player);

  @override
  List<Object?> get props => [player];
}
```

### `blocs/player/player_bloc.dart`

```dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'player_event.dart';
import 'player_state.dart';
import 'package:tu_tien_game/managers/game_manager.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  late final StreamSubscription _sub;

  PlayerBloc() : super(PlayerInitial()) {
    on<PlayerStarted>((event, emit) async {
      final gm = GameManager.instance;
      await gm.init();

      // đẩy state ban đầu
      emit(PlayerLoaded(gm.player.snapshot));

      // lắng nghe stream từ PlayerManager -> emit state mới
      _sub = gm.player.stream.listen((player) {
        add(PlayerGainExp(0)); // kích hoạt rebuild bằng cách chain event
        emit(PlayerLoaded(player));
      });

      gm.startCultivationTick(); // tick exp/s
    });

    on<PlayerGainExp>((event, emit) {
      final gm = GameManager.instance;
      if (event.amount > 0) gm.player.addExp(event.amount);
      emit(PlayerLoaded(gm.player.snapshot));
    });

    on<PlayerSetSpeed>((event, emit) {
      final gm = GameManager.instance;
      gm.player.setSpeed(event.speed);
      emit(PlayerLoaded(gm.player.snapshot));
    });
  }

  @override
  Future<void> close() {
    _sub.cancel();
    GameManager.instance.dispose();
    return super.close();
  }
}
```

### `blocs/combat/combat_event.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:tu_tien_game/models/combat/monster.dart';

abstract class CombatEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CombatStartFight extends CombatEvent {
  final Monster monster;
  CombatStartFight(this.monster);

  @override
  List<Object?> get props => [monster];
}
```

### `blocs/combat/combat_state.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:tu_tien_game/managers/combat_manager.dart';

abstract class CombatState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CombatIdle extends CombatState {}
class CombatResultState extends CombatState {
  final CombatResult result;
  CombatResultState(this.result);

  @override
  List<Object?> get props => [result];
}
```

### `blocs/combat/combat_bloc.dart`

```dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'combat_event.dart';
import 'combat_state.dart';
import 'package:tu_tien_game/managers/game_manager.dart';

class CombatBloc extends Bloc<CombatEvent, CombatState> {
  late final StreamSubscription _sub;

  CombatBloc() : super(CombatIdle()) {
    on<CombatStartFight>((event, emit) async {
      final gm = GameManager.instance;
      await gm.combat.fight(event.monster);
    });

    // listen kết quả combat -> phát state
    final gm = GameManager.instance;
    _sub = gm.combat.results.listen((res) {
      add(_EmitInternal(res));
    });

    on<_EmitInternal>((event, emit) => emit(CombatResultState(event.payload)));
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}

class _EmitInternal extends CombatEvent {
  final dynamic payload;
  _EmitInternal(this.payload);
}
```

---

## 🔌 Khởi tạo & wiring (ví dụ trong `main.dart`)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tu_tien_game/blocs/player/player_bloc.dart';
import 'package:tu_tien_game/blocs/player/player_event.dart';
import 'package:tu_tien_game/blocs/combat/combat_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TuTienApp());
}

class TuTienApp extends StatelessWidget {
  const TuTienApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => PlayerBloc()..add(PlayerStarted())),
        BlocProvider(create: (_) => CombatBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(child: Text('Tu Tien Game – wiring ready')),
        ),
      ),
    );
  }
}
```

---

## 🧪 Cách dùng trong UI/Flame

* **Flutter UI**: lắng nghe `PlayerBloc` để render EXP/Realm/Speed.
* **Flame Component**: gọi trực tiếp `GameManager.instance.player.addExp(...)` hoặc `GameManager.instance.combat.fight(monster)`; nếu component cần “reactive”, có thể **subscribe stream** của `PlayerManager` (nhưng nhớ dispose).

### Ví dụ gọi combat từ UI Flutter:

```dart
context.read<CombatBloc>().add(CombatStartFight(Monster.wolf));
```

### Ví dụ hiển thị EXP/tiến độ:

```dart
BlocBuilder<PlayerBloc, PlayerState>(
  builder: (context, state) {
    if (state is! PlayerLoaded) return const SizedBox.shrink();
    final p = state.player;
    return Column(
      children: [
        Text('${p.name} • ${p.realm.nameVi} - Tầng ${p.stage}'),
        Text('EXP: ${p.exp}/${p.expToNext} (${(p.progress*100).toStringAsFixed(0)}%)'),
        Text('Speed: ${p.speed.toStringAsFixed(1)} EXP/s'),
      ],
    );
  },
);
```

---

## 🧭 Vì sao cần **Manager** & **BLoC**? (core giải thích)

* **Manager (Game/Player/Combat)**:

  * Nơi chứa **logic miền (domain)**: tính EXP, thăng tầng, trận đấu, tick thời gian…
  * Không phụ thuộc UI → dùng lại được cho **Flame** & **Flutter Widget**.
  * Expose **Stream** để ai cần subscribe đều nhận được (Flame overlay, BLoC, debug tools…).

* **BLoC**:

  * **Trình bọc UI**: nhận event từ người dùng (nhấn nút “Thách đấu”, đổi tốc độ…), dùng **Managers** để xử lý, rồi phát **State** cho UI render.
  * Giúp UI **đơn giản** (stateless), chuyển đổi logic sang nơi chuyên trách (Managers).

* **Mối quan hệ**:

  * UI → **BLoC** (event) → **Managers** (xử lý) → (stream) → **BLoC** (emit state) → UI render.
  * **Flame Component** có thể gọi **Managers** **trực tiếp** (để sát gameplay), còn UI Flutter thì **qua BLoC** (đúng pattern).
  * Nhờ vậy, gameplay trong Flame vẫn mượt (ít rebuild), UI vẫn chuẩn kiến trúc.

---

## ✅ Bạn nhận được gì từ bộ khung này?

* **Cắm là chạy**: chỉ cần copy đúng file & import.
* **Rõ ràng trách nhiệm**:

  * PlayerManager lo EXP/realm/speed
  * CombatManager lo trận đấu + thưởng EXP
  * GameManager nối & tick
  * BLoC làm cầu nối cho UI
* **Mở rộng dễ**: thêm lưu trữ (shared prefs/Firebase), thêm skill, buff, debuff chỉ việc tăng Manager/Model.

> cần mình thêm phần **lưu local** (shared_preferences/hive) hay **hook Flame Overlay** mẫu cho `ExpBarComponent` đọc `PlayerBloc` không? nói mình gắn vào luôn nhé.
