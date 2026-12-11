import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../ember_quest.dart';

class PowerUp extends SpriteComponent with HasGameReference<EmberQuestGame> {
  final Vector2 gridPosition;
  final double xOffset;
  final Vector2 velocity = Vector2.zero();

  PowerUp({required this.gridPosition, required this.xOffset})
      : super(size: Vector2.all(52), anchor: Anchor.center);

  @override
  void onLoad() {
    sprite = Sprite(game.images.fromCache('star.png'));
    paint.colorFilter = const ColorFilter.mode(
      Colors.cyanAccent,
      BlendMode.srcATop,
    );
    position = Vector2(
      (gridPosition.x * 64) + xOffset + 32,
      game.size.y - (gridPosition.y * 64) - 32,
    );
    add(CircleHitbox(collisionType: CollisionType.passive));
    add(
      ScaleEffect.by(
        Vector2.all(1.25),
        EffectController(
          duration: 0.4,
          alternate: true,
          infinite: true,
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    velocity.x = game.objectSpeed;
    position += velocity * dt;
    if (position.x < -size.x || game.health <= 0) {
      removeFromParent();
    }
    super.update(dt);
  }
}