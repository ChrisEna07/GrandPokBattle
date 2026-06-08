import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grand_pok_battle/main.dart';

void main() {
  testWidgets('Game builds and handles network failure in test environment', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: GrandPokBattleApp(),
      ),
    );

    // Let the initial async tasks (fetchPokemon) run and complete (which fails in test network environment)
    await tester.pumpAndSettle();

    // Verify that the error screen is shown since HTTP requests return 400 in test binding.
    expect(find.text('ERROR DE CONEXIÓN'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
