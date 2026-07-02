import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SavedTeam {
  final int slot;
  final String name;
  final List<String> pokemon;
  final String updatedAt;
  SavedTeam(this.slot, this.name, this.pokemon, this.updatedAt);
}

/// Stores up to [maxSlots] saved lineups using SharedPreferences (a simple
/// on-device key/value store). This works identically on Android, iOS,
/// web, and desktop with no native setup required — unlike sqflite, which
/// needs a platform-specific sqlite binding that isn't present on web or
/// plain desktop builds out of the box.
class TeamStorageService {
  static const maxSlots = 3;
  static const _keyPrefix = 'saved_team_slot_';

  static Future<Map<int, SavedTeam>> getSavedTeams() async {
    final prefs = await SharedPreferences.getInstance();
    final result = <int, SavedTeam>{};
    for (int slot = 1; slot <= maxSlots; slot++) {
      final raw = prefs.getString('$_keyPrefix$slot');
      if (raw == null) continue;
      try {
        final data = json.decode(raw) as Map<String, dynamic>;
        result[slot] = SavedTeam(
          slot,
          data['name']?.toString() ?? 'Team $slot',
          (data['pokemon'] as List? ?? []).map((e) => e.toString()).toList(),
          data['updated_at']?.toString() ?? '',
        );
      } catch (_) {
        // Ignore a corrupted slot rather than crashing the whole panel.
      }
    }
    return result;
  }

  static Future<void> saveTeam(int slot, String name, List<String> pokemon) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final ts =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final payload = json.encode({
      'name': name,
      'pokemon': pokemon,
      'updated_at': ts,
    });
    await prefs.setString('$_keyPrefix$slot', payload);
  }

  static Future<void> deleteTeam(int slot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyPrefix$slot');
  }
}
