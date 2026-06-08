import 'move.dart';
import 'pokemon_type.dart';

class PokemonModel {
  final int id;
  final String name;
  final List<PokemonType> types;
  final int maxHp;
  final int currentHp;
  final int attack;
  final int defense;
  final String frontSpriteUrl;
  final String backSpriteUrl;
  final List<MoveModel> moves;

  PokemonModel({
    required this.id,
    required this.name,
    required this.types,
    required this.maxHp,
    required this.currentHp,
    required this.attack,
    required this.defense,
    required this.frontSpriteUrl,
    required this.backSpriteUrl,
    required this.moves,
  });

  PokemonModel copyWith({
    int? id,
    String? name,
    List<PokemonType>? types,
    int? maxHp,
    int? currentHp,
    int? attack,
    int? defense,
    String? frontSpriteUrl,
    String? backSpriteUrl,
    List<MoveModel>? moves,
  }) {
    return PokemonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      types: types ?? this.types,
      maxHp: maxHp ?? this.maxHp,
      currentHp: currentHp ?? this.currentHp,
      attack: attack ?? this.attack,
      defense: defense ?? this.defense,
      frontSpriteUrl: frontSpriteUrl ?? this.frontSpriteUrl,
      backSpriteUrl: backSpriteUrl ?? this.backSpriteUrl,
      moves: moves ?? this.moves,
    );
  }

  factory PokemonModel.fromJson(
    Map<String, dynamic> pokemonJson,
    List<MoveModel> parsedMoves,
  ) {
    final id = pokemonJson['id'] as int;
    final name = pokemonJson['name'] as String;

    // Parse types
    final typesList = pokemonJson['types'] as List;
    final types = typesList.map((t) {
      final typeName = t['type']['name'] as String;
      return PokemonType.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => PokemonType.normal,
      );
    }).toList();

    // Parse stats
    final stats = pokemonJson['stats'] as List;
    int getStat(String name) {
      final statObj = stats.firstWhere(
        (s) => s['stat']['name'] == name,
        orElse: () => {'base_stat': 50},
      );
      return statObj['base_stat'] as int;
    }

    final rawHp = getStat('hp');
    // Scale HP slightly to be more battle-friendly (e.g. scale by 2.5 + 50)
    final maxHp = (rawHp * 2) + 110;

    final attack = getStat('attack');
    final defense = getStat('defense');

    // Sprites: prioritize animated GIF or fallback to official-artwork or front_default
    final sprites = pokemonJson['sprites'] as Map<String, dynamic>;
    
    // Official artwork is beautiful for cards
    final otherSprites = sprites['other'] as Map<String, dynamic>?;
    final officialArtwork = otherSprites?['official-artwork'] as Map<String, dynamic>?;
    final frontSpriteUrl = officialArtwork?['front_default'] as String? ?? 
                          sprites['front_default'] as String? ?? '';
    
    // For back sprite animation, fallback to back_default
    final backSpriteUrl = sprites['back_default'] as String? ?? 
                         frontSpriteUrl;

    return PokemonModel(
      id: id,
      name: name,
      types: types,
      maxHp: maxHp,
      currentHp: maxHp,
      attack: attack,
      defense: defense,
      frontSpriteUrl: frontSpriteUrl,
      backSpriteUrl: backSpriteUrl,
      moves: parsedMoves,
    );
  }
}
