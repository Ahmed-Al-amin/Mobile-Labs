import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db_helper.dart';
import '../models/destination.dart';

class DestinationsViewModel extends ChangeNotifier {
  List<Destination> destinations = [];
  Set<String> favoriteNames = {};
  bool isLoading = false;
  String? errorMessage;
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const _favKey = 'favorite_destinations';

  Future<void> load() async {
    await loadCachedDestinations();
    await loadFavorites();
    await fetchDestinations();
  }

  Future<void> loadFavorites() async {
    final savedList = await _prefs.getStringList(_favKey) ?? [];
    favoriteNames = savedList.toSet();
    notifyListeners();
  }

  Future<void> loadCachedDestinations() async {
    final cachedDestinations = await DBHelper.getCachedDestinations();
    if (cachedDestinations.isEmpty) {
      return;
    }

    destinations = cachedDestinations;
    notifyListeners();
  }

  Future<void> fetchDestinations() async {
    const url =
        'https://countries.dev/countries?fields=name,capital,region,population,alpha2Code';

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await Dio().get(url);
      final list = response.data as List;
      final freshDestinations = list
          .map((item) => Destination.fromJson(item as Map<String, dynamic>))
          .toList();

      await DBHelper.cacheDestinations(freshDestinations);
      destinations = freshDestinations;
    } catch (error) {
      errorMessage = 'Unable to load destinations.';
      // ignore: avoid_print
      print('Error fetching destinations: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String name) async {
    if (favoriteNames.contains(name)) {
      favoriteNames.remove(name);
    } else {
      favoriteNames.add(name);
    }
    notifyListeners();

    await _prefs.setStringList(_favKey, favoriteNames.toList());
  }

  List<Destination> get savedDestinations => destinations
      .where((destination) => favoriteNames.contains(destination.name))
      .toList();
}
