import 'package:flutter/material.dart';
import '../data/type_chart.dart';
import '../services/team_storage_service.dart';

class SavedLineupsCard extends StatefulWidget {
  final List<String> Function() getCurrentTeam;
  final void Function(List<String> names) onLoad;
  final bool allowSave;

  const SavedLineupsCard({
    super.key,
    required this.getCurrentTeam,
    required this.onLoad,
    this.allowSave = true,
  });

  @override
  State<SavedLineupsCard> createState() => _SavedLineupsCardState();
}

class _SavedLineupsCardState extends State<SavedLineupsCard> {
  Map<int, SavedTeam> _saved = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final saved = await TeamStorageService.getSavedTeams();
      setState(() {
        _saved = saved;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Saved lineups error: $e')));
      }
    }
  }

  Future<void> _doSave(int slot) async {
    final current = widget.getCurrentTeam();
    if (current.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add at least 1 Pokemon before saving.')));
      return;
    }
    final existing = _saved[slot];
    final controller =
        TextEditingController(text: existing?.name ?? 'Team $slot');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text('Save Lineup — Slot $slot', style: const TextStyle(color: AppColors.text)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.text),
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    await TeamStorageService.saveTeam(
        slot, name.length > 40 ? name.substring(0, 40) : name, current);
    _refresh();
  }

  Future<void> _doDelete(int slot) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: const Text('Delete saved lineup', style: TextStyle(color: AppColors.text)),
        content: Text('Delete the lineup saved in Slot $slot?',
            style: const TextStyle(color: AppColors.textDim)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await TeamStorageService.deleteTeam(slot);
      _refresh();
    }
  }

  void _doLoad(SavedTeam team) {
    if (team.pokemon.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('That saved lineup is empty.')));
      return;
    }
    widget.onLoad(team.pokemon);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SAVED LINEUPS (${TeamStorageService.maxSlots} max)',
              style: const TextStyle(
                  color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 6),
          if (_loading) const Padding(
            padding: EdgeInsets.all(8),
            child: SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          ) else
            for (int slot = 1; slot <= TeamStorageService.maxSlots; slot++)
              _slotRow(slot),
        ],
      ),
    );
  }

  Widget _slotRow(int slot) {
    final data = _saved[slot];
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.panelAlt,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: data == null
          ? Row(
              children: [
                Expanded(
                  child: Text('Slot $slot: (empty)',
                      style: const TextStyle(color: AppColors.textDim, fontStyle: FontStyle.italic, fontSize: 12)),
                ),
                if (widget.allowSave)
                  TextButton(
                    onPressed: () => _doSave(slot),
                    child: const Text('Save here', style: TextStyle(fontSize: 12)),
                  ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Slot $slot: ${data.name}',
                    style: const TextStyle(color: AppColors.text, fontSize: 13)),
                Text(
                  '${data.pokemon.take(3).join(", ")}'
                  '${data.pokemon.length > 3 ? " +${data.pokemon.length - 3} more" : ""}  ·  saved ${data.updatedAt}',
                  style: const TextStyle(color: AppColors.textDim, fontSize: 11, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent, foregroundColor: const Color(0xFF10131c),
                          minimumSize: const Size(0, 30), padding: const EdgeInsets.symmetric(horizontal: 10)),
                      onPressed: () => _doLoad(data),
                      child: const Text('Load', style: TextStyle(fontSize: 12)),
                    ),
                    if (widget.allowSave) ...[
                      const SizedBox(width: 6),
                      TextButton(
                        onPressed: () => _doSave(slot),
                        child: const Text('Overwrite', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                    const Spacer(),
                    TextButton(
                      onPressed: () => _doDelete(slot),
                      style: TextButton.styleFrom(foregroundColor: AppColors.bad),
                      child: const Text('Delete', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
