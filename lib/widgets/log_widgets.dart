import 'package:flutter/material.dart';
import '../data/type_chart.dart';
import 'type_chip.dart';

Widget logText(String text, {Color? color, bool bold = false, bool italic = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 1),
    child: Text(
      text,
      style: TextStyle(
        color: color ?? AppColors.text,
        fontFamily: 'monospace',
        fontSize: 12.5,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      ),
    ),
  );
}

Widget logRule() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(height: 1, color: AppColors.border),
    );

Widget logTypeHeader(String name, List<String> types, {String prefix = "═══ "}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$prefix$name  [',
            style: const TextStyle(
                color: AppColors.accent, fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12.5)),
        ...types.map((t) => TypeChip(t)),
        const Text('] ═══',
            style: TextStyle(
                color: AppColors.accent, fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12.5)),
      ],
    ),
  );
}

/// A recommendation line: marker (★ or "2."), name, types, detail text,
/// with an optional win% badge underneath.
Widget logPickLine({
  required String marker,
  required String name,
  required List<String> types,
  required String detail,
  Color? tagColor,
  double? winPct,
  String bestLabel = 'best pick',
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('   $marker $name [',
                style: TextStyle(
                    color: tagColor ?? AppColors.text, fontFamily: 'monospace', fontSize: 12.5,
                    fontWeight: tagColor != null ? FontWeight.bold : FontWeight.normal)),
            ...types.map((t) => TypeChip(t)),
            Text('] — $detail${marker == "★" ? "   ← $bestLabel" : ""}',
                style: TextStyle(
                    color: tagColor ?? AppColors.text, fontFamily: 'monospace', fontSize: 12.5,
                    fontWeight: tagColor != null ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
        if (winPct != null)
          Padding(
            padding: const EdgeInsets.only(left: 24, top: 2),
            child: WinBadge(winPct),
          ),
      ],
    ),
  );
}
