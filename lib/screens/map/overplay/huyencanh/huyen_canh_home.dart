import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:tu_tien_game/components/characters/character_assets.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/header_setting_component.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/huyen_canh_game.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/pages/home.dart';

class HomeScreen extends PositionComponent with HasGameRef<HuyenCanhGame> {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Header như cũ
    final headerSprite = await Sprite.load('backgrounds/header_setting.png');
    add(
      HeaderSettingComponent(
          spriteBg: headerSprite,
          screenWidth: gameRef.size.x,
        )
        ..position = Vector2(0, gameRef.size.y * 0.3)
        ..anchor = Anchor.bottomLeft,
    );

    // NHÉT HomeComponent vào host (thay vì add trực tiếp vào scene)
    await gameRef.showInHost(
      HomeComponent(
        name: 'Thiên Vận',
        gender: CharacterGender.male,
        level: CultivationLevel.level2,
        stage: 2,
        expProgress: 0.75,
        finedSpeed: 10,
      ),
    );
  }
}
