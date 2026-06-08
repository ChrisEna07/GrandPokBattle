import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/pokemon.dart';
import '../../data/models/pokemon_type.dart';
import '../../state/battle_state_notifier.dart';

class CardSelectionWidget extends ConsumerWidget {
  const CardSelectionWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(battleProvider);
    final pool = state.pokemonPool;
    final selectedIds = state.selectedSelectionIds;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF151D2A),
        elevation: 0,
        title: const Text(
          "SELECCIONA 3 POKÉMON PARA TU EQUIPO",
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              ref.read(battleProvider.notifier).exitToMenu();
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          // 1. Grid of loaded Pokémon
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5, // 5 columns in landscape fits 10 cards in 2 rows
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.70, // Proportions for standard cards
                ),
                itemCount: pool.length,
                itemBuilder: (context, index) {
                  final pokemon = pool[index];
                  final isSelected = selectedIds.contains(pokemon.id);
                  return SelectionCard(
                    pokemon: pokemon,
                    isSelected: isSelected,
                    onTap: () {
                      ref.read(battleProvider.notifier).toggleSelectPokemonInPool(pokemon.id);
                    },
                  );
                },
              ),
            ),
          ),

          // 2. Bottom status bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF151D2A),
              border: Border(
                top: BorderSide(color: Color(0xFF1E2837), width: 1.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.style, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      "SELECCIONADOS: ${selectedIds.length} / 3",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: selectedIds.length == 3
                      ? () {
                          ref.read(battleProvider.notifier).startBattleFromSelection();
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.white12,
                    disabledForegroundColor: Colors.white24,
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "EMPEZAR BATALLA",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SelectionCard extends StatelessWidget {
  final PokemonModel pokemon;
  final bool isSelected;
  final VoidCallback onTap;

  const SelectionCard({
    super.key,
    required this.pokemon,
    required this.isSelected,
    required this.onTap,
  });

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
    final mainType = pokemon.types.isNotEmpty ? pokemon.types.first : PokemonType.normal;
    final gradient = _getTypeGradient(mainType);
    final cardColor = _getTypeColor(mainType);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.amber : const Color(0xFFFFD700).withOpacity(0.3),
            width: isSelected ? 3.0 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected ? cardColor.withOpacity(0.6) : Colors.black26,
              blurRadius: isSelected ? 12 : 4,
              spreadRadius: isSelected ? 2 : 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            children: [
              // Foil metallic stripes pattern
              Positioned.fill(
                child: Opacity(
                  opacity: 0.05,
                  child: Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage('https://www.transparenttextures.com/patterns/cubes.png'),
                        repeat: ImageRepeat.repeat,
                      ),
                    ),
                  ),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    // Top stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            pokemon.name.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              shadows: [Shadow(color: Colors.black54, blurRadius: 2)],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          "${pokemon.maxHp} HP",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(color: Colors.black54, blurRadius: 2)],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    
                    // Sprite box
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: pokemon.frontSpriteUrl.isNotEmpty
                            ? Image.network(pokemon.frontSpriteUrl, fit: BoxFit.contain)
                            : const Icon(Icons.help_outline, color: Colors.white30),
                      ),
                    ),
                    const SizedBox(height: 6),
                    
                    // Type tag
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        mainType.name.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 6, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Stats values
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatText("ATK", pokemon.attack),
                        _buildStatText("DEF", pokemon.defense),
                      ],
                    ),
                  ],
                ),
              ),

              // Selected checkmark indicator
              if (isSelected)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.black, size: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatText(String label, int val) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 6.5, fontWeight: FontWeight.bold),
        ),
        Text(
          val.toString(),
          style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}
