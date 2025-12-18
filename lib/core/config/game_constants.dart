/// Game configuration constants
class GameConstants {
  // Player Configuration
  static const int initialPlayerLevel = 1;
  static const int initialPlayerPower = 100;
  static const int initialPlayerGold = 5000;
  static const int initialPlayerStar = 1000;
  
  // Cultivation System
  static const int maxTuViPerLevel = 100000;
  static const int cultivationTimeoutSeconds = 3600; // 1 hour
  static const List<String> realmNames = [
    'Luyện khí kỳ',
    'Trúc cơ kỳ',
    'Kim đan kỳ',
    'Nguyên anh kỳ',
    'Hóa thần kỳ',
    'Luyện hư kỳ',
    'Hợp thể kỳ',
    'Đại thừa kỳ',
    'Độ kiếp kỳ',
    'Tiên nhân kỳ',
  ];
  
  // Item Quality Levels
  static const Map<String, int> itemQualityLevels = {
    'thấp': 1,
    'trung': 2,
    'cao': 3,
    'tuyệt phẩm': 4,
    'thần cấp': 5,
    'tiên cấp': 6,
  };
  
  // UI Configuration
  static const double defaultButtonHeight = 48.0;
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  
  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 500);
  static const Duration longAnimationDuration = Duration(milliseconds: 1000);
  
  // Asset Paths
  static const String backgroundPath = 'backgrounds/';
  static const String characterPath = 'characters/';
  static const String itemPath = 'items/';
  static const String uiPath = 'ui/';
  static const String lottiePath = 'lottie/';
  static const String rivePath = 'rive/';
  
  // Network Configuration
  static const Duration networkTimeout = Duration(seconds: 30);
  static const int maxRetryAttempts = 3;
  
  // Storage Keys
  static const String playerDataKey = 'player_data';
  static const String inventoryDataKey = 'inventory_data';
  static const String settingsDataKey = 'settings_data';
  
  // Game Balance
  static const Map<String, int> itemExpValues = {
    'Tây Tuỳ Đan': 80,
    'Huyết Linh Đan': 150,
    'Thiên Linh Đan': 300,
    'Cửu Chuyển Kim Đan': 500,
  };
  
  static const Map<String, Duration> itemTimeouts = {
    'Tây Tuỳ Đan': Duration(hours: 1),
    'Huyết Linh Đan': Duration(hours: 2),
    'Thiên Linh Đan': Duration(hours: 4),
    'Cửu Chuyển Kim Đan': Duration(hours: 8),
  };
}

/// Game color scheme
class GameColors {
  static const int primaryColor = 0xFF6A4C93;
  static const int secondaryColor = 0xFF4ECDC4;
  static const int accentColor = 0xFFFFE66D;
  static const int errorColor = 0xFFFF6B6B;
  static const int successColor = 0xFF51CF66;
  static const int warningColor = 0xFFFFD43B;
  
  // Cultivation realm colors
  static const Map<String, int> realmColors = {
    'Luyện khí kỳ': 0xFF8B4513,
    'Trúc cơ kỳ': 0xFF228B22,
    'Kim đan kỳ': 0xFFFFD700,
    'Nguyên anh kỳ': 0xFF9370DB,
    'Hóa thần kỳ': 0xFFFF6347,
  };
  
  // Item quality colors
  static const Map<String, int> qualityColors = {
    'thấp': 0xFF808080,
    'trung': 0xFF32CD32,
    'cao': 0xFF4169E1,
    'tuyệt phẩm': 0xFF9370DB,
    'thần cấp': 0xFFFFD700,
    'tiên cấp': 0xFFFF6347,
  };
}

/// Game text constants
class GameTexts {
  // Common messages
  static const String loadingMessage = 'Đang tải...';
  static const String errorMessage = 'Đã xảy ra lỗi';
  static const String successMessage = 'Thành công';
  static const String confirmMessage = 'Xác nhận';
  static const String cancelMessage = 'Hủy';
  
  // Cultivation messages
  static const String cultivationSuccess = 'Tu luyện thành công!';
  static const String cultivationFailed = 'Tu luyện thất bại!';
  static const String itemUsedUp = 'Vật phẩm đã hết!';
  static const String itemOnCooldown = 'Vật phẩm chưa thể sử dụng!';
  
  // Level up messages
  static const String levelUpMessage = 'Chúc mừng! Bạn đã lên cấp!';
  static const String realmBreakthrough = 'Đột phá cảnh giới thành công!';
  
  // Error messages
  static const String networkError = 'Lỗi kết nối mạng';
  static const String storageError = 'Lỗi lưu trữ dữ liệu';
  static const String validationError = 'Dữ liệu không hợp lệ';
}

