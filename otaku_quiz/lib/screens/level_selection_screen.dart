import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../utils/constants.dart';
import 'game_screen.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Level'),
        backgroundColor: primaryColor,
      ),
      body: Consumer<GameProvider>(
        builder: (context, provider, child) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              childAspectRatio: 1,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 100,
            itemBuilder: (context, index) {
              int level = index + 1;
              bool unlocked = level <= provider.unlockedLevels;
              return GestureDetector(
                onTap: unlocked ? () {
                  provider.startLevel(level);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => GameScreen(level: level)),
                  );
                } : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: unlocked ? neonColor : Colors.grey,
                    borderRadius: BorderRadius.circular(borderRadius),
                    boxShadow: unlocked ? [
                      BoxShadow(
                        color: neonColor.withAlpha((0.5 * 255).toInt()),
                        blurRadius: 10,
                      ),
                    ] : null,
                  ),
                  child: Center(
                    child: Text(
                      '$level',
                      style: TextStyle(
                        color: unlocked ? Colors.black : Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}