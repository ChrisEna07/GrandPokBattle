import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/battle_state_notifier.dart';

class GameMenuWidget extends ConsumerWidget {
  const GameMenuWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(battleProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Background retro grid pattern drawing
          Positioned.fill(
            child: Opacity(
              opacity: 0.04,
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage('https://www.transparenttextures.com/patterns/grid.png'),
                    repeat: ImageRepeat.repeat,
                  ),
                ),
              ),
            ),
          ),
          
          // Menu Content
          Center(
            child: Container(
              width: 380,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: const Color(0xFF151D2A).withOpacity(0.85),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.amber.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Glowing Pokéball Icon & Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.catching_pokemon, color: Colors.pinkAccent.shade200, size: 40),
                      const SizedBox(width: 12),
                      const Text(
                        "GRAND POK",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          shadows: [
                            Shadow(color: Colors.pinkAccent, blurRadius: 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    "BATTLE CARDS",
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 6.0,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 1. Play Campaign button
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(battleProvider.notifier).goToSelection();
                    },
                    icon: const Icon(Icons.play_arrow, size: 24),
                    label: const Text(
                      "CAMPAÑA (1v1 IA)",
                      style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: Colors.amberAccent,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Sound Toggle button
                  OutlinedButton.icon(
                    onPressed: () {
                      ref.read(battleProvider.notifier).toggleSound();
                    },
                    icon: Icon(
                      state.soundEnabled ? Icons.volume_up : Icons.volume_off,
                      color: state.soundEnabled ? Colors.greenAccent : Colors.redAccent,
                      size: 20,
                    ),
                    label: Text(
                      state.soundEnabled ? "SONIDO: ACTIVO" : "SONIDO: INACTIVO",
                      style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5, fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: BorderSide(
                        color: state.soundEnabled ? Colors.greenAccent.withOpacity(0.5) : Colors.redAccent.withOpacity(0.5),
                        width: 1.5,
                      ),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Footer Version/Author
                  const Text(
                    "v1.0.0 • Motor Flame & Riverpod",
                    style: TextStyle(color: Colors.white24, fontSize: 8.5, letterSpacing: 0.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
