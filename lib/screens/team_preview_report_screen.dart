import 'package:flutter/material.dart';
import '../data/type_chart.dart';
import '../models/pokemon.dart';
import '../services/battle_calc.dart';
import '../widgets/log_widgets.dart';

class TeamPreviewReportScreen extends StatelessWidget {
  final Map<String, Pokemon> pokedex;
  final List<String> myTeam;
  final List<String> enemyTeam;

  const TeamPreviewReportScreen({
    super.key,
    required this.pokedex,
    required this.myTeam,
    required this.enemyTeam,
  });

  @override
  Widget build(BuildContext context) {
    final entries = <Widget>[];
    void w(Widget widget) => entries.add(widget);

    w(logText('Your team: ${myTeam.join(", ")}', color: AppColors.textDim));
    w(logText('Enemy team: ${enemyTeam.join(", ")}', color: AppColors.textDim));
    w(logRule());

    // Shared Weakness Check
    w(logText('SHARED WEAKNESS CHECK', color: AppColors.accent, bold: true));
    final shared = sharedWeaknessCheck(enemyTeam, pokedex);
    if (shared.isEmpty) {
      w(logText('No single type is a shared weakness across the enemy team.', color: AppColors.textDim));
    } else {
      for (final s in shared.take(5)) {
        w(logText('  ${typeLabel(s.type)}: ${s.count} enemy members are weak to it (${s.members.join(", ")}).',
            color: AppColors.warn, bold: true));
        w(logText('    -> Consider bringing a strong ${s.type}-type attacker.', color: AppColors.textDim));
      }
    }
    w(const SizedBox(height: 10));

    // Threat Matrix Check
    w(logText('THREAT MATRIX CHECK', color: AppColors.accent, bold: true));
    final unanswered = threatMatrixCheck(myTeam, enemyTeam, pokedex);
    if (unanswered.isEmpty) {
      w(logText('Your team resists or is immune to every meaningfully-used enemy move type.',
          color: AppColors.good, bold: true));
    } else {
      for (final u in unanswered.take(5)) {
        w(logText('  ⚠ ${typeLabel(u.moveType)} moves (usage weight ${u.weight.toStringAsFixed(0)}) — no counter on your team.',
            color: AppColors.bad));
      }
    }
    w(const SizedBox(height: 10));

    // Top Leads Recommendation
    w(logText('TOP LEADS RECOMMENDATION', color: AppColors.accent, bold: true));
    final leads = rankBestLeads(myTeam, enemyTeam, pokedex, topN: 3);
    for (int i = 0; i < leads.length; i++) {
      final lead = leads[i];
      final types = pokedex[lead.name]!.types;
      final tagColor = lead.score > 0 ? AppColors.good : (lead.score < 0 ? AppColors.bad : null);
      final marker = i == 0 ? '★' : '${i + 1}.';
      w(logPickLine(
        marker: marker,
        name: lead.name,
        types: types,
        detail: 'super-effective vs ${lead.offenseHits}/${enemyTeam.length}, '
            'weak to ${lead.defenseHits}/${enemyTeam.length}, move risk ${lead.moveRisk}',
        tagColor: tagColor,
      ));
    }

    w(const SizedBox(height: 10));
    w(logRule());
    w(logText('Analysis complete.', color: AppColors.textDim));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Team Preview Report', style: TextStyle(color: AppColors.white)),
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
          children: [
            Text('${myTeam.length} of yours vs ${enemyTeam.length} enemy Pokemon.',
                style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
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
                child: Container(
                  color: AppColors.bgAlt,
                  padding: const EdgeInsets.all(8),
                  child: ListView(children: entries),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
