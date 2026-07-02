class Move {
  final String name;
  final String? type;
  final String usagePercentageRaw;

  Move({required this.name, this.type, required this.usagePercentageRaw});

  /// Numeric usage percentage, tolerant of "62.3%" / "62.3" / missing.
  double get usagePct {
    try {
      return double.parse(usagePercentageRaw.replaceAll('%', '').trim());
    } catch (_) {
      return 0.0;
    }
  }

  factory Move.fromJson(Map<String, dynamic> json) {
    return Move(
      name: json['name']?.toString() ?? 'Unknown move',
      // Moves may use 'type' or 'move_type' as the key in the source data.
      type: (json['type'] ?? json['move_type'])?.toString(),
      usagePercentageRaw: (json['usage_percentage'] ?? '0').toString(),
    );
  }
}

class BaseStats {
  final double hp, attack, defense, spAtk, spDef, speed;
  BaseStats({
    this.hp = 0,
    this.attack = 0,
    this.defense = 0,
    this.spAtk = 0,
    this.spDef = 0,
    this.speed = 0,
  });

  factory BaseStats.fromJson(Map<String, dynamic>? json) {
    final j = json ?? {};
    double g(String k) {
      final v = j[k];
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }
    return BaseStats(
      hp: g('hp'),
      attack: g('attack'),
      defense: g('defense'),
      spAtk: g('sp_atk'),
      spDef: g('sp_def'),
      speed: g('speed'),
    );
  }
}

class Pokemon {
  final String name;
  final List<String> types;
  final BaseStats baseStats;
  final List<Move> metaMoves;

  Pokemon({
    required this.name,
    required this.types,
    required this.baseStats,
    required this.metaMoves,
  });

  factory Pokemon.fromJson(String name, Map<String, dynamic> json) {
    return Pokemon(
      name: name,
      types: (json['types'] as List? ?? []).map((e) => e.toString()).toList(),
      baseStats: BaseStats.fromJson(json['base_stats']),
      metaMoves: (json['meta_moves'] as List? ?? [])
          .map((m) => Move.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}
