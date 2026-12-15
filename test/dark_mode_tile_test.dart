import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wanderly/state/theme_controller.dart';
import 'package:wanderly/widgets/dark_mode_tile.dart';

void main() {
  testWidgets('Dark mode switch toggles the theme', (tester) async {
    // Arrange
    final controller = ThemeController();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(
            body: DarkModeTile(),
          ),
        ),
      ),
    );

    expect(find.text('Dark mode'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );

    // Act
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    // Assert
    expect(controller.mode, ThemeMode.dark);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });

  testWidgets('Dark mode switch toggles back to light on second tap',
      (tester) async {
    // Arrange
    final controller = ThemeController();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(
            body: DarkModeTile(),
          ),
        ),
      ),
    );

    // Act
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    // Assert
    expect(controller.mode, ThemeMode.light);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
  });
}
