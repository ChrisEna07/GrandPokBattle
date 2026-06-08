import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/pokemon.dart';
import '../../data/models/pokemon_type.dart';
import '../../state/battle_state.dart';
import '../../state/battle_state_notifier.dart';

class BattleControlPanel extends ConsumerWidget {
  const BattleControlPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final battleState = ref.watch(battleProvider);

    if (battleState.activePlayerPokemon == null || battleState.activeEnemyPokemon == null) {
      return const SizedBox.shrink();
    }

    final player = battleState.activePlayerPokemon!;
    final isPlayerTurn = battleState.turn == BattleTurn.playerTurn;

    // Filter cards to show in hand (exclude currently active Pokemon)
    final inactiveCards = battleState.playerHand.where((p) => p.id != player.id).toList();

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0F141D), // Dark panel background
        border: Border(
          top: BorderSide(
            color: Color(0xFF1E2837), // Subtle divider line
            width: 2.0,
          ),
        ),
      ),
      child: Column(
        children: [
          // 1. Log Bar: Console message
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            color: const Color(0xFF070B11),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  battleState.combatLog,
                  key: ValueKey(battleState.combatLog),
                  style: TextStyle(
                    color: _getLogColor(battleState.turn),
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),

          // 2. Main content area: Actions (Left) & Cards Hand (Right)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  // Left Side: Moves / Turn State Action Panel
                  Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "ACCIONES DE COMBATE",
                          style: TextStyle(
                            color: Colors.amberAccent,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Center(
                            child: _buildActionZone(context, ref, battleState, player, isPlayerTurn),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Middle Divider
                  Container(
                    width: 1.5,
                    height: double.infinity,
                    color: const Color(0xFF1E2837),
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                  ),

                  // Right Side: Hand Cards Carousel
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inactiveCards.isEmpty 
                              ? "SIN CARTAS PARA INTERCAMBIO" 
                              : "TU MANO (TOCA PARA ENVIAR A BATALLA)",
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: inactiveCards.isEmpty
                              ? const Center(
                                  child: Text(
                                    "No quedan Pokémon en reserva",
                                    style: TextStyle(color: Colors.white24, fontSize: 11),
                                  ),
                                )
                              : ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: inactiveCards.length,
                                  itemBuilder: (context, index) {
                                    final pokemon = inactiveCards[index];
                                    return MiniTiltCardWidget(
                                      key: ValueKey(pokemon.id),
                                      pokemon: pokemon,
                                      onPlay: () {
                                        if (battleState.turn == BattleTurn.playerTurn) {
                                          ref.read(battleProvider.notifier).setActivePlayerPokemon(pokemon);
                                        }
                                      },
                                      enabled: isPlayerTurn,
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionZone(
    BuildContext context,
    WidgetRef ref,
    BattleState state,
    PokemonModel player,
    bool isPlayerTurn,
  ) {
    if (state.turn == BattleTurn.gameOver) {
      return const Text(
        "¡Combate Concluido!",
        style: TextStyle(color: Colors.white38, fontSize: 13, fontWeight: FontWeight.bold),
      );
    }

    if (!isPlayerTurn) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amberAccent),
          ),
          const SizedBox(width: 12),
          Text(
            state.turn == BattleTurn.enemyTurn ? "Oponente atacando..." : "Procesando combate...",
            style: const TextStyle(color: Colors.white54, fontSize: 12, fontStyle: FontStyle.italic),
          ),
        ],
      );
    }

    // Player Turn: Render attack move buttons
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: player.moves.map((move) {
          final moveColor = _getMoveColor(move.type);
          return Container(
            margin: const EdgeInsets.only(right: 10),
            child: InkWell(
              onTap: () {
                ref.read(battleProvider.notifier).executePlayerMove(move);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 120,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2837),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: moveColor.withOpacity(0.5), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: moveColor.withOpacity(0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      move.name.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        overflow: TextOverflow.ellipsis,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: moveColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            move.type.name.toUpperCase(),
                            style: TextStyle(color: moveColor, fontSize: 6.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          "PWR: ${move.power}",
                          style: const TextStyle(color: Colors.white54, fontSize: 7.5, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getLogColor(BattleTurn turn) {
    switch (turn) {
      case BattleTurn.playerTurn:
        return Colors.greenAccent.shade200;
      case BattleTurn.enemyTurn:
        return Colors.redAccent.shade100;
      case BattleTurn.gameOver:
        return Colors.amberAccent;
      default:
        return Colors.white70;
    }
  }

  Color _getMoveColor(PokemonType type) {
    switch (type) {
      case PokemonType.fire: return Colors.orangeAccent;
      case PokemonType.water: return Colors.blueAccent;
      case PokemonType.grass: return Colors.greenAccent;
      case PokemonType.electric: return Colors.amberAccent;
      case PokemonType.psychic: return Colors.purpleAccent;
      default: return Colors.blueGrey.shade300;
    }
  }
}

class MiniTiltCardWidget extends StatefulWidget {
  final PokemonModel pokemon;
  final VoidCallback onPlay;
  final bool enabled;

  const MiniTiltCardWidget({
    super.key,
    required this.pokemon,
    required this.onPlay,
    required this.enabled,
  });

  @override
  State<MiniTiltCardWidget> createState() => _MiniTiltCardWidgetState();
}

class _MiniTiltCardWidgetState extends State<MiniTiltCardWidget> {
  double rotateX = 0.0;
  double rotateY = 0.0;
  bool isHovered = false;

  void _onPointerMove(PointerEvent details, BoxConstraints constraints) {
    if (!widget.enabled) return;
    final cardWidth = constraints.maxWidth;
    final cardHeight = constraints.maxHeight;

    final x = (details.localPosition.dx - (cardWidth / 2)) / (cardWidth / 2);
    final y = (details.localPosition.dy - (cardHeight / 2)) / (cardHeight / 2);

    setState(() {
      rotateX = -y * 0.2;
      rotateY = x * 0.2;
    });
  }

  void _onPointerLeave() {
    setState(() {
      rotateX = 0.0;
      rotateY = 0.0;
      isHovered = false;
    });
  }

  LinearGradient _getTypeGradient(PokemonType type) {
    switch (type) {
      case PokemonType.fire:
        return const LinearGradient(colors: [Color(0xFFFE8C00), Color(0xFFF83600)]);
      case PokemonType.water:
        return const LinearGradient(colors: [Color(0xFF00C6FF), Color(0xFF0072FF)]);
      case PokemonType.grass:
        return const LinearGradient(colors: [Color(0xFF9FFB53), Color(0xFF43E97B)]);
      case PokemonType.electric:
        return const LinearGradient(colors: [Color(0xFFFFE259), Color(0xFFFFA751)]);
      case PokemonType.psychic:
        return const LinearGradient(colors: [Color(0xFFF093FB), Color(0xFFF5576C)]);
      default:
        return const LinearGradient(colors: [Color(0xFF757F9A), Color(0xFFD7DDE8)]);
    }
  }

  Color _getTypeColor(PokemonType type) {
    switch (type) {
      case PokemonType.fire: return Colors.orange;
      case PokemonType.water: return Colors.blue;
      case PokemonType.grass: return Colors.green;
      case PokemonType.electric: return Colors.amber;
      case PokemonType.psychic: return Colors.purple;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainType = widget.pokemon.types.isNotEmpty ? widget.pokemon.types.first : PokemonType.normal;
    final gradient = _getTypeGradient(mainType);
    final cardColor = _getTypeColor(mainType);

    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          onEnter: (_) => setState(() => isHovered = widget.enabled),
          onExit: (_) => _onPointerLeave(),
          child: Listener(
            onPointerMove: (d) => _onPointerMove(d, constraints),
            child: GestureDetector(
              onTap: widget.enabled ? widget.onPlay : null,
              child: Opacity(
                opacity: widget.enabled ? 1.0 : 0.4,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeOut,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.002)
                    ..rotateX(rotateX)
                    ..rotateY(rotateY)
                    ..scale(isHovered ? 1.05 : 1.0),
                  alignment: Alignment.center,
                  margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  width: 90,
                  child: Stack(
                    children: [
                      if (isHovered)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: cardColor.withOpacity(0.4),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      
                      // Card design
                      Container(
                        decoration: BoxDecoration(
                          gradient: gradient,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withOpacity(0.8),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.pokemon.name.toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 7.5,
                                        fontWeight: FontWeight.w900,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "${widget.pokemon.maxHp}H",
                                    style: const TextStyle(color: Colors.white, fontSize: 6.5, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.black12,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: widget.pokemon.frontSpriteUrl.isNotEmpty
                                      ? Image.network(widget.pokemon.frontSpriteUrl, fit: BoxFit.contain)
                                      : const Icon(Icons.help_outline, color: Colors.white30, size: 20),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  mainType.name.toUpperCase(),
                                  style: const TextStyle(color: Colors.white, fontSize: 5.5, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
