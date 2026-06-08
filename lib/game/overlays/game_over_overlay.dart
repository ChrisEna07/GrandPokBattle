import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/battle_state.dart';
import '../../state/battle_state_notifier.dart';

class GameOverOverlay extends ConsumerWidget {
  const GameOverOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final battleState = ref.watch(battleProvider);

    if (battleState.turn != BattleTurn.gameOver) {
      return const SizedBox.shrink();
    }

    final isVictory = battleState.winner == "Player";

    return Container(
      color: Colors.black.withOpacity(0.75),
      child: Center(
        child: Container(
          width: 320,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2837).withOpacity(0.9),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isVictory ? Colors.amberAccent.withOpacity(0.5) : Colors.redAccent.withOpacity(0.5),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isVictory ? Colors.amberAccent.withOpacity(0.2) : Colors.redAccent.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Glowing icon
              Icon(
                isVictory ? Icons.emoji_events : Icons.sentiment_very_dissatisfied,
                color: isVictory ? Colors.amber : Colors.redAccent,
                size: 80,
              ),
              const SizedBox(height: 16),
              
              // Result Title
              Text(
                isVictory ? "¡VICTORIA!" : "¡DERROTA!",
                style: TextStyle(
                  color: isVictory ? Colors.amber : Colors.redAccent,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 12),

              // Description text
              Text(
                isVictory
                    ? "Has derrotado al oponente con una estrategia brillante. ¡Eres todo un maestro de cartas!"
                    : "Tu Pokémon se ha debilitado y no te quedan movimientos. ¡Sigue entrenando!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.87),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              // Action button to play again
              ElevatedButton(
                onPressed: () {
                  // We can trigger a reload or re-battle using the state notifier
                  // In main.dart, the app starts a loading state, we will listen to that or just re-initialize
                  // For a quick reset, we can re-dispatch the initial state
                  final player = battleState.activePlayerPokemon;
                  final enemy = battleState.activeEnemyPokemon;
                  if (player != null && enemy != null) {
                    final resetPlayer = player.copyWith(currentHp: player.maxHp);
                    final resetEnemy = enemy.copyWith(currentHp: enemy.maxHp);
                    final resetHand = battleState.playerHand.map((p) => p.copyWith(currentHp: p.maxHp)).toList();
                    ref.read(battleProvider.notifier).resetBattle(resetPlayer, resetEnemy, resetHand);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isVictory ? Colors.amber : Colors.redAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 5,
                  shadowColor: isVictory ? Colors.amberAccent : Colors.redAccent,
                ),
                child: const Text(
                  "VOLVER A JUGAR",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
