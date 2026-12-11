import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../ember_quest.dart';

class WarpPortal extends CircleComponent
    with HasGameReference<EmberQuestGame> {
  final Vector2 gridPosition;
  final double xOffset;
  final Vector2 velocity = Vector2.zero();

  WarpPortal({required this.gridPosition, required this.xOffset})
      : super(
          radius: 26,
          anchor: Anchor.center,
          paint: Paint()
            ..color = const Color.fromARGB(210, 160, 32, 240)
            ..style = PaintingStyle.fill,
        );

  @override
  void onLoad() {
    position = Vector2(
      (gridPosition.x * 64) + xOffset + 32,
      game.size.y - (gridPosition.y * 64) - 32,
    );

    add(
      CircleComponent(
        radius: 14,
        position: Vector2.all(26),
        anchor: Anchor.center,
        paint: Paint()..color = const Color.fromARGB(215, 255, 255, 255),
      ),
    );

    add(CircleHitbox(collisionType: CollisionType.passive));

    add(
      ScaleEffect.by(
        Vector2.all(1.18),
        EffectController(
          duration: 0.5,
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