import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderly/state/theme_controller.dart';

void main() {
  group('ThemeController', () {
    test('initial state is ThemeMode.light', () {
      // Arrange
      final controller = ThemeController();

      // Assert
      expect(controller.mode, ThemeMode.light);
    });

    test('single toggle switches to ThemeMode.dark', () {
      // Arrange
      final controller = ThemeController();

      // Act
      controller.toggle();

      // Assert
      expect(controller.mode, ThemeMode.dark);
    });

    test('double toggle switches back to ThemeMode.light', () {
      // Arrange
      final controller = ThemeController();

      // Act
      controller.toggle();
      controller.toggle();

      // Assert
      expect(controller.mode, ThemeMode.light);
    });

    test('toggle notifies listeners once', () {
      // Arrange
      final controller = ThemeController();
      var calls = 0;
      controller.addListener(() => calls++);

      // Act
      controller.toggle();

      // Assert
      expect(calls, 1);
    });
  });
}
