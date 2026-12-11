import 'package:flutter/material.dart';
import '../ember_quest.dart';

class MainMenu extends StatelessWidget {
  final EmberQuestGame game;
  const MainMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          height: 270,
          width: 320,
          decoration: const BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Ember Quest',
                style: TextStyle(color: Colors.white, fontSize: 28),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => game.overlays.remove('MainMenu'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                child: const Text(
                  'Play',
                  style: TextStyle(fontSize: 24, color: Colors.black),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'WASD or Arrow Keys to move, Space to jump.\n'
                'Cyan Star = 15s Invincibility\n'
                'Purple Portal = Warp Worlds',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}