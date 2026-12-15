import 'package:flutter_test/flutter_test.dart';
import 'package:wanderly/state/favorites_cubit.dart';

void main() {
  group('FavoritesCubit', () {
    test('initial state is empty', () async {
      // Arrange
      final cubit = FavoritesCubit();

      // Assert
      expect(cubit.state, isEmpty);
      await cubit.close();
    });

    test('toggle adds a destination to favorites', () async {
      // Arrange
      final cubit = FavoritesCubit();

      // Act
      cubit.toggle('Japan');

      // Assert
      expect(cubit.state, contains('Japan'));
      await cubit.close();
    });

    test('toggling the same destination twice removes it', () async {
      // Arrange
      final cubit = FavoritesCubit();

      // Act
      cubit.toggle('Japan');
      cubit.toggle('Japan');

      // Assert
      expect(cubit.state, isEmpty);
      await cubit.close();
    });

    test('toggle emits a new Set instance', () async {
      // Arrange
      final cubit = FavoritesCubit();
      final oldState = cubit.state;

      // Act
      cubit.toggle('Italy');

      // Assert
      expect(identical(oldState, cubit.state), isFalse);
      await cubit.close();
    });
  });
}
