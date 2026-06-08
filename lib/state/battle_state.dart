import '../data/models/pokemon.dart';

enum GameScreen {
  menu,
  selection,
  battle,
}

enum BattleTurn {
  playerTurn,
  enemyTurn,
  processing, // Used during damage rendering and visual transitions
  gameOver,
}

class BattleState {
  final GameScreen screen;
  final bool soundEnabled;
  final List<int> selectedSelectionIds;
  final List<PokemonModel> pokemonPool; // Holds all loaded Pokemon cards
  final PokemonModel? activePlayerPokemon;
  final PokemonModel? activeEnemyPokemon;
  final List<PokemonModel> playerHand;
  final BattleTurn turn;
  final String combatLog;
  final String? winner;

  BattleState({
    required this.screen,
    required this.soundEnabled,
    required this.selectedSelectionIds,
    required this.pokemonPool,
    this.activePlayerPokemon,
    this.activeEnemyPokemon,
    required this.playerHand,
    required this.turn,
    required this.combatLog,
    this.winner,
  });

  BattleState copyWith({
    GameScreen? screen,
    bool? soundEnabled,
    List<int>? selectedSelectionIds,
    List<PokemonModel>? pokemonPool,
    PokemonModel? activePlayerPokemon,
    PokemonModel? activeEnemyPokemon,
    List<PokemonModel>? playerHand,
    BattleTurn? turn,
    String? combatLog,
    String? winner,
  }) {
    return BattleState(
      screen: screen ?? this.screen,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      selectedSelectionIds: selectedSelectionIds ?? this.selectedSelectionIds,
      pokemonPool: pokemonPool ?? this.pokemonPool,
      activePlayerPokemon: activePlayerPokemon ?? this.activePlayerPokemon,
      activeEnemyPokemon: activeEnemyPokemon ?? this.activeEnemyPokemon,
      playerHand: playerHand ?? this.playerHand,
      turn: turn ?? this.turn,
      combatLog: combatLog ?? this.combatLog,
      winner: winner ?? this.winner,
    );
  }
}
