import 'package:flame/components.dart';
import '../ember_quest.dart';

enum HeartState { available, unavailable }

class HeartHealthComponent extends SpriteGroupComponent<HeartState>
    with HasGameReference<EmberQuestGame> {
  final int heartNumber;

  HeartHealthComponent({
    required this.heartNumber,
    required super.position,
    required super.size,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprites = {
      HeartState.available: Sprite(game.images.fromCache('heart.png')),
      HeartState.unavailable: Sprite(game.images.fromCache('heart_half.png')),
    };
    current = HeartState.available;
  }

  @override
  void update(double dt) {
    current = (game.health < heartNumber)
        ? HeartState.unavailable
        : HeartState.available;
    super.update(dt);
  }
}