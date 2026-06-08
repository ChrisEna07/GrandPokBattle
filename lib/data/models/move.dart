import 'pokemon_type.dart';

class MoveModel {
  final String name;
  final PokemonType type;
  final int power;
  final int accuracy;

  MoveModel({
    required this.name,
    required this.type,
    required this.power,
    required this.accuracy,
  });

  factory MoveModel.fromJson(Map<String, dynamic> json) {
    // Map API type name to enum
    final typeName = json['type']['name'] as String;
    final type = PokemonType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => PokemonType.normal,
    );

    return MoveModel(
      name: (json['name'] as String).replaceAll('-', ' '),
      type: type,
      power: json['power'] as int? ?? 40, // Default base power
      accuracy: json['accuracy'] as int? ?? 100,
    );
  }
}
