import 'dart:ui' as ui;
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'components/pokemon_component.dart';
import '../state/battle_state.dart';
import '../state/battle_state_notifier.dart';

class BattleGame extends FlameGame {
  final ProviderContainer container;
  PokemonComponent? playerPokemon;
  PokemonComponent? enemyPokemon;
  late final PositionComponent battleArena;
  ProviderSubscription? _subscription;

  BattleGame({required this.container});

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Create a container for the arena components
    battleArena = PositionComponent(size: size);
    add(battleArena);

    // Initial state read
    final currentState = container.read(battleProvider);
    _updateActivePokemon(null, currentState);

    // Set up Riverpod state listener using the ProviderContainer directly
    _subscription = container.listen<BattleState>(battleProvider, (previous, next) {
      _onStateChanged(previous, next);
    });
  }

  @override
  void onRemove() {
    // Safely close the listener subscription to avoid memory leaks
    _subscription?.close();
    super.onRemove();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      battleArena.size = size;
      _repositionComponents();
    }
  }

  void _repositionComponents() {
    final width = size.x;
    final height = size.y;

    if (playerPokemon != null) {
      // Player is positioned on the bottom-left diagonal
      playerPokemon!.position = Vector2(width * 0.15, height * 0.45);
      playerPokemon!.size = Vector2(
        (width * 0.35).clamp(120.0, 240.0),
        (width * 0.35).clamp(120.0, 240.0),
      );
    }

    if (enemyPokemon != null) {
      // Enemy is positioned on the top-right diagonal
      enemyPokemon!.position = Vector2(width * 0.55, height * 0.15);
      enemyPokemon!.size = Vector2(
        (width * 0.3).clamp(100.0, 200.0),
        (width * 0.3).clamp(100.0, 200.0),
      );
    }
  }

  void _onStateChanged(BattleState? previous, BattleState next) {
    // 1. Handle Pokemon switching or initial load
    _updateActivePokemon(previous, next);

    // 2. Handle Player dealing damage to Enemy
    if (previous?.activeEnemyPokemon != null && next.activeEnemyPokemon != null) {
      final prevHp = previous!.activeEnemyPokemon!.currentHp;
      final nextHp = next.activeEnemyPokemon!.currentHp;
      if (nextHp < prevHp) {
        // Attack sequence: Player lunges -> Enemy shakes/flashes
        playerPokemon?.playAttackAnimation();
        
        // Delay enemy damage animation slightly for visual impact
        Future.delayed(const Duration(milliseconds: 150), () {
          enemyPokemon?.playTakeDamageAnimation();
          if (nextHp <= 0) {
            enemyPokemon?.playFaintAnimation();
          }
        });
      }
    }

    // 3. Handle Enemy dealing damage to Player
    if (previous?.activePlayerPokemon != null && next.activePlayerPokemon != null) {
      final prevHp = previous!.activePlayerPokemon!.currentHp;
      final nextHp = next.activePlayerPokemon!.currentHp;
      if (nextHp < prevHp) {
        // Attack sequence: Enemy lunges -> Player shakes/flashes
        enemyPokemon?.playAttackAnimation();

        Future.delayed(const Duration(milliseconds: 150), () {
          playerPokemon?.playTakeDamageAnimation();
          if (nextHp <= 0) {
            playerPokemon?.playFaintAnimation();
          }
        });
      }
    }
  }

  void _updateActivePokemon(BattleState? previous, BattleState next) {
    final width = size.x;
    final height = size.y;

    // Check Player Pokemon
    if (previous?.activePlayerPokemon?.id != next.activePlayerPokemon?.id) {
      playerPokemon?.removeFromParent();
      playerPokemon = null;

      if (next.activePlayerPokemon != null) {
        playerPokemon = PokemonComponent(
          spriteUrl: next.activePlayerPokemon!.backSpriteUrl,
          isPlayer: true,
          position: Vector2(width * 0.15, height * 0.45),
          size: Vector2(
            (width * 0.35).clamp(120.0, 240.0),
            (width * 0.35).clamp(120.0, 240.0),
          ),
        );
        battleArena.add(playerPokemon!);
      }
    }

    // Check Enemy Pokemon
    if (previous?.activeEnemyPokemon?.id != next.activeEnemyPokemon?.id) {
      enemyPokemon?.removeFromParent();
      enemyPokemon = null;

      if (next.activeEnemyPokemon != null) {
        enemyPokemon = PokemonComponent(
          spriteUrl: next.activeEnemyPokemon!.frontSpriteUrl,
          isPlayer: false,
          position: Vector2(width * 0.55, height * 0.15),
          size: Vector2(
            (width * 0.3).clamp(100.0, 200.0),
            (width * 0.3).clamp(100.0, 200.0),
          ),
        );
        battleArena.add(enemyPokemon!);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // Draw beautiful retro gradient & stadium vector background
    final rect = size.toRect();
    final backgroundPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(size.x / 2, 0),
        Offset(size.x / 2, size.y),
        [
          const Color(0xFF141A29), // Deep dark indigo
          const Color(0xFF1F2E47), // Muted dark blue
          const Color(0xFF14243C), // Arena shadow
        ],
      );
    canvas.drawRect(rect, backgroundPaint);

    // Draw stylized background grid lines or rings under Pokemon for depth
    final width = size.x;
    final height = size.y;

    final ringPaint = Paint()
      ..color = const Color(0xFF4EE2EC).withOpacity(0.15) // Neon teal
      ..style = PaintingStyle.fill;

    final ringStrokePaint = Paint()
      ..color = const Color(0xFF4EE2EC).withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Ellipse platform under Enemy
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(width * 0.70, height * 0.28),
        width: width * 0.4,
        height: height * 0.08,
      ),
      ringPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(width * 0.70, height * 0.28),
        width: width * 0.4,
        height: height * 0.08,
      ),
      ringStrokePaint,
    );

    // Ellipse platform under Player
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(width * 0.32, height * 0.65),
        width: width * 0.6,
        height: height * 0.12,
      ),
      ringPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(width * 0.32, height * 0.65),
        width: width * 0.6,
        height: height * 0.12,
      ),
      ringStrokePaint,
    );

    super.render(canvas);
  }
}
