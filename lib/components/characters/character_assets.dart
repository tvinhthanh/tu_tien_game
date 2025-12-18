// lib/utils/character_assets.dart

/// Quản lý tất cả assets liên quan đến character
class CharacterAssets {
  const CharacterAssets._();

  // ========= CHARACTER IMAGES =========

  /// Nam - Level 1
  static const String maleLevel1 = 'assets/images/characters/1-Nam.png';

  /// Nam - Level 2
  static const String maleLevel2 = 'characters/2-Nam.png';

  /// Nam - Level 3
  static const String maleLevel3 = 'assets/images/characters/3-Nam.png';

  /// Nam - Level 0
  static const String maleLevel4 = 'assets/images/characters/0-Nam.png';

  /// Nữ - Level 1
  static const String femaleLevel1 = 'assets/images/characters/1-Nu.png';

  /// Nữ - Level 2
  static const String femaleLevel2 = 'assets/images/characters/2-Nu.png';

  /// Nữ - Level 3
  static const String femaleLevel3 = 'assets/images/characters/3-Nu.png';

  /// Nữ - Level 0
  static const String femaleLevel4 = 'assets/images/characters/0-Nu.png';
  // ========= BACKGROUND IMAGES =========

  // /// Background Level 1
  // static const String bgLevel1 = 'assets/images/bg-tutien1.png';

  // /// Background Level 2
  // static const String bgLevel2 = 'assets/images/bg-tutien2.png';

  // /// Background Level 3
  // static const String bgLevel3 = 'assets/images/bg-tutien3.png';

  // ========= HELPER METHODS =========

  /// Lấy character image theo gender và level
  static String getCharacterImage({
    required String gender,
    required int level,
  }) {
    final isMale = gender.toLowerCase() == 'male';

    switch (level) {
      case 1:
        return isMale ? maleLevel1 : femaleLevel1;
      case 2:
        return isMale ? maleLevel2 : femaleLevel2;
      case 3:
        return isMale ? maleLevel3 : femaleLevel3;
      default:
        return isMale ? maleLevel1 : femaleLevel1;
    }
  }

  // / Lấy background theo level
  // static String getBackgroundImage(int level) {
  //   switch (level) {
  //     case 1:
  //       return bgLevel1;
  //     case 2:
  //       return bgLevel2;
  //     case 3:
  //       return bgLevel3;
  //     default:
  //       return bgLevel1;
  //   }
  // }

  /// Map tất cả character images
  static const Map<String, Map<int, String>> allCharacterImages = {
    'male': {1: maleLevel1, 2: maleLevel2, 3: maleLevel3},
    'female': {1: femaleLevel1, 2: femaleLevel2, 3: femaleLevel3},
  };

  /// Map tất cả background images
  // static const Map<int, String> allBackgroundImages = {
  //   1: bgLevel1,
  //   2: bgLevel2,
  //   3: bgLevel3,
  // };
}

/// Enum cho gender (tránh typo)
enum CharacterGender {
  male('male', 'Nam'),
  female('female', 'Nữ');

  final String value;
  final String displayName;

  const CharacterGender(this.value, this.displayName);

  static CharacterGender fromString(String value) {
    return CharacterGender.values.firstWhere(
      (e) => e.value.toLowerCase() == value.toLowerCase(),
      orElse: () => CharacterGender.male,
    );
  }
}

/// Enum cho cultivation level
enum CultivationLevel {
  level1(1, 'Luyện Khí', 'Luyện khí kỳ'),
  level2(2, 'Trúc Cơ', 'Trúc cơ kỳ'),
  level3(3, 'Kim Đan', 'Kim đan kỳ');

  final int value;
  final String shortName;
  final String fullName;

  const CultivationLevel(this.value, this.shortName, this.fullName);

  static CultivationLevel fromInt(int value) {
    return CultivationLevel.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CultivationLevel.level1,
    );
  }

  /// Tên đầy đủ với tầng
  String getFullNameWithStage(int stage) {
    return '$fullName tầng $stage';
  }
}
