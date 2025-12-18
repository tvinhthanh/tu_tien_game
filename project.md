Rất hay 👏 — để team hoặc người mới vào dự án có thể **đọc và hiểu cấu trúc thư mục trong 5 phút**, mình sẽ thêm phần **“Cấu trúc thư mục chi tiết có chú thích”** vào README, giải thích từng folder, file, và vai trò.

Dưới đây là phiên bản **README.md hoàn chỉnh + chi tiết**, sẵn sàng chèn thẳng vào project (`/README.md`):

---

# 🌸 Tu Tiên Game (Playouu)

> **Một tựa game tu tiên mô phỏng hành trình tu luyện trở thành tiên nhân**
> xây dựng bằng **Flutter + Flame Engine**, kết hợp **Firebase** và **WebRTC** cho trải nghiệm đa nền tảng.

---

## 🎮 Giới thiệu

**Tu Tiên Game** là một game 2D phát triển bằng **Flutter** & **Flame Engine**, kết hợp phong cách **MMO Cultivation RPG**.
Người chơi bắt đầu từ cảnh giới thấp nhất và dần tu luyện, bức phá, diệt thú, thu thập bảo vật và đạt đến đỉnh phong tiên đạo.

---

## 🧱 Cấu trúc dự án chi tiết

### 📁 **lib/**

Chứa toàn bộ mã nguồn Dart của game.

```
lib/
├── blocs/(process)                 # 💠 BLoC: State management
│   ├── combat/                     # Logic điều khiển combat
│   ├── inventory/                  # Quản lý kho đồ và trang bị
│   ├── player/                     # Trạng thái người chơi (HP, EXP, cảnh giới)
│   └── stage/                      # Tiến trình vượt ải, tu luyện tầng
│
├── components/                     # 🧩 Thành phần Flame (Component Game)
│   ├── characters/                 # Component nhân vật và animation
│   │   ├── character_assets.dart   # Lấy asset nhân vật theo cảnh giới & giới tính
│   │   ├── character_load.dart     # Tải & hiển thị nhân vật
│   │   ├── effects/                # Hiệu ứng hình ảnh, animation Rive, Lottie
│   │   │   └── create_character.dart
│   │   └── info/                   # Hiển thị thông tin nhân vật
│   │       └── character_process_log.dart
│   │
│   ├── items/                      # Item, platform, vật phẩm hiển thị trong game
│   │   ├── get_flatform.dart
│   │   └── get_item.dart
│   │
│   ├── islands/(process)           # (dự phòng) Các đảo trong bản đồ
│   └── skills/   (process)         # (dự phòng) Kỹ năng chiến đấu, animation skill
│
├── core/(process)                  # ⚙️ Lõi hệ thống game
│   ├── combat/                     # Logic chiến đấu (PvE, PvP)
│   ├── cultivation/                # Hệ thống tu luyện, tính EXP, tốc độ
│   ├── idle/                       # Cơ chế tu luyện AFK
│   ├── progression/                # Quản lý tiến trình và thăng cấp cảnh giới
│   ├── upgrade/                    # Cơ chế bức phá, tăng chỉ số
│   ├── config/                     # Cấu hình constants, tham số game
│   │   └── game_constants.dart
│   ├── error/                      # Xử lý lỗi, crash
│   │   └── error_handler.dart
│   └── performance/                # Tối ưu hiệu suất Flame, quản lý tài nguyên
│       └── asset_manager.dart
│
├── data/(process)                           # 📜 Dữ liệu game (database nội bộ)
│   ├── items/                      # Danh sách vật phẩm
│   ├── realms/                     # Dữ liệu các cảnh giới (Luyện Khí, Trúc Cơ…)
│   ├── skills/                     # Kỹ năng, chiêu thức
│   └── stages/                     # Thông tin ải, boss, yêu thú
│
├── managers/(process)              # 🧭 Game Manager trung tâm
│   ├── game_manager.dart           # Quản lý state tổng thể game
│   ├── player_manager.dart         # Quản lý dữ liệu người chơi
│   ├── cultivation_manager.dart    # Điều phối tu luyện
│   ├── inventory_manager.dart      # Kho đồ
│   ├── ui_manager.dart             # Overlay, hiển thị component
│   └── audio_manager.dart          # Nhạc nền, SFX
│
├── models/(process)                # 📦 Mô hình dữ liệu (data model)
│   ├── combat/
│   ├── items/
│   ├── player/
│   │   └── playerModels.dart       # Cấu trúc dữ liệu nhân vật
│   └── stage/
│
├── screens/                        # 🖥️ Các màn hình chính của game
│   ├── start_screen.dart           # Màn hình bắt đầu
│   ├── home/                       # Trang chủ Flame Game
│   │   └── home_page_screen.dart
│   ├── character/                  # Tạo và hiển thị nhân vật
│   │   ├── create_character_screen.dart
│   │   └── test_screen.dart
│   ├── map/                        # Bản đồ tổng, di chuyển giữa đảo
│   │   └── map.dart
│   │   └── mapoverplay.dart
│   ├── map/overplay/huyencanh/     # 🔮 Mini Game Huyền Cảnh (Flame Scene)
│   │   ├── huyen_canh_game.dart    # Game chính của khu Huyền Cảnh
│   │   ├── huyen_canh_home.dart    # Màn hình home
│   │   ├── base_menu_screen.dart   # Base layout cho các trang con
│   │   ├── pages/                  # Các trang con: Thành Tích, Ngũ Hành, Xếp Hạng...
│   │   │   ├── archievement.dart
│   │   │   ├── five_element.dart
│   │   │   ├── rank.dart
│   │   │   ├── beast_hunting.dart
│   │   │   └── fate_cycle.dart
│   │   └── components/             # UI components riêng cho Huyền Cảnh
│   │       ├── header_setting_component.dart
│   │       ├── exp_bar.dart
│   │       ├── bot_menu.dart
│   │       ├── circle_avatar.dart
│   │       └── mini_icon.dart
│
├── services/(process)              # 🔌 Dịch vụ, logic bên ngoài
│   ├── cultivation_data.dart       # Xử lý dữ liệu tu luyện
│   ├── fake_data_player.dart       # Fake data demo
│   └── player_service.dart         # Service API (Firebase hoặc Local)
│
├── utils/                          # 🧮 Công cụ hỗ trợ
│   ├── app_colors.dart             # Màu sắc hệ thống
│   ├── lotties_assets.dart         # Danh sách file Lottie
│   ├── random_background.dart      # Random nền game
│   ├── spritesheet_utils.dart      # Cắt sprite & texture
│   └── tu_luyen_system.dart        # Hệ thống tính toán tu vi
│
└── widgets/                        # 🧱 Widget UI game
    ├── character/                  # Hiển thị nhân vật, giao diện overlay
    ├── common/                     # Các box, chat log, thanh sub bar
    ├── items/                      # Menu, top bar, bottom bar
    └── stage/                      # (dự phòng) UI theo từng tầng
```

---

## ⚙️ Công nghệ chính

| Loại                        | Mô tả                                                |
| --------------------------- | ---------------------------------------------------- |
| 🕹️ **Flame Engine**        | Dựng môi trường 2D, component, background, animation |
| 🧩 **Flutter Widgets**      | Kết hợp UI native với Flame overlay                  |
| 🪶 **Rive / Lottie**        | Animation cao cấp                                    |
| 🔥 **Firebase**             | Authentication & cloud data                          |
| 🌐 **WebRTC / Socket.IO**   | Kết nối real-time, voice chat                        |
| 🧠 **BLoC + Manager Layer** | State control, separation of logic                   |
| 🎵 **AudioPlayer**          | Nhạc nền, SFX chiến đấu                              |

---

## 🧩 Huyễn Cảnh Game Systems

| Thành phần                 | Vai trò                                               |
| -------------------------- | ----------------------------------------------------- |
| **HomeComponent**          | Màn chính hiển thị nhân vật, exp bar, menu            |
| **BaseMenuScreen**         | Layout dùng chung cho các trang trong Huyền Cảnh      |
| **HuyenCanhGame**          | Quản lý background, scene chuyển động, host component |
| **BotMenuComponent**       | Thanh menu đáy: Thành Tích, Ngũ Hành, Diệt Thú...     |
| **ExpBarComponent**        | Hiển thị tiến trình EXP & tốc độ tu luyện             |
| **CircleAvatarComponent**  | Avatar nhân vật (có border, radius, texture)          |
| **HeaderSettingComponent** | Thanh header top (menu cài đặt, profile...)           |

---

## 🏗️ Hướng dẫn build & chạy

```bash
flutter clean
flutter pub get
flutter run
```

Nếu gặp lỗi:

```
Error opening archive: Invalid file
Failed to extract manifest from APK
```

👉 Hãy:

1. Xóa thư mục `build/`
2. Sửa lại `android/build.gradle`:

   ```gradle
   buildToolsVersion "34.0.0"
   ```
3. Chạy lại `flutter pub get` + `flutter run`

---

## 🚀 Lộ trình phát triển

| Giai đoạn | Nội dung                                       | Trạng thái |
| --------- | ---------------------------------------------- | -------- |
| Phase 1   | Core hệ thống (Manager, UI Flame, Cultivation) | ✅ 80%  |
|           | Huyễn cảnh game                                | ✅ 80%  |
| Phase 2   | Core hệ thống (Manager, UI Flame, Cultivation) | ⏳      |
| Phase 3   | Core hệ thống (Manager, UI Flame, Cultivation) | ⏳      |
| Phase 4   | BLoC State Management + Combat System          | ⏳      |
| Phase 5   | Inventory + Multiplayer + Leaderboard MiniGame | ⏳      |
| Phase 6   | Firebase Sync + PvP Voice Chat                 | 🔜      |

---

## 📜 Mở rộng

* [ ] Hệ thống kỹ năng (Skill Tree)
* [ ] Thêm mini-game (Dược Viên, Luyện Đan, Săn Thú)
* [ ] Cơ chế auto-cultivation (Idle)
* [ ] Thành tựu toàn server (Global leaderboard)
* [ ] Tu luyện theo thời gian thực (server tick)

---

## 🧘‍♂️ Trích dẫn

> “Tu luyện không chỉ là đạt cảnh giới, mà là thấu hiểu chính mình qua từng tầng.”
> — *Đạo Hữu Thiên Vận*

---

## 📄 License

Dự án thuộc quyền sở hữu của nhóm **Playouu Studio**
Phát hành nội bộ phát triển.

---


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
I'll help you search through your project to understand its current setup and structure. Let me examine the key files to get a clear picture of your Flutter game project.


[4 tools called]

Now let me examine some key components to understand the game structure better:


[4 tools called]

Let me also check the assets and project structure to get a complete picture:


[3 tools called]

Based on my analysis of your **Tu Tiên Game** project, here's a comprehensive overview of your current setup:

## 🎮 **Project Overview**

Your project is a **Flutter-based cultivation MMO game** called "Tu Tiên Game" that combines:
- **Flame Engine** for 2D game development
- **Rive** for advanced animations
- **BLoC** for state management
- **Firebase** for backend services
- **WebRTC** for voice/video chat features

## 📁 **Current Project Structure**

### **✅ Well-Organized Architecture:**
```
```text
assets/
  animations/
  audio/
    music/
    sfx/
  data/
  fonts/
    Thu-Phap-Giao-Long-Free.ttf
  icons/
  images/
    backgrounds/
      bg-game-1.png
      bg-game-2.png
      bg-game-3.png
      bg-game-4.png
      bg-game-5.png
      bg-game-6.png
      BGLinhDien.png
      NenChat.png
      NenIcon.png
    characters/
      0-Nam.png
      0-Nu.png
      1-Nam.png
      1-Nu.png
      2-Nam.png
      2-Nu.png
      3-Nam.png
      3-Nu.png
      4-Nam.png
      4-Nu.png
    items/
      FullIcon.png
      FullItem.png
      NenIcon.png
    map-item/
      BeNgoi1.png
      BeNgoi2.png
      DaoBay.png
      LinhDien.png
    ui/
      KhungAvatar.png
      KhungAvatar2.png
    xich.png
  lottie/
    DotPha.json
    DotUp.mov
    enter_button.json
    fire.json
    gift_pop.json
    GiftTest.json
    hoa.json
    loading_animation.json
    logo3.json
    logo4.json
    splash_effect.json
    splash.json
    TamCanh.json
    TamMa.json
    thanhKN.json
    VongDat.json
    VongSang.json
    VongSet.json
    VongTrang.json
    VongVang.json
  rive/
    tutien-gop.riv
    tutien-tach.riv

lib/
  main.dart
  blocs/
    combat/
    inventory/
    player/
    stage/
  components/
    characters/
      character_assets.dart
      character_Load.dart
      effects/
        create_character.dart
      info/
        character_process_log.dart
    islands/
    items/
      get_flatform.dart
      get_item.dart
    skills/
  core/
    combat/
    cultivation/
    idle/
    progression/
    upgrade/
    config/
      game_constants.dart
    error/
      error_handler.dart
    performance/
      asset_manager.dart
  data/
    items/
    realms/
    skills/
    stages/
  managers/
  models/
    combat/
    items/
    player/
      playerModels.dart
    stage/
  screens/
    battle/
    character/
      create_character_screen.dart
      test_screen.dart
    home/
      home_page_screen.dart
    map/
lib/
  widgets/
    map_over/
      vienhoa/
        vienhoa_overlay.dart
        vienhoa_info_panel.dart
        vienhoa_actions.dart
      chudien/
        chudien_overlay.dart
        chudien_info_panel.dart
        chudien_actions.dart
      thuongdiem/
        thuongdiem_overlay.dart
        thuongdiem_shop_list.dart
        thuongdiem_item_detail.dart
      huyencanh/
        huyencanh_overlay.dart
        huyencanh_entry_requirements.dart
        huyencanh_rewards.dart
      linhdiem/
        linhdiem_overlay.dart
        linhdiem_platform_view.dart
        linhdiem_actions.dart
      kiemchi/
        kiemchi_overlay.dart
        kiemchi_training_panel.dart
        kiemchi_challenges.dart
      haidao/
        haidao_overlay.dart
        haidao_missions.dart
        haidao_rewards.dart
      map.dart
    shop/
    start_screen.dart
    tiendo/
    upgrade/
  services/
    cultivation_data.dart
    fake_data_player.dart
    player_service.dart
  utils/
    app_colors.dart
    lotties_assets.dart
    random_background.dart
    spritesheet_utils.dart
    tu_luyen_system.dart
  widgets/
    character/
      character_cultivation.dart
      character_main.dart
      character_name_input.dart
      character_overlay.dart
      cultivation_overplay.dart
      full_assets_character_over_play.dart
      full.dart
    common/
      infor_box.dart
      log_chat_game.dart
      ontime_process.dart
      subbar_game.dart
    items/
      bot_menu.dart
      sub_bar_widget.dart
      sub_bar.dart
      top_menu.dart
    stage/
```
```

### **🎯 Key Features Implemented:**

1. **Character System:**
   - Character creation screen
   - Character overlay with stats (level, stage, gender)
   - Character cultivation system

2. **Cultivation System:**
   - Tu Vi (cultivation points) progression
   - Item-based cultivation with efficiency calculations
   - Realm and floor progression system
   - Cultivation logs and process tracking

3. **Game UI:**
   - Home page with Flame game engine
   - Top and bottom menu systems
   - Log chat system for game events
   - Sub-bar for cultivation progress

4. **Navigation:**
   - Start screen
   - Character creation
   - Map/island navigation
   - Homepage with game overlay

### **🎨 Rich Asset Collection:**
- **Backgrounds:** 9 different game backgrounds
- **Characters:** 10 character sprites (male/female variants)
- **Animations:** 16 Lottie animations + 2 Rive files
- **UI Elements:** Icons, frames, and UI components
- **Audio:** Music and sound effects structure

### **🔧 Technical Stack:**
- **Flutter SDK:** ^3.8.1
- **Flame Engine:** ^1.20.0 (game engine)
- **State Management:** Flutter BLoC
- **Animations:** Rive + Lottie
- **Backend:** Firebase (Auth, Core)
- **Networking:** Dio + Socket.IO
- **Media:** Video player, image picker
- **Real-time:** WebRTC for voice/video chat

## 🚀 **Current Status Assessment:**

### **✅ What's Working Well:**
1. **Solid Foundation:** Well-structured project with clear separation of concerns
2. **Game Engine Integration:** Flame engine properly integrated with custom components
3. **Cultivation System:** Functional cultivation mechanics with item efficiency
4. **UI Components:** Comprehensive UI system with overlays and menus
5. **Asset Management:** Rich collection of game assets properly organized

### **⚠️ Areas That Need Attention:**
1. **Empty Bloc Directories:** The `blocs/` folders exist but contain no files yet
2. **Empty Core Directories:** The `core/` system folders are empty
3. **State Management:** BLoC implementation appears incomplete
4. **Game Progression:** Core game systems (combat, progression, upgrade) not implemented

### **🎯 Next Steps Recommendations:**

1. **Implement BLoC State Management:**
   - Create player, combat, inventory, and stage blocs
   - Connect UI to state management

2. **Complete Core Systems:**
   - Combat system
   - Progression mechanics
   - Upgrade systems
   - Idle mechanics

3. **Backend Integration:**
   - Connect Firebase services
   - Implement real-time features
   - Add multiplayer capabilities

4. **Game Content:**
   - Implement stage progression
   - Add skill systems
   - Create item databases
5. **Game core**
   - A Game World Have Many mini game in these
   - Every mini game will have 60 present data from main game
   - Mini game learderboards will have item ( for ranking ) to using for main charracter
Your project has an **excellent foundation** with a well-thought-out architecture and rich assets. The cultivation system is functional, and the UI framework is solid. The main work needed is implementing the core game systems and completing the state management integration.

Would you like me to help you implement any specific part of the game, such as the BLoC state management, combat system, or any other feature?

╔════════════════════════════════════════════════╗
║                FLUTTER + FLAME (FE)             ║
║  - Render map, nhân vật, animation             ║
║  - Gửi input, event (move, attack, chat)       ║
║  - Nhận data realtime qua socket                ║
╚════════════════════════════════════════════════╝
                ⇅ WebSocket / Socket.IO
╔════════════════════════════════════════════════╗
║                BACKEND (NodeJS / NestJS)        ║
║  - Quản lý kết nối (socket hub)                ║
║  - Logic game server (position, battle, state) ║
║  - Pub/Sub với Redis                           ║
║  - Batch write xuống DB (không write liên tục) ║
╚════════════════════════════════════════════════╝
                ⇅ Pub/Sub + Cache
╔════════════════════════════════════════════════╗
║            REDIS (in-memory layer)              ║
║  - Cache realtime state: map, exp, hp, chat... ║
║  - Sync cluster BE, tránh bottleneck DB        ║
╚════════════════════════════════════════════════╝
                ⇅ Bulk insert / periodic write
╔════════════════════════════════════════════════╗
║             DATABASE (Postgres / MongoDB)       ║
║  - Lưu dữ liệu lâu dài (user, map, quest...)   ║
║  - Chỉ ghi định kỳ hoặc khi logout/level-up    ║
╚════════════════════════════════════════════════╝
| Thư mục       | Ghi chú                                                                        |
| ------------- | ------------------------------------------------------------------------------ |
| `components/` |   chứa các `Flame Component` (item, island, character, skill, etc.) |
| `screens/`    |   UI screen và Flame integration (map, home, character, battle…)    |
| `widgets/`    |   Flutter overlay, menu, panel, info box…                           |
| `utils/`      |   helper, random, màu, spritesheet…                                 |
| `services/`   |   tạm thời chứa fake API, sau này chuyển thành service thật         |
| `core/`       |   logic “thuần gameplay” (exp, realm, progression, cultivation…)    |
| `models/`     |   data model class, dùng chung FE/BE                                |
