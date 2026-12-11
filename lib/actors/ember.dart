import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ember_quest.dart';
import '../objects/ground_block.dart';
import '../objects/platform_block.dart';
import '../objects/powerup.dart';
import '../objects/star.dart';
import '../objects/warp_portal.dart';
import 'water_enemy.dart';

class EmberPlayer extends SpriteAnimationComponent
    with KeyboardHandler, CollisionCallbacks, HasGameReference<EmberQuestGame> {
  EmberPlayer({required super.position})
      : super(size: Vector2.all(64), anchor: Anchor.center);

  final Vector2 velocity = Vector2.zero();
  final Vector2 fromAbove = Vector2(0, -1);

  final double gravity = 900;
  final double jumpSpeed = 700;
  final double moveSpeed = 200;
  final double terminalVelocity = 350;

  int horizontalDirection = 0;
  bool hasJumped = false;
  bool isOnGround = false;
  bool hitByEnemy = false;

  // Power-Up State
  bool isPoweredUp = false;
  double powerUpTimer = 0.0;
  double flickerTimer = 0.0;
  final ColorFilter _powerUpFilter = const ColorFilter.mode(
    Color.fromARGB(180, 255, 215, 0),
    BlendMode.srcATop,
  );

  @override
  void onLoad() {
    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache('ember.png'),
      SpriteAnimationData.sequenced(
        amount: 4,
        textureSize: Vector2.all(16),
        stepTime: 0.12,
      ),
    );
    add(CircleHitbox());
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    horizontalDirection = 0;
    horizontalDirection += (keysPressed.contains(LogicalKeyboardKey.keyA) ||
            keysPressed.contains(LogicalKeyboardKey.arrowLeft))
        ? -1
        : 0;
    horizontalDirection += (keysPressed.contains(LogicalKeyboardKey.keyD) ||
            keysPressed.contains(LogicalKeyboardKey.arrowRight))
        ? 1
        : 0;

    hasJumped = keysPressed.contains(LogicalKeyboardKey.space) ||
        keysPressed.contains(LogicalKeyboardKey.keyW) ||
        keysPressed.contains(LogicalKeyboardKey.arrowUp);

    return true;
  }

  void activatePowerUp() {
    isPoweredUp = true;
    powerUpTimer = 15.0;
    flickerTimer = 0.0;
    paint.colorFilter = _powerUpFilter;
  }

  @override
  void update(double dt) {
    if (isPoweredUp) {
      powerUpTimer -= dt;
      if (powerUpTimer <= 0) {
        isPoweredUp = false;
        paint.colorFilter = null;
      } else if (powerUpTimer <= 3.0) {
        flickerTimer += dt;
        if (flickerTimer >= 0.12) {
          flickerTimer = 0.0;
          paint.colorFilter =
              (paint.colorFilter == null) ? _powerUpFilter : null;
        }
      }
    }

    velocity.x = horizontalDirection * moveSpeed;
    game.objectSpeed = 0;

    if (position.x - 36 <= 0 && horizontalDirection < 0) {
      velocity.x = 0;
    }
    if (position.x + 64 >= game.size.x / 2 && horizontalDirection > 0) {
      velocity.x = 0;
      game.objectSpeed = -moveSpeed;
    }

    velocity.y += gravity * dt;
    if (hasJumped) {
      if (isOnGround) {
        velocity.y = -jumpSpeed;
        isOnGround = false;
      }
      hasJumped = false;
    }
    velocity.y = velocity.y.clamp(-jumpSpeed, terminalVelocity);

    position += velocity * dt;

    if (horizontalDirection < 0 && scale.x > 0) {
      flipHorizontally();
    } else if (horizontalDirection > 0 && scale.x < 0) {
      flipHorizontally();
    }

    if (position.y > game.size.y + size.y) {
      game.health = 0;
    }

    if (game.health <= 0) {
      removeFromParent();
    }

    super.update(dt);
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    if (other is GroundBlock || other is PlatformBlock) {
      if (intersectionPoints.length == 2) {
        final mid = (intersectionPoints.elementAt(0) +
                intersectionPoints.elementAt(1)) /
            2;
        final collisionNormal = absoluteCenter - mid;
        final separationDistance = (size.x / 2) - collisionNormal.length;
        collisionNormal.normalize();

        if (fromAbove.dot(collisionNormal) > 0.9) {
          isOnGround = true;
        }
        position += collisionNormal.scaled(separationDistance);
      }
    }

    if (other is Star) {
      other.removeFromParent();
      game.starsCollected++;
    }

    if (other is PowerUp) {
      other.removeFromParent();
      activatePowerUp();
    }

    if (other is WarpPortal) {
      other.removeFromParent();
      game.warpToNextWorld();
    }

    if (other is WaterEnemy) {
      if (isPoweredUp) {
        other.removeFromParent();
        game.starsCollected += 5;
      } else {
        hit();
      }
    }

    super.onCollision(intersectionPoints, other);
  }

  void hit() {
    if (!hitByEnemy) {
      game.health--;
      hitByEnemy = true;
      add(
        OpacityEffect.fadeOut(
          EffectController(
            alternate: true,
            duration: 0.1,
            repeatCount: 5,
          ),
        )..onComplete = () {
            hitByEnemy = false;
          },
      );
    }
  }
}