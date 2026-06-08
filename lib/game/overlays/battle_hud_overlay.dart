import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/pokemon.dart';
import '../../state/battle_state_notifier.dart';

class BattleHudOverlay extends ConsumerWidget {
  const BattleHudOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final battleState = ref.watch(battleProvider);

    if (battleState.activePlayerPokemon == null || battleState.activeEnemyPokemon == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.amber),
      );
    }

    final player = battleState.activePlayerPokemon!;
    final enemy = battleState.activeEnemyPokemon!;

    return Stack(
      children: [
        // 1. Top-Right: Enemy Pokemon Stats Card
        Positioned(
          top: 15,
          right: 20,
          child: _buildStatsCard(enemy, isEnemy: true),
        ),

        // 2. Bottom-Left: Player Active Pokemon Stats Card
        Positioned(
          bottom: 15,
          left: 20,
          child: _buildStatsCard(player, isEnemy: false),
        ),
      ],
    );
  }

  Widget _buildStatsCard(PokemonModel pokemon, {required bool isEnemy}) {
    final hpRatio = pokemon.currentHp / pokemon.maxHp;

    return Container(
      width: 200,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF151D2A).withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEnemy ? Colors.redAccent.withOpacity(0.3) : Colors.greenAccent.withOpacity(0.3),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  pokemon.name.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                isEnemy ? "Oponente" : "Nivel 50",
                style: TextStyle(
                  color: isEnemy ? Colors.redAccent : Colors.greenAccent,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          
          // HP Bar with smooth TweenAnimationBuilder
          Row(
            children: [
              const Text(
                "HP",
                style: TextStyle(color: Colors.amber, fontSize: 8, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: Stack(
                    children: [
                      Container(height: 6, color: Colors.white12),
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutQuad,
                        tween: Tween<double>(begin: hpRatio, end: hpRatio),
                        builder: (context, value, child) {
                          // Determine health color category dynamically
                          final color = value > 0.5
                              ? const Color(0xFF10B981) // Emerald Green
                              : value > 0.2
                                  ? Colors.amber // Yellow Warning
                                  : const Color(0xFFF43F5E); // Rose Red Critical

                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: value.clamp(0.0, 1.0),
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: color,
                                gradient: LinearGradient(
                                  colors: [color.withOpacity(0.8), color],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              "${pokemon.currentHp}/${pokemon.maxHp}",
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
