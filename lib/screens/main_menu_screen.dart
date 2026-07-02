import 'package:flutter/material.dart';
import '../data/type_chart.dart';
import '../models/pokemon.dart';
import '../widgets/team_builder_screen.dart';
import 'battle_screen.dart';
import 'team_preview_report_screen.dart';
import 'gacha_screen.dart';

class MainMenuScreen extends StatelessWidget {
  final Map<String, Pokemon> pokedex;
  const MainMenuScreen({super.key, required this.pokedex});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('⚔  Champions Helper',
                  style: TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('${pokedex.length} Pokemon loaded',
                  style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
              const SizedBox(height: 20),
              const Text('CHOOSE A TOOL',
                  style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 10),
              _MenuCard(
                title: '⚔  Live Battle Helper',
                desc: 'Build your lineup and get real-time counter-pick recommendations as you reveal opponents.',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => TeamBuilderScreen(
                    title: 'Build Your Lineup',
                    subtitle: 'Up to 6 Pokemon · ${pokedex.length} loaded',
                    pokedex: pokedex,
                    showSaved: true,
                    continueLabel: 'Start Battle ▶',
                    onDone: (team) {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => BattleScreen(pokedex: pokedex, myTeam: team),
                      ));
                    },
                  ),
                )),
              ),
              _MenuCard(
                title: '🔍  Team Preview Analyzer',
                desc: "Compare your team vs. the enemy's revealed 6 — shared weaknesses, threat coverage, and best leads.",
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => TeamBuilderScreen(
                    title: 'Team Preview: Your Team',
                    subtitle: 'Step 1 of 2 — add up to 6 of your own Pokemon, or load a saved lineup.',
                    pokedex: pokedex,
                    showSaved: true,
                    onDone: (myTeam) {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => TeamBuilderScreen(
                          title: 'Team Preview: Enemy Team',
                          subtitle: 'Step 2 of 2 — add up to 6 revealed enemy Pokemon.',
                          pokedex: pokedex,
                          onDone: (enemyTeam) {
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => TeamPreviewReportScreen(
                                pokedex: pokedex,
                                myTeam: myTeam,
                                enemyTeam: enemyTeam,
                              ),
                            ));
                          },
                        ),
                      ));
                    },
                  ),
                )),
              ),
              _MenuCard(
                title: '🎰  Gacha Core Draft Wheel',
                desc: 'Roll random draft picks and get a synergy-scored recommendation as you build a core.',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => GachaScreen(pokedex: pokedex),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title, desc;
  final VoidCallback onTap;
  const _MenuCard({required this.title, required this.desc, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.panel,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            Text(desc, style: const TextStyle(color: AppColors.textDim, fontSize: 12, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}
