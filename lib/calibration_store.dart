import 'package:shared_preferences/shared_preferences.dart';

class CalibrationStore {
  static const _keyX = 'offset_x';
  static const _keyY = 'offset_y';
  static const _keyZ = 'offset_z';

  static Future<void> save(List<double> offsets) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setDouble(_keyX, offsets[0]);
    await prefs.setDouble(_keyY, offsets[1]);
    await prefs.setDouble(_keyZ, offsets[2]);
  }

  static Future<List<double>> load() async {
    final prefs = SharedPreferencesAsync();
    final x = await prefs.getDouble(_keyX) ?? 0.0;
    final y = await prefs.getDouble(_keyY) ?? 0.0;
    final z = await prefs.getDouble(_keyZ) ?? 0.0;
    return [x, y, z];
  }
}