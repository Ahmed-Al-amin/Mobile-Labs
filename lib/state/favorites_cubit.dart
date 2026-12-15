import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit() : super(<String>{});

  static const String _favKey = 'favorite_destinations';
  SharedPreferencesWithCache? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_favKey},
      ),
    );
    final saved = _prefs?.getStringList(_favKey) ?? <String>[];
    emit(saved.toSet());
  }

  Future<void> toggle(String name) async {
    final updated = Set<String>.of(state);
    if (updated.contains(name)) {
      updated.remove(name);
    } else {
      updated.add(name);
    }
    emit(updated);
    await _prefs?.setStringList(_favKey, updated.toList());
  }
}
