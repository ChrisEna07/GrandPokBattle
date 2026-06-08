import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/move.dart';
import '../models/pokemon.dart';
import '../models/pokemon_type.dart';

class PokeApiService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';

  /// Fetches a Pokemon by ID or name, resolves details of up to 4 moves, and returns a PokemonModel.
  Future<PokemonModel> fetchPokemon(String idOrName) async {
    final response = await http.get(Uri.parse('$_baseUrl/pokemon/${idOrName.toLowerCase()}'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load pokemon: $idOrName');
    }

    final pokemonJson = jsonDecode(response.body) as Map<String, dynamic>;

    // Fetch details for the first 4 moves that have details in the pokemon JSON
    final movesList = pokemonJson['moves'] as List;
    final movesToFetch = movesList.take(4).toList();

    final List<MoveModel> parsedMoves = [];

    // Fetch move details concurrently
    final moveFutures = movesToFetch.map((m) async {
      final moveUrl = m['move']['url'] as String;
      try {
        final moveResponse = await http.get(Uri.parse(moveUrl));
        if (moveResponse.statusCode == 200) {
          final moveJson = jsonDecode(moveResponse.body) as Map<String, dynamic>;
          // Only add damage-dealing moves, or default to some power if power is null
          if (moveJson['power'] != null || moveJson['damage_class']?['name'] == 'physical' || moveJson['damage_class']?['name'] == 'special') {
            return MoveModel.fromJson(moveJson);
          }
        }
      } catch (e) {
        // Fallback for failed move fetch
      }
      // Return a basic fallback move
      return MoveModel(
        name: m['move']['name'] as String,
        type: _fallbackType(pokemonJson),
        power: 50,
        accuracy: 100,
      );
    });

    final fetchedMoves = await Future.wait(moveFutures);
    parsedMoves.addAll(fetchedMoves);

    // If no moves were successfully fetched, add a basic Tackle move
    if (parsedMoves.isEmpty) {
      parsedMoves.add(MoveModel(
        name: 'tackle',
        type: _fallbackType(pokemonJson),
        power: 40,
        accuracy: 100,
      ));
    }

    return PokemonModel.fromJson(pokemonJson, parsedMoves);
  }

  /// Helper to get a fallback type based on the first type of the pokemon
  PokemonType _fallbackType(Map<String, dynamic> pokemonJson) {
    try {
      final typesList = pokemonJson['types'] as List;
      if (typesList.isNotEmpty) {
        final typeName = typesList[0]['type']['name'] as String;
        return PokemonType.values.firstWhere(
          (e) => e.name == typeName,
          orElse: () => PokemonType.normal,
        );
      }
    } catch (_) {}
    return PokemonType.normal;
  }
}
