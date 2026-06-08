import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class PokemonComponent extends PositionComponent {
  final String spriteUrl;
  final bool isPlayer;
  Sprite? sprite;
  bool _isLoading = true;
  bool _hasError = false;

  // Custom paint to handle flashing effects
  final Paint _paint = Paint();
  Color _overlayColor = Colors.transparent;

  PokemonComponent({
    required this.spriteUrl,
    required this.isPlayer,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadNetworkSprite();
  }

  Future<void> _loadNetworkSprite() async {
    if (spriteUrl.isEmpty) {
      setState(loading: false, error: true);
      return;
    }

    try {
      final response = await http.get(Uri.parse(spriteUrl));
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final ui.Codec codec = await ui.instantiateImageCodec(bytes);
        final ui.FrameInfo frameInfo = await codec.getNextFrame();
        final ui.Image image = frameInfo.image;
        
        sprite = Sprite(image);
        setState(loading: false, error: false);
      } else {
        setState(loading: false, error: true);
      }
    } catch (e) {
      setState(loading: false, error: true);
    }
  }

  void setState({required bool loading, required bool error}) {
    _isLoading = loading;
    _hasError = error;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (_isLoading) {
      // Draw a sleek loading spinner/indicator in Flame
      final paint = Paint()
        ..color = Colors.amber.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle((size / 2).toOffset(), 20, paint);
      return;
    }

    if (_hasError || sprite == null) {
      // Draw fallback card placeholder
      final paint = Paint()..color = Colors.red.withOpacity(0.2);
      canvas.drawRect(size.toRect(), paint);
      return;
    }

    // Apply color overlay for flashing effects
    if (_overlayColor != Colors.transparent) {
      _paint.colorFilter = ColorFilter.mode(_overlayColor, BlendMode.srcATop);
    } else {
      _paint.colorFilter = null;
    }

    sprite!.render(
      canvas,
      position: Vector2.zero(),
      size: size,
      overridePaint: _paint,
    );
  }

  /// Triggers a physical attack lunge animation in Flame
  void playAttackAnimation() {
    // Player lunges up-right, enemy lunges down-left
    final direction = isPlayer ? Vector2(60, -40) : Vector2(-60, 40);

    final lungeEffect = SequenceEffect([
      MoveEffect.by(
        direction,
        EffectController(
          duration: 0.15,
          curve: Curves.easeOut,
        ),
      ),
      MoveEffect.by(
        -direction,
        EffectController(
          duration: 0.2,
          curve: Curves.easeInOut,
        ),
      ),
    ]);

    add(lungeEffect);
  }

  /// Triggers a screen/component shake and red flashing upon receiving damage
  void playTakeDamageAnimation() {
    // 1. Red Tint Flash sequence using local state
    
    // Custom effect or update loop to change color
    add(
      TimerComponent(
        period: 0.1,
        repeat: true,
        onTick: () {
          if (_overlayColor == Colors.transparent) {
            _overlayColor = Colors.red.withOpacity(0.6);
          } else {
            _overlayColor = Colors.transparent;
          }
        },
      )..add(
          RemoveEffect(
            delay: 0.6,
            onComplete: () {
              _overlayColor = Colors.transparent;
            },
          ),
        ),
    );

    // 2. Shake position sequence
    final shakeEffect = SequenceEffect([
      MoveEffect.by(Vector2(-12, 0), EffectController(duration: 0.05)),
      MoveEffect.by(Vector2(24, 0), EffectController(duration: 0.05)),
      MoveEffect.by(Vector2(-20, 0), EffectController(duration: 0.05)),
      MoveEffect.by(Vector2(14, 0), EffectController(duration: 0.05)),
      MoveEffect.by(Vector2(-6, 0), EffectController(duration: 0.05)),
    ]);

    add(shakeEffect);
  }

  /// Triggers a fade-out animation when fainted
  void playFaintAnimation() {
    final faintEffect = SequenceEffect([
      // Flashes red, then slides down off the screen
      OpacityEffect.to(0.0, EffectController(duration: 0.5, curve: Curves.easeIn)),
      RemoveEffect(),
    ]);
    add(faintEffect);
  }
}
