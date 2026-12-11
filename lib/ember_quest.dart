import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'actors/ember.dart';
import 'actors/water_enemy.dart';
import 'managers/segment_manager.dart';
import 'objects/ground_block.dart';
import 'objects/platform_block.dart';
import 'objects/powerup.dart';
import 'objects/star.dart';
import 'objects/warp_portal.dart';
import 'overlays/hud.dart';

class EmberQuestGame extends FlameGame
    with HasCollisionDetection, HasKeyboardHandlerComponents {
  late EmberPlayer _ember;
  late double lastBlockXPosition = 0.0;
  late UniqueKey lastBlockKey;

  double objectSpeed = 0.0;
  int starsCollected = 0;
  int health = 3;
  int currentWorld = 1; // 1 = Overworld, 2 = Twilight World

  @override
  Color backgroundColor() => currentWorld == 1
      ? const Color.fromARGB(255, 173, 223, 247)
      : const Color.fromARGB(255, 38, 22, 68);

  @override
  Future<void> onLoad() async {
    await images.loadAll([
      'block.png',
      'ember.png',
      'ground.png',
      'heart_half.png',
      'heart.png',
      'star.png',
      'water_enemy.png',
    ]);

    camera.viewfinder.anchor = Anchor.topLeft;
    initializeGame(true);
  }

  void initializeGame(bool loadHud) {
    lastBlockXPosition = 0.0;
    final segmentsToLoad = (size.x / 640).ceil().clamp(0, segments.length - 1);

    for (var i = 0; i <= segmentsToLoad; i++) {
      loadGameSegments(i, (640 * i).toDouble());
    }

    _ember = EmberPlayer(position: Vector2(128, canvasSize.y - 128));
    world.add(_ember);

    if (loadHud) {
      camera.viewport.add(Hud());
    }
  }

  void loadGameSegments(int segmentIndex, double xPositionOffset) {
    for (final block in segments[segmentIndex]) {
      final component = switch (block.blockType) {
        const (GroundBlock) => GroundBlock(
            gridPosition: block.gridPosition,
            xOffset: xPositionOffset,
          ),
        const (PlatformBlock) => PlatformBlock(
            gridPosition: block.gridPosition,
            xOffset: xPositionOffset,
          ),
        const (Star) => Star(
            gridPosition: block.gridPosition,
            xOffset: xPositionOffset,
          ),
        const (WaterEnemy) => WaterEnemy(
            gridPosition: block.gridPosition,
            xOffset: xPositionOffset,
          ),
        const (PowerUp) => PowerUp(
            gridPosition: block.gridPosition,
            xOffset: xPositionOffset,
          ),
        const (WarpPortal) => WarpPortal(
            gridPosition: block.gridPosition,
            xOffset: xPositionOffset,
          ),
        _ => null,
      };

      if (component != null) {
        world.add(component);
      }
    }
  }

  void warpToNextWorld() {
    currentWorld = (currentWorld == 1) ? 2 : 1;
    objectSpeed = 0.0;
    world.removeAll(world.children.toList());
    initializeGame(false);
  }

  void reset() {
    starsCollected = 0;
    health = 3;
    currentWorld = 1;
    objectSpeed = 0.0;
    world.removeAll(world.children.toList());
    initializeGame(false);
  }

  @override
  void update(double dt) {
    if (health <= 0 && !overlays.isActive('GameOver')) {
      overlays.add('GameOver');
    }
    super.update(dt);
  }
}