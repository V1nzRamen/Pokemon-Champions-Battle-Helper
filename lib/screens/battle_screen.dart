import 'package:flutter/material.dart';
import '../data/type_chart.dart';
import '../models/pokemon.dart';
import '../services/battle_calc.dart';
import '../widgets/log_widgets.dart';
import '../widgets/type_chip.dart';

class BattleScreen extends StatefulWidget {
  final Map<String, Pokemon> pokedex;
  final List<String> myTeam;
  const BattleScreen({super.key, required this.pokedex, required this.myTeam});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  static const maxOpponents = 6;
  late List<String> myAlive;
  final List<String> oppSelected = [];
  final List<Widget> logEntries = [];
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    myAlive = List.from(widget.myTeam);
    logEntries.add(logText('Your lineup: ${widget.myTeam.join(", ")}', color: AppColors.textDim));
    logEntries.add(logText('Tap "Select opponents" below to pick up to 6, then Reveal.', color: AppColors.textDim));
    logEntries.add(logRule());
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  void _log(Widget w) {
    setState(() => logEntries.add(w));
    _scrollToBottom();
  }

  Future<void> _openOpponentPicker() async {
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: AppColors.panel,
      isScrollControlled: true,
      builder: (ctx) => _OpponentPickerSheet(
        pokedex: widget.pokedex,
        initialSelected: oppSelected,
        maxOpponents: maxOpponents,
      ),
    );
    if (result != null) {
      setState(() {
        oppSelected
          ..clear()
          ..addAll(result);
      });
    }
  }

  void _markUsed(String name) {
    setState(() => myAlive.remove(name));
    _log(logText('>> Marked $name as used/fainted. Remaining: ${myAlive.isEmpty ? "(none)" : myAlive.join(", ")}',
        color: AppColors.warn, bold: true));
  }

  void _reveal() {
    if (oppSelected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Select 1-$maxOpponents opponents first.')));
      return;
    }
    final names = List<String>.from(oppSelected);
    final allOppTypes = <List<String>>[];

    _log(const SizedBox(height: 6));
    if (names.length > 1) {
      _log(logText('Opponent field revealed: ${names.join(", ")}', color: AppColors.warn, bold: true));
    }

    for (final name in names) {
      final oppTypes = widget.pokedex[name]!.types;
      allOppTypes.add(oppTypes);
      _log(logTypeHeader("Opponent's $name", oppTypes));

      final moves = widget.pokedex[name]!.metaMoves;
      if (moves.isNotEmpty) {
        _log(logText('Likely moves (by usage%):', color: AppColors.textDim));
        final sortedMoves = List<Move>.from(moves)..sort((a, b) => b.usagePct.compareTo(a.usagePct));
        for (final m in sortedMoves.take(4)) {
          _log(logText('   • ${m.name}   (${m.usagePercentageRaw} usage)'));
        }
      } else {
        _log(logText('   (no move data available)', color: AppColors.textDim, italic: true));
      }

      if (myAlive.isEmpty) {
        _log(logText('You have no Pokemon left to recommend!', color: AppColors.bad));
      } else {
        final scored = <ScoredPick>[];
        for (final myName in myAlive) {
          final myTypes = widget.pokedex[myName]!.types;
          final atk = typeMultiplier(myTypes, oppTypes);
          final dfn = defensiveMultiplier(myTypes, oppTypes);
          scored.add(ScoredPick(atk - dfn, atk, dfn, myName));
        }
        scored.sort((a, b) {
          final c1 = b.score.compareTo(a.score);
          if (c1 != 0) return c1;
          final c2 = b.atk.compareTo(a.atk);
          if (c2 != 0) return c2;
          return a.dfn.compareTo(b.dfn);
        });

        final bestPct = teamWinPct(scored);
        if (bestPct != null) {
          _log(logText("Your team's best estimated win chance here: ${bestPct.toStringAsFixed(0)}%",
              color: winPctColor(bestPct), bold: true));
        }

        _log(logText('Recommended picks from your remaining team:', color: AppColors.textDim));
        for (int i = 0; i < scored.length; i++) {
          final s = scored[i];
          final mtypes = widget.pokedex[s.name]!.types;
          final marker = i == 0 ? '★' : '${i + 1}.';
          final detail = 'deals ${fmtMult(s.atk)}, takes ${fmtMult(s.dfn)}';
          final winPct = estimateWinPct(s.atk, s.dfn);
          _log(logPickLine(
              marker: marker,
              name: s.name,
              types: mtypes,
              detail: detail,
              tagColor: i == 0 ? AppColors.good : null,
              winPct: winPct));
        }
      }
      if (names.length > 1) _log(const SizedBox(height: 6));
    }

    if (names.length > 1 && myAlive.isNotEmpty) {
      _log(logRule());
      _logOverallBestPick(names, allOppTypes);
    }

    setState(() => oppSelected.clear());
  }

  void _logOverallBestPick(List<String> oppNames, List<List<String>> allOppTypes) {
    final scored = <ScoredPick>[];
    for (final myName in myAlive) {
      final myTypes = widget.pokedex[myName]!.types;
      final atks = allOppTypes.map((ot) => typeMultiplier(myTypes, ot)).toList();
      final dfns = allOppTypes.map((ot) => defensiveMultiplier(myTypes, ot)).toList();
      final avgAtk = atks.reduce((a, b) => a + b) / atks.length;
      final worstDfn = dfns.reduce((a, b) => a > b ? a : b);
      scored.add(ScoredPick(avgAtk - worstDfn, avgAtk, worstDfn, myName));
    }
    scored.sort((a, b) {
      final c1 = b.score.compareTo(a.score);
      if (c1 != 0) return c1;
      final c2 = b.atk.compareTo(a.atk);
      if (c2 != 0) return c2;
      return a.dfn.compareTo(b.dfn);
    });

    _log(logText('🏆 OVERALL BEST PICK vs revealed field (${oppNames.join(", ")}):',
        color: AppColors.accent, bold: true));
    if (scored.isNotEmpty) {
      final topPct = estimateWinPct(scored.first.atk, scored.first.dfn);
      _log(logText('Estimated win chance vs the whole revealed field: ${topPct.toStringAsFixed(0)}%',
          color: winPctColor(topPct), bold: true));
    }
    for (int i = 0; i < scored.length; i++) {
      final s = scored[i];
      final mtypes = widget.pokedex[s.name]!.types;
      final marker = i == 0 ? '★' : '${i + 1}.';
      final detail = 'avg deals ${fmtMult(s.atk)}, worst-case takes ${fmtMult(s.dfn)}';
      final winPct = estimateWinPct(s.atk, s.dfn);
      _log(logPickLine(
          marker: marker,
          name: s.name,
          types: mtypes,
          detail: detail,
          tagColor: i == 0 ? AppColors.good : null,
          winPct: winPct,
          bestLabel: 'overall best pick'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Battle in Progress', style: TextStyle(color: AppColors.white)),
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
            // Opponent selection card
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
                  const Text('OPPONENT LINEUP (up to 6)',
                      style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _openOpponentPicker,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.panelAlt,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: oppSelected.isEmpty
                          ? const Text('Choose opponents…', style: TextStyle(color: AppColors.textDim))
                          : Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: oppSelected
                                  .map((n) => Chip(
                                        label: Text(n, style: const TextStyle(fontSize: 11, color: Color(0xFF10131c))),
                                        backgroundColor: AppColors.accent,
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ))
                                  .toList(),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent, foregroundColor: const Color(0xFF10131c)),
                      onPressed: _reveal,
                      child: const Text('Reveal ▶'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // My remaining team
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
                  const Text('YOUR REMAINING TEAM',
                      style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  if (myAlive.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Text('(none remaining)', style: TextStyle(color: AppColors.textDim)),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: myAlive.map((name) {
                        final types = widget.pokedex[name]!.types;
                        return InputChip(
                          label: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(name, style: const TextStyle(fontSize: 12, color: AppColors.text)),
                            const SizedBox(width: 4),
                            ...types.map((t) => Text(typeEmoji(t), style: const TextStyle(fontSize: 12))),
                          ]),
                          backgroundColor: AppColors.panelAlt,
                          onDeleted: () => _markUsed(name),
                          deleteIcon: const Icon(Icons.close, size: 16, color: AppColors.bad),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 4),
                  const Text('Tap the ✕ on a Pokemon to mark it used/fainted.',
                      style: TextStyle(color: AppColors.textDim, fontSize: 11, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Battle log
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
                    const Text('BATTLE LOG',
                        style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        color: AppColors.bgAlt,
                        padding: const EdgeInsets.all(6),
                        child: ListView(
                          controller: _scrollCtrl,
                          children: logEntries,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpponentPickerSheet extends StatefulWidget {
  final Map<String, Pokemon> pokedex;
  final List<String> initialSelected;
  final int maxOpponents;
  const _OpponentPickerSheet(
      {required this.pokedex, required this.initialSelected, required this.maxOpponents});

  @override
  State<_OpponentPickerSheet> createState() => _OpponentPickerSheetState();
}

class _OpponentPickerSheetState extends State<_OpponentPickerSheet> {
  late List<String> selected;
  String query = '';

  @override
  void initState() {
    super.initState();
    selected = List.from(widget.initialSelected);
  }

  @override
  Widget build(BuildContext context) {
    final allNames = widget.pokedex.keys.toList()..sort();
    final names = query.isEmpty
        ? allNames
        : allNames.where((n) => n.toLowerCase().contains(query.toLowerCase())).toList();
    final limitReached = selected.length >= widget.maxOpponents;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Select opponents (${selected.length}/${widget.maxOpponents})',
                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(context, selected),
                    child: const Text('Done'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                style: const TextStyle(color: AppColors.text),
                decoration: InputDecoration(
                  hintText: 'Search…',
                  hintStyle: const TextStyle(color: AppColors.textDim),
                  filled: true,
                  fillColor: AppColors.panelAlt,
                  prefixIcon: const Icon(Icons.search, color: AppColors.textDim),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide.none),
                ),
                onChanged: (v) => setState(() => query = v),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: names.length,
                  itemBuilder: (ctx, i) {
                    final name = names[i];
                    final isSelected = selected.contains(name);
                    final disabled = !isSelected && limitReached;
                    final primaryType = widget.pokedex[name]!.types.first;
                    return ListTile(
                      dense: true,
                      enabled: !disabled,
                      leading: Icon(isSelected ? Icons.check_circle : Icons.circle_outlined,
                          color: isSelected ? AppColors.accent : AppColors.textDim, size: 20),
                      title: Text('${typeEmoji(primaryType)} $name',
                          style: TextStyle(color: disabled ? AppColors.border : AppColors.text, fontSize: 13)),
                      onTap: disabled
                          ? null
                          : () {
                              setState(() {
                                if (isSelected) {
                                  selected.remove(name);
                                } else {
                                  selected.add(name);
                                }
                              });
                            },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
