import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/characters/info/character_process_log.dart';
import 'package:tu_tien_game/widgets/common/infor_box.dart';
import 'package:tu_tien_game/widgets/items/bot_menu.dart';
import 'package:tu_tien_game/widgets/items/top_menu.dart';

class HomePageScreen extends FlameGame {
  SpriteComponent? backgroundComponent;
  TopMenuComponent? topMenu;
  BotMenuComponent? botMenu;
  PlayerHeaderBox? playerHeader;
  LogChatComponent? logChat;

  double progress = 0.4;

  // ✅ Navigation callback
  Function(String route)? onNavigate;

  // ✅ Player stats
  int currentExp = 68788;
  int maxExp = 100000;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // === Load nền ===
    final bgImage = await images.load('backgrounds/BGLinhDien.png');
    backgroundComponent = SpriteComponent(
      sprite: Sprite(bgImage),
      size: size,
      priority: -1,
    );
    add(backgroundComponent!);

    // === Header bên trái ===
    playerHeader = PlayerHeaderBox()..position = Vector2(10, 30);
    add(playerHeader!);

    // === Menu trên ===
    topMenu = TopMenuComponent(
      onMenuTap: (itemKey) => _handleMenuTap(itemKey),
      menuHeight: 60,
      spacing: 14,
    );
    add(topMenu!);

    // === Menu dưới ===
    botMenu = BotMenuComponent(
      onMenuTap: (itemKey) => _handleMenuTap(itemKey),
      menuHeight: 60,
      spacing: 12,
    );
    add(botMenu!);

    // ✅ Log Chat dưới cùng
    logChat = LogChatComponent(chatHeight: 190, maxLogs: 50);
    add(logChat!);

    // ✅ Log khởi đầu
    _initializeLogs();
  }

  // ✅ Khởi tạo log ban đầu
  void _initializeLogs() {
    Future.delayed(const Duration(milliseconds: 500), () {
      addLog('🎮 Chào mừng đến Tu Tiên Game!', LogType.special);
      addLog('Hệ thống đã sẵn sàng...', LogType.success);
      addLog('Tu Vi: $currentExp / $maxExp', LogType.normal);
    });
  }

  void _handleMenuTap(String itemKey) {
    print('Handling: $itemKey');

    // ✅ Log khi tap menu
    switch (itemKey) {
      case 'kydanh':
        addLog('📜 Mở Ký Danh...', LogType.normal);
        break;
      case 'nhiemvu':
        addLog('📋 Kiểm tra Nhiệm Vụ...', LogType.normal);
        break;
      case 'sukien':
        addLog('🎉 Xem Sự Kiện...', LogType.warning);
        break;
      case 'tienbang':
        addLog('🏆 Mở Tiên Bảng...', LogType.success);
        break;
      case 'daolu':
        addLog('🧭 Tìm Đạo Lữ...', LogType.normal);
        break;
      case 'sudo':
        addLog('👥 Quản lý Sư Đồ...', LogType.normal);
        break;
      // Bot Menu items
      case 'bangphai':
        addLog('🏛️ Mở Bang Phái...', LogType.normal);
        break;
      case 'bachbao':
        addLog('🎒 Mở Bách Bảo...', LogType.normal);
        break;
      case 'luyendan':
        addLog('⚗️ Bắt đầu Luyện Đan...', LogType.warning);
        break;
      case 'chebien':
        addLog('🔨 Chế Biến vật phẩm...', LogType.normal);
        break;
      case 'giaotrienh':
        addLog('📖 Xem Giáo Trinh...', LogType.normal);
        break;
      case 'thanhthach':
        addLog('⚔️ Thách Đấu...', LogType.error);
        break;
      case 'dongphu':
        // ✅ Sử dụng callback để navigate
        addLog('🚪 Đang vào Động Phủ...', LogType.special);
        // overlays.add('MapOverlay');
        onNavigate?.call('/map');
        break;
      case 'lichluyen':
        addLog('📅 Xem Lịch Luyện...', LogType.normal);
        break;
      default:
        addLog('Thực hiện: $itemKey', LogType.normal);
    }
  }

  // ✅ Phương thức thêm log
  void addLog(String message, [LogType type = LogType.normal]) {
    logChat?.addLog(message, type);
  }

  // ✅ Xóa tất cả log
  void clearLogs() {
    logChat?.clearLogs();
  }

  // ✅ Update SubBar values
  void updateSubBarValues(int current, int max) {
    currentExp = current;
    maxExp = max;
    addLog('✨ Tu Vi tăng lên: $current / $max', LogType.success);
  }

  // ✅ Thêm exp
  void addExp(int amount, {String source = 'Tu Luyện'}) {
    final oldExp = currentExp;
    currentExp += amount;

    if (currentExp > maxExp) {
      currentExp = maxExp;
    }

    updateSubBarValues(currentExp, maxExp);
    addLog('💫 +$amount EXP từ $source', LogType.special);

    // Check level up
    if (currentExp >= maxExp && oldExp < maxExp) {
      addLog('🎉 Chúc mừng! Đã đạt Tu Vi tối đa!', LogType.warning);
    }
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);

    backgroundComponent?.size = canvasSize;
    topMenu?.position = Vector2(canvasSize.x / 2, 110);
    botMenu?.position = Vector2(canvasSize.x / 2, canvasSize.y - 260);

    // ✅ LogChat ở bottom của màn hình
    final logChatHeight = 0.0;
    logChat?.position = Vector2(0, canvasSize.y - logChatHeight);
  }
}
