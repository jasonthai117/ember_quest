import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../ember_quest.dart';
import 'heart.dart';

class Hud extends PositionComponent with HasGameReference<EmberQuestGame> {
  late TextComponent _scoreTextComponent;
  late TextComponent _worldTextComponent;

  @override
  Future<void> onLoad() async {
    _scoreTextComponent = TextComponent(
      text: '${game.starsCollected}',
      textRenderer: TextPaint(
        style: const TextStyle(fontSize: 32, color: Colors.white),
      ),
      anchor: Anchor.center,
      position: Vector2(game.size.x - 60, 32),
    );
    add(_scoreTextComponent);

    _worldTextComponent = TextComponent(
      text: 'World ${game.currentWorld}',
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 24,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(game.size.x / 2, 32),
    );
    add(_worldTextComponent);

    add(
      SpriteComponent(
        sprite: Sprite(game.images.fromCache('star.png')),
        position: Vector2(game.size.x - 100, 32),
        size: Vector2.all(32),
        anchor: Anchor.center,
      ),
    );

    for (var i = 1; i <= game.health; i++) {
      add(
        HeartHealthComponent(
          heartNumber: i,
          position: Vector2(10 + (i - 1) * 40.0, 20),
          size: Vector2.all(32),
        ),
      );
    }
  }

  @override
  void update(double dt) {
    _scoreTextComponent.text = '${game.starsCollected}';
    _worldTextComponent.text = 'World ${game.currentWorld}';
  }
}