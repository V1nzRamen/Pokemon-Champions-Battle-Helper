import 'package:flutter/material.dart';

/// Attacker type -> {defender type -> multiplier}. Any pair not listed is
/// neutral (1.0), same as the Python TYPE_CHART dict.
const Map<String, Map<String, double>> kTypeChart = {
  "Normal": {"Rock": .5, "Ghost": 0, "Steel": .5},
  "Fire": {"Fire": .5, "Water": .5, "Grass": 2, "Ice": 2, "Bug": 2, "Rock": .5, "Dragon": .5, "Steel": 2},
  "Water": {"Fire": 2, "Water": .5, "Grass": .5, "Ground": 2, "Rock": 2, "Dragon": .5},
  "Electric": {"Water": 2, "Electric": .5, "Grass": .5, "Ground": 0, "Flying": 2, "Dragon": .5},
  "Grass": {"Fire": .5, "Water": 2, "Grass": .5, "Poison": .5, "Ground": 2, "Flying": .5, "Bug": .5, "Rock": 2, "Dragon": .5, "Steel": .5},
  "Ice": {"Fire": .5, "Water": .5, "Grass": 2, "Ice": .5, "Ground": 2, "Flying": 2, "Dragon": 2, "Steel": .5},
  "Fighting": {"Normal": 2, "Ice": 2, "Poison": .5, "Flying": .5, "Psychic": .5, "Bug": .5, "Rock": 2, "Ghost": 0, "Dark": 2, "Steel": 2, "Fairy": .5},
  "Poison": {"Grass": 2, "Poison": .5, "Ground": .5, "Rock": .5, "Ghost": .5, "Steel": 0, "Fairy": 2},
  "Ground": {"Fire": 2, "Electric": 2, "Grass": .5, "Poison": 2, "Flying": 0, "Bug": .5, "Rock": 2, "Steel": 2},
  "Flying": {"Electric": .5, "Grass": 2, "Fighting": 2, "Bug": 2, "Rock": .5, "Steel": .5},
  "Psychic": {"Fighting": 2, "Poison": 2, "Psychic": .5, "Dark": 0, "Steel": .5},
  "Bug": {"Fire": .5, "Grass": 2, "Fighting": .5, "Poison": .5, "Flying": .5, "Psychic": 2, "Ghost": .5, "Dark": 2, "Steel": .5, "Fairy": .5},
  "Rock": {"Fire": 2, "Ice": 2, "Fighting": .5, "Ground": .5, "Flying": 2, "Bug": 2, "Steel": .5},
  "Ghost": {"Normal": 0, "Psychic": 2, "Ghost": 2, "Dark": .5},
  "Dragon": {"Dragon": 2, "Steel": .5, "Fairy": 0},
  "Dark": {"Fighting": .5, "Psychic": 2, "Ghost": 2, "Dark": .5, "Fairy": .5},
  "Steel": {"Fire": .5, "Water": .5, "Electric": .5, "Ice": 2, "Rock": 2, "Steel": .5, "Fairy": 2},
  "Fairy": {"Fire": .5, "Fighting": 2, "Poison": .5, "Dragon": 2, "Dark": 2, "Steel": .5},
};

final List<String> kAllTypes = kTypeChart.keys.toList();

const Map<String, Color> kTypeColors = {
  "Normal": Color(0xFFA0A29C), "Fire": Color(0xFFF0805A), "Water": Color(0xFF5C9AF6), "Electric": Color(0xFFF7D02C),
  "Grass": Color(0xFF62BB78), "Ice": Color(0xFF7AD6D6), "Fighting": Color(0xFFC0524A), "Poison": Color(0xFFA65BA6),
  "Ground": Color(0xFFD9BF6E), "Flying": Color(0xFF9AAEF0), "Psychic": Color(0xFFF771A0), "Bug": Color(0xFFA4BC3C),
  "Rock": Color(0xFFC4B25C), "Ghost": Color(0xFF6E5A9E), "Dragon": Color(0xFF7866ED), "Dark": Color(0xFF6E5E54),
  "Steel": Color(0xFF9CADC0), "Fairy": Color(0xFFEFA3E3),
};

const Map<String, Color> kTypeFgOnBg = {
  "Normal": Color(0xFF1b1f2a), "Fire": Color(0xFF1b1f2a), "Water": Color(0xFF0d1424), "Electric": Color(0xFF1b1f2a),
  "Grass": Color(0xFF0d1f14), "Ice": Color(0xFF0d1f1f), "Fighting": Color(0xFFfdeceb), "Poison": Color(0xFFfdeefd),
  "Ground": Color(0xFF1b1408), "Flying": Color(0xFF0b1430), "Psychic": Color(0xFF2a0a18), "Bug": Color(0xFF11160a),
  "Rock": Color(0xFF1b1408), "Ghost": Color(0xFFf1edff), "Dragon": Color(0xFFf3f0ff), "Dark": Color(0xFFf1ece8),
  "Steel": Color(0xFF10151c), "Fairy": Color(0xFF2a0a20),
};

const Map<String, String> kTypeEmoji = {
  "Normal": "⭐", "Fire": "🔥", "Water": "🌊", "Electric": "⚡",
  "Grass": "🍃", "Ice": "🧊", "Fighting": "🥋", "Poison": "🧪",
  "Ground": "⛰️", "Flying": "🕊️", "Psychic": "🌀", "Bug": "🦋",
  "Rock": "🪨", "Ghost": "👻", "Dragon": "🐲", "Dark": "🌒",
  "Steel": "🔩", "Fairy": "🎀",
};

String typeEmoji(String t) => kTypeEmoji[t] ?? "❔";
String typeLabel(String t) => "${typeEmoji(t)} $t";
String typesLabel(List<String> types) => types.map(typeLabel).join("  ");

/// App-wide dark palette, matching the original Tkinter COLORS dict.
class AppColors {
  static const bg = Color(0xFF1b1f2a);
  static const bgAlt = Color(0xFF232838);
  static const panel = Color(0xFF262c3d);
  static const panelAlt = Color(0xFF2d3447);
  static const border = Color(0xFF3a4257);
  static const text = Color(0xFFe8eaf2);
  static const textDim = Color(0xFF9aa2b8);
  static const accent = Color(0xFF6c8cff);
  static const accentDim = Color(0xFF4a5fb3);
  static const good = Color(0xFF3ecf8e);
  static const bad = Color(0xFFef5d6f);
  static const warn = Color(0xFFf4b740);
  static const white = Color(0xFFffffff);
}
