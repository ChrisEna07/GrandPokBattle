import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/services/poke_api_service.dart';
import 'game/battle_game.dart';
import 'game/overlays/battle_hud_overlay.dart';
import 'game/overlays/battle_control_panel.dart';
import 'game/overlays/game_menu_widget.dart';
import 'game/overlays/card_selection_widget.dart';
import 'game/overlays/game_over_overlay.dart';
import 'state/battle_state.dart';
import 'state/battle_state_notifier.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set fullscreen orientation
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(
    const ProviderScope(
      child: GrandPokBattleApp(),
    ),
  );
}

class GrandPokBattleApp extends StatelessWidget {
  const GrandPokBattleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grand Pok Battle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
      ),
      home: const GameLoadingScreen(),
    );
  }
}

class GameLoadingScreen extends ConsumerStatefulWidget {
  const GameLoadingScreen({super.key});

  @override
  ConsumerState<GameLoadingScreen> createState() => _GameLoadingScreenState();
}

class _GameLoadingScreenState extends ConsumerState<GameLoadingScreen> {
  final PokeApiService _apiService = PokeApiService();
  bool _isLoading = true;
  String _loadingText = "Iniciando sistemas de batalla...";
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _loadGameData();
  }

  Future<void> _loadGameData() async {
    try {
      setState(() {
        _loadingText = "Invocando 10 Pokémon desde la PokeAPI...";
      });

      // Pre-fetch 10 iconic Gen 1 Pokemon concurrently to make menu transitions instant
      final pokemonList = await Future.wait([
        _apiService.fetchPokemon("3"),   // Venusaur (Grass/Poison)
        _apiService.fetchPokemon("6"),   // Charizard (Fire/Flying)
        _apiService.fetchPokemon("9"),   // Blastoise (Water)
        _apiService.fetchPokemon("25"),  // Pikachu (Electric)
        _apiService.fetchPokemon("39"),  // Jigglypuff (Normal/Fairy)
        _apiService.fetchPokemon("94"),  // Gengar (Ghost/Poison)
        _apiService.fetchPokemon("130"), // Gyarados (Water/Flying)
        _apiService.fetchPokemon("133"), // Eevee (Normal)
        _apiService.fetchPokemon("143"), // Snorlax (Normal)
        _apiService.fetchPokemon("150"), // Mewtwo (Psychic)
      ]);

      setState(() {
        _loadingText = "Configurando barajas...";
      });

      // Populate pool and go to menu screen
      ref.read(battleProvider.notifier).initializePool(pokemonList);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = "Error al conectar con la PokeAPI: ${e.toString()}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Retro animated glowing energy ring spinner
              Stack(
                alignment: Alignment.center,
                children: [
                  const SizedBox(
                    width: 90,
                    height: 90,
                    child: CircularProgressIndicator(
                      color: Colors.amber,
                      strokeWidth: 4,
                    ),
                  ),
                  Icon(
                    Icons.bolt,
                    color: Colors.amber.shade200,
                    size: 44,
                  ),
                ],
              ),
              const SizedBox(height: 30),
              
              // Loading Text
              Text(
                _loadingText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Por favor, espera unos segundos...",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off, color: Colors.redAccent, size: 64),
                const SizedBox(height: 16),
                const Text(
                  "ERROR DE CONEXIÓN",
                  style: TextStyle(color: Colors.redAccent, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2),
                ),
                const SizedBox(height: 10),
                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = "";
                    });
                    _loadGameData();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text("REINTENTAR"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Screens Router Switch based on Riverpod GameScreen State
    final battleState = ref.watch(battleProvider);

    switch (battleState.screen) {
      case GameScreen.menu:
        return const GameMenuWidget();
      case GameScreen.selection:
        return const CardSelectionWidget();
      case GameScreen.battle:
        return Scaffold(
          backgroundColor: const Color(0xFF0F172A),
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    // Top Zone (flex 5): Flame Battle Field
                    Expanded(
                      flex: 5,
                      child: GameWidget<BattleGame>(
                        game: BattleGame(container: ProviderScope.containerOf(context)),
                        overlayBuilderMap: {
                          'hud': (context, game) => const BattleHudOverlay(),
                        },
                        initialActiveOverlays: const ['hud'],
                      ),
                    ),
                    
                    // Bottom Zone (flex 4): Dedicated Control Panel
                    const Expanded(
                      flex: 4,
                      child: BattleControlPanel(),
                    ),
                  ],
                ),
                
                // Full-screen overlay when the game ends
                const GameOverOverlay(),
              ],
            ),
          ),
        );
    }
  }
}
