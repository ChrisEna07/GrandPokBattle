import 'dart:math';
import '../../data/models/pokemon.dart';
import '../../data/models/move.dart';
import '../../data/models/pokemon_type.dart';

class DamageCalculator {
  /// Calculates final damage based on attacker stats, move power, defender stats, and type multipliers.
  static int calculateDamage({
    required PokemonModel attacker,
    required MoveModel move,
    required PokemonModel defender,
  }) {
    // 1. Calculate type effectiveness multiplier
    double typeMultiplier = 1.0;
    for (var defenderType in defender.types) {
      typeMultiplier *= TypeEffectiveness.getMultiplier(move.type, defenderType);
    }

    // 2. Base damage calculation (using standard Pokemon formula structure scaled for the game)
    // Level is assumed to be 50 for all cards.
    const int level = 50;
    final double baseCalculated = 
        (((2 * level / 5 + 2) * move.power * (attacker.attack / max(1, defender.defense))) / 50) + 2;

    // 3. Add random variance (0.85 to 1.00)
    final double variance = 0.85 + (Random().nextDouble() * 0.15);

    // 4. Calculate final damage
    final int finalDamage = (baseCalculated * typeMultiplier * variance).round();

    // Damage must be at least 1
    return max(1, finalDamage);
  }

  /// Evaluates type match effectiveness label (e.g., "¡Súper efectivo!", "Poco efectivo...", "Sin efecto")
  static String getEffectivenessLabel(MoveModel move, PokemonModel defender) {
    double typeMultiplier = 1.0;
    for (var defenderType in defender.types) {
      typeMultiplier *= TypeEffectiveness.getMultiplier(move.type, defenderType);
    }

    if (typeMultiplier > 1.0) {
      return "¡Súper efectivo!";
    } else if (typeMultiplier == 0.0) {
      return "No afecta a ${defender.name}...";
    } else if (typeMultiplier < 1.0) {
      return "Es poco efectivo...";
    }
    return "";
  }
}
