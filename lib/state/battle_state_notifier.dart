import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/audio_manager.dart';
import '../data/models/pokemon.dart';
import '../data/models/move.dart';
import '../data/models/pokemon_type.dart';
import '../domain/battle_logic/damage_calculator.dart';
import 'battle_state.dart';

class BattleNotifier extends Notifier<BattleState> {
  @override
  BattleState build() {
    return BattleState(
      screen: GameScreen.menu,
      soundEnabled: true,
      selectedSelectionIds: [],
      pokemonPool: [],
      playerHand: [],
      turn: BattleTurn.playerTurn,
      combatLog: "Cargando batalla...",
    );
  }

  void initializePool(List<PokemonModel> pool) {
    state = state.copyWith(
      pokemonPool: pool,
      screen: GameScreen.menu,
      selectedSelectionIds: [],
    );
  }

  void goToSelection() {
    AudioManager.playSfx('click.mp3');
    state = state.copyWith(
      screen: GameScreen.selection,
      selectedSelectionIds: [],
    );
  }

  void toggleSound() {
    final newSound = !state.soundEnabled;
    state = state.copyWith(soundEnabled: newSound);
    AudioManager.updateSettings(sfx: newSound, bgm: newSound);
    AudioManager.playSfx('click.mp3');
  }

  void toggleSelectPokemonInPool(int id) {
    AudioManager.playSfx('click.mp3');
    final currentList = List<int>.from(state.selectedSelectionIds);
    if (currentList.contains(id)) {
      currentList.remove(id);
    } else {
      if (currentList.length < 3) {
        currentList.add(id);
      }
    }
    state = state.copyWith(selectedSelectionIds: currentList);
  }

  void startBattleFromSelection() {
    final selectedDeck = state.pokemonPool.where((p) => state.selectedSelectionIds.contains(p.id)).toList();
    if (selectedDeck.length < 3) return;

    AudioManager.playSfx('click.mp3');
    AudioManager.playBgm();

    // Select a random Pokemon from the pool that isn't selected by the player
    final availableEnemyPool = state.pokemonPool.where((p) => !state.selectedSelectionIds.contains(p.id)).toList();
    
    final PokemonModel enemyActive;
    if (availableEnemyPool.isNotEmpty) {
      enemyActive = availableEnemyPool[Random().nextInt(availableEnemyPool.length)].copyWith();
    } else {
      enemyActive = state.pokemonPool[Random().nextInt(state.pokemonPool.length)].copyWith();
    }

    // Set starting active player pokemon as the first card selected
    final playerActive = selectedDeck.first;

    // Reset health for all pokemon in deck
    final resetDeck = selectedDeck.map((p) => p.copyWith(currentHp: p.maxHp)).toList();
    final resetEnemy = enemyActive.copyWith(currentHp: enemyActive.maxHp);

    state = BattleState(
      screen: GameScreen.battle,
      soundEnabled: state.soundEnabled,
      selectedSelectionIds: state.selectedSelectionIds,
      pokemonPool: state.pokemonPool,
      activePlayerPokemon: playerActive,
      activeEnemyPokemon: resetEnemy,
      playerHand: resetDeck,
      turn: BattleTurn.playerTurn,
      combatLog: "¡La batalla ha comenzado! Envías a ${playerActive.name.toUpperCase()} contra ${resetEnemy.name.toUpperCase()} salvaje.",
    );
  }

  void setActivePlayerPokemon(PokemonModel pokemon) {
    AudioManager.playSfx('click.mp3');
    state = state.copyWith(
      activePlayerPokemon: pokemon,
      combatLog: "¡Enviaste a ${pokemon.name.toUpperCase()} al campo de batalla!",
    );
  }

  void executePlayerMove(MoveModel move) async {
    if (state.turn != BattleTurn.playerTurn ||
        state.activeEnemyPokemon == null ||
        state.activePlayerPokemon == null) {
      return;
    }

    state = state.copyWith(turn: BattleTurn.processing);

    final attacker = state.activePlayerPokemon!;
    final defender = state.activeEnemyPokemon!;

    final damage = DamageCalculator.calculateDamage(
      attacker: attacker,
      move: move,
      defender: defender,
    );

    // Audio SFX trigger based on effectiveness
    double multiplier = 1.0;
    for (var defType in defender.types) {
      multiplier *= TypeEffectiveness.getMultiplier(move.type, defType);
    }
    if (multiplier > 1.0) {
      AudioManager.playSfx('super_effective.mp3');
    } else {
      AudioManager.playSfx('hit.mp3');
    }

    final effectivenessLabel = DamageCalculator.getEffectivenessLabel(move, defender);
    final logText = "${attacker.name.toUpperCase()} usó ${move.name.toUpperCase()} infligiendo $damage de daño! $effectivenessLabel";

    final newEnemyHp = max(0, defender.currentHp - damage);
    final updatedEnemy = defender.copyWith(currentHp: newEnemyHp);

    state = state.copyWith(
      activeEnemyPokemon: updatedEnemy,
      combatLog: logText,
    );

    if (newEnemyHp <= 0) {
      await Future.delayed(const Duration(milliseconds: 1500));
      AudioManager.stopBgm();
      AudioManager.playSfx('victory.mp3');
      state = state.copyWith(
        turn: BattleTurn.gameOver,
        winner: "Player",
        combatLog: "¡${defender.name.toUpperCase()} se ha debilitado! ¡Has ganado la batalla!",
      );
      return;
    }

    await Future.delayed(const Duration(milliseconds: 1500));
    _executeEnemyTurn();
  }

  void _executeEnemyTurn() async {
    if (state.activeEnemyPokemon == null ||
        state.activePlayerPokemon == null ||
        state.turn == BattleTurn.gameOver) {
      return;
    }

    state = state.copyWith(
      turn: BattleTurn.enemyTurn,
      combatLog: "Turno del oponente salvaje...",
    );

    await Future.delayed(const Duration(milliseconds: 1000));

    final attacker = state.activeEnemyPokemon!;
    final defender = state.activePlayerPokemon!;

    // Select a random move from the enemy's options
    final randomMove = attacker.moves[Random().nextInt(attacker.moves.length)];

    // Temporarily set processing to block interactions while executing action
    state = state.copyWith(turn: BattleTurn.processing);

    final damage = DamageCalculator.calculateDamage(
      attacker: attacker,
      move: randomMove,
      defender: defender,
    );

    // Audio SFX trigger based on effectiveness
    double multiplier = 1.0;
    for (var defType in defender.types) {
      multiplier *= TypeEffectiveness.getMultiplier(randomMove.type, defType);
    }
    if (multiplier > 1.0) {
      AudioManager.playSfx('super_effective.mp3');
    } else {
      AudioManager.playSfx('hit.mp3');
    }

    final effectivenessLabel = DamageCalculator.getEffectivenessLabel(randomMove, defender);
    final logText = "¡${attacker.name.toUpperCase()} salvaje usó ${randomMove.name.toUpperCase()} haciendo $damage de daño! $effectivenessLabel";

    final newPlayerHp = max(0, defender.currentHp - damage);
    final updatedPlayer = defender.copyWith(currentHp: newPlayerHp);

    state = state.copyWith(
      activePlayerPokemon: updatedPlayer,
      combatLog: logText,
    );

    if (newPlayerHp <= 0) {
      await Future.delayed(const Duration(milliseconds: 1500));
      AudioManager.stopBgm();
      AudioManager.playSfx('defeat.mp3');
      state = state.copyWith(
        turn: BattleTurn.gameOver,
        winner: "Enemy",
        combatLog: "¡Tu ${defender.name.toUpperCase()} se ha debilitado! Fin de la partida...",
      );
      return;
    }

    await Future.delayed(const Duration(milliseconds: 1500));
    
    // Check if game was reset or ended in background during delay
    if (state.turn != BattleTurn.gameOver) {
      state = state.copyWith(
        turn: BattleTurn.playerTurn,
        combatLog: "Tu turno. ¡Selecciona una carta para atacar!",
      );
    }
  }

  void resetBattle(PokemonModel player, PokemonModel enemy, List<PokemonModel> hand) {
    AudioManager.playSfx('click.mp3');
    AudioManager.playBgm();
    startBattleFromSelection();
  }

  void exitToMenu() {
    AudioManager.stopBgm();
    AudioManager.playSfx('click.mp3');
    state = state.copyWith(
      screen: GameScreen.menu,
      selectedSelectionIds: [],
    );
  }
}

final battleProvider = NotifierProvider<BattleNotifier, BattleState>(() {
  return BattleNotifier();
});
