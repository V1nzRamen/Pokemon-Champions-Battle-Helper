import 'package:flutter/material.dart';
import '../data/type_chart.dart';
import '../models/pokemon.dart';
import 'saved_lineups_card.dart';
import 'type_chip.dart';

/// Generic lineup-builder screen: search box + suggestions + running list,
/// with an optional Saved Lineups card. Used for the Battle Setup screen
/// and both steps of the Team Preview flow.
class TeamBuilderScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final Map<String, Pokemon> pokedex;
  final int minCount;
  final int maxCount;
  final bool showSaved;
  final String continueLabel;
  final void Function(List<String> team) onDone;
  final List<String> initialTeam;

  const TeamBuilderScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.pokedex,
    required this.onDone,
    this.minCount = 1,
    this.maxCount = 6,
    this.showSaved = false,
    this.continueLabel = 'Continue ▶',
    this.initialTeam = const [],
  });

  @override
  State<TeamBuilderScreen> createState() => _TeamBuilderScreenState();
}

class _TeamBuilderScreenState extends State<TeamBuilderScreen> {
  late List<String> team;
  final TextEditingController _controller = TextEditingController();
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    team = List.from(widget.initialTeam);
    _updateSuggestions('');
  }

  List<String> get _allNames => widget.pokedex.keys.toList()..sort();

  void _updateSuggestions(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      _suggestions = q.isEmpty
          ? _allNames.take(15).toList()
          : _allNames.where((n) => n.toLowerCase().contains(q)).take(30).toList();
    });
  }

  String? _resolveName(String query) {
    if (query.isEmpty) return null;
    for (final name in widget.pokedex.keys) {
      if (name.toLowerCase() == query.toLowerCase()) return name;
    }
    final matches = widget.pokedex.keys
        .where((n) => n.toLowerCase().contains(query.toLowerCase()))
        .toList();
    if (matches.length == 1) return matches.first;
    return null;
  }

  void _add([String? forceName]) {
    final raw = forceName ?? _controller.text.trim();
    final name = _resolveName(raw) ?? (forceName != null ? forceName : null);
    if (name == null || !widget.pokedex.containsKey(name)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("'$raw' is not in the pokedex.")));
      return;
    }
    if (team.contains(name)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$name is already on this list.')));
      return;
    }
    if (team.length >= widget.maxCount) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('This list already has ${widget.maxCount} Pokemon.')));
      return;
    }
    setState(() {
      team.add(name);
      _controller.clear();
      _updateSuggestions('');
    });
  }

  void _remove(int index) {
    setState(() => team.removeAt(index));
  }

  void _continue() {
    if (team.length < widget.minCount) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Add at least ${widget.minCount} Pokemon first.')));
      return;
    }
    widget.onDone(team);
  }

  void _loadSaved(List<String> names) {
    setState(() {
      team = [];
      for (final n in names) {
        if (team.length >= widget.maxCount) break;
        if (widget.pokedex.containsKey(n) && !team.contains(n)) team.add(n);
      }
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Loaded ${team.length} Pokemon.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(widget.title, style: const TextStyle(color: AppColors.white)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            icon: const Icon(Icons.menu, color: AppColors.textDim, size: 18),
            label: const Text('Menu', style: TextStyle(color: AppColors.textDim)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.subtitle, style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
            const SizedBox(height: 10),
            if (widget.showSaved)
              SavedLineupsCard(getCurrentTeam: () => team, onLoad: _loadSaved),
            // Search card
            Container(
              decoration: BoxDecoration(
                color: AppColors.panel,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ADD A POKEMON',
                      style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: const TextStyle(color: AppColors.text),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.panelAlt,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
                          ),
                          onChanged: _updateSuggestions,
                          onSubmitted: (_) => _add(),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent, foregroundColor: const Color(0xFF10131c)),
                        onPressed: () => _add(),
                        child: const Text('＋ Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('Suggestions — tap to add',
                      style: TextStyle(color: AppColors.textDim, fontSize: 11, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 4),
                  Container(
                    height: 110,
                    decoration: BoxDecoration(
                      color: AppColors.panelAlt,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _suggestions.isEmpty
                        ? const Center(
                            child: Text('No matches', style: TextStyle(color: AppColors.textDim, fontSize: 12)))
                        : ListView.builder(
                            itemCount: _suggestions.length,
                            itemBuilder: (ctx, i) {
                              final name = _suggestions[i];
                              final primaryType = widget.pokedex[name]!.types.first;
                              return ListTile(
                                dense: true,
                                visualDensity: VisualDensity.compact,
                                title: Text('${typeEmoji(primaryType)}  $name',
                                    style: const TextStyle(color: AppColors.text, fontSize: 13)),
                                onTap: () => _add(name),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // List card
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
                    Text('LIST (${widget.maxCount} max)',
                        style: const TextStyle(
                            color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.panelAlt,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: team.isEmpty
                            ? const Center(
                                child: Text('(empty)', style: TextStyle(color: AppColors.textDim, fontSize: 12)))
                            : ListView.builder(
                                itemCount: team.length,
                                itemBuilder: (ctx, i) {
                                  final name = team[i];
                                  final types = widget.pokedex[name]!.types;
                                  return ListTile(
                                    dense: true,
                                    title: Text(name, style: const TextStyle(color: AppColors.text, fontSize: 13)),
                                    subtitle: TypesRow(types),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.close, color: AppColors.bad, size: 18),
                                      onPressed: () => _remove(i),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent, foregroundColor: const Color(0xFF10131c)),
                        onPressed: _continue,
                        child: Text(widget.continueLabel),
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
