import 'dart:math';
import 'package:flutter/material.dart';
import '../data/type_chart.dart';
import '../models/pokemon.dart';
import '../services/battle_calc.dart';
import '../widgets/type_chip.dart';

class GachaScreen extends StatefulWidget {
  final Map<String, Pokemon> pokedex;
  const GachaScreen({super.key, required this.pokedex});

  @override
  State<GachaScreen> createState() => _GachaScreenState();
}

class _GachaScreenState extends State<GachaScreen> {
  List<String> gachaTeam = [];
  List<String>? pool;
  final _rand = Random();

  @override
  void initState() {
    super.initState();
    _rollPool();
  }

  void _rollPool() {
    final candidates = widget.pokedex.keys.where((n) => !gachaTeam.contains(n)).toList();
    if (candidates.isEmpty) {
      pool = [];
      return;
    }
    final size = min([3, 4][_rand.nextInt(2)], candidates.length);
    candidates.shuffle(_rand);
    pool = candidates.take(size).toList();
  }

  void _reroll() {
    setState(() => _rollPool());
  }

  void _restart() {
    setState(() {
      gachaTeam = [];
      _rollPool();
    });
  }

  void _draft(String name) {
    if (gachaTeam.contains(name) || gachaTeam.length >= 6) return;
    setState(() {
      gachaTeam.add(name);
      _rollPool();
    });
  }

  @override
  Widget build(BuildContext context) {
    final full = gachaTeam.length >= 6;
    final scoredPool = <MapEntry<String, ScoreReason>>[];
    if (!full && pool != null) {
      for (final name in pool!) {
        scoredPool.add(MapEntry(name, scoreCandidate(name, gachaTeam, widget.pokedex)));
      }
      scoredPool.sort((a, b) => b.value.score.compareTo(a.value.score));
    }
    final bestName = scoredPool.isNotEmpty ? scoredPool.first.key : null;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Gacha Core Draft Wheel', style: TextStyle(color: AppColors.white)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            icon: const Icon(Icons.menu, color: AppColors.textDim, size: 18),
            label: const Text('Menu', style: TextStyle(color: AppColors.textDim)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Roll random picks, draft the best synergy fit.',
                style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.panel,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CURRENT SELECTED TEAM (${gachaTeam.length}/6)',
                      style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    gachaTeam.isEmpty ? '(empty — roll below to start drafting)' : gachaTeam.join(", "),
                    style: const TextStyle(color: AppColors.textDim, fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.panel,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DRAFT POOL',
                        style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    Expanded(
                      child: full
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'Your Current Selected Team is full (6/6)! Restart to draft again.',
                                  style: TextStyle(color: AppColors.textDim),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : ListView(
                              children: scoredPool.map((entry) {
                                final name = entry.key;
                                final score = entry.value.score;
                                final reason = entry.value.reason;
                                final isBest = name == bestName;
                                final types = widget.pokedex[name]!.types;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.panelAlt,
                                    border: Border.all(
                                        color: isBest ? AppColors.accent : AppColors.border,
                                        width: isBest ? 2 : 1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          if (isBest) const Text('⭐ ', style: TextStyle(fontSize: 13)),
                                          Text(name,
                                              style: TextStyle(
                                                  color: isBest ? AppColors.accent : AppColors.text,
                                                  fontWeight: isBest ? FontWeight.bold : FontWeight.normal,
                                                  fontSize: 13)),
                                          const SizedBox(width: 6),
                                          TypesRow(types),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${isBest ? "Recommended Draft Pick — " : ""}synergy score ${score.toStringAsFixed(2)}: $reason',
                                        style: const TextStyle(
                                            color: AppColors.textDim, fontSize: 11, fontStyle: FontStyle.italic),
                                      ),
                                      const SizedBox(height: 6),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.accent,
                                              foregroundColor: const Color(0xFF10131c),
                                              minimumSize: const Size(0, 32)),
                                          onPressed: () => _draft(name),
                                          child: const Text('Draft this one', style: TextStyle(fontSize: 12)),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reroll,
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.text),
                    child: const Text('↻ Reroll'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _restart,
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.bad),
                    child: const Text('Restart Draft'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
