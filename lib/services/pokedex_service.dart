import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/pokemon.dart';

class PokedexService {
  static Map<String, Pokemon>? _cache;

  static Future<Map<String, Pokemon>> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/pokedex.json');
    final Map<String, dynamic> jsonMap = json.decode(raw);
    final result = <String, Pokemon>{};
    jsonMap.forEach((name, data) {
      result[name] = Pokemon.fromJson(name, data as Map<String, dynamic>);
    });
    _cache = result;
    return result;
  }
}
